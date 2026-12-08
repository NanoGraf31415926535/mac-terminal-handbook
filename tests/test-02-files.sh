#!/usr/bin/env bash
# Tests for the Files pages. Every file is created inside a temporary directory
# and removed when the script exits. Nothing outside it is touched.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

# --- cp -------------------------------------------------------------------

printf 'hello\n' > a.txt
cp a.txt b.txt
check_file 'cp creates a second file' b.txt
check_equal 'cp copies the contents' 'hello' "$(cat b.txt)"

mkdir -p src/inner
printf 'nested\n' > src/inner/file.txt
cp -R src copied
check_file 'cp -R copies a nested file' copied/inner/file.txt

printf 'original\n' > keep.txt
printf 'other\n' > taken.txt
cp -n keep.txt taken.txt 2>/dev/null
check_equal 'cp -n does not overwrite' 'other' "$(cat taken.txt)"

chmod 640 keep.txt
cp -p keep.txt kept-mode.txt
mode=$(ls -l kept-mode.txt | cut -c1-10)
check_equal 'cp -p keeps the mode' '-rw-r-----' "$mode"

# --- mv -------------------------------------------------------------------

mv b.txt renamed.txt
check_file 'mv renames a file' renamed.txt
check_absent 'mv removes the old name' b.txt

mkdir -p moved
mv renamed.txt moved/
check_file 'mv moves into a directory' moved/renamed.txt
check_absent 'mv leaves nothing behind' renamed.txt

printf 'new\n' > new.txt
printf 'old\n' > blocked.txt
mv -n new.txt blocked.txt 2>/dev/null
check_equal 'mv -n keeps the target' 'old' "$(cat blocked.txt)"
check_file 'mv -n keeps the source' new.txt

# --- rm -------------------------------------------------------------------

printf 'x\n' > gone.txt
rm gone.txt
check_absent 'rm removes a file' gone.txt

rm -f missing.txt
check_status 'rm -f succeeds on a missing file' 0 $?

rm -r copied
check_absent 'rm -r removes a tree' copied

mkdir -p deep/a/b
rm -rf deep
check_absent 'rm -rf removes nested directories' deep

mkdir -p emptycheck
rm -d emptycheck
check_absent 'rm -d removes an empty directory' emptycheck

# --- mkdir ----------------------------------------------------------------

mkdir one
check_dir 'mkdir creates a directory' one

mkdir -p tree/a/b
check_dir 'mkdir -p creates parents' tree/a/b

mkdir -p tree/a/b
check_status 'mkdir -p is quiet when the directory exists' 0 $?

mkdir -m 700 private
mode=$(ls -ld private | cut -c1-10)
check_equal 'mkdir -m sets the mode' 'drwx------' "$mode"

# --- rmdir ----------------------------------------------------------------

mkdir empty-dir
rmdir empty-dir
check_absent 'rmdir removes an empty directory' empty-dir

mkdir -p full/inner
printf 'y\n' > full/inner/file.txt
rmdir full 2>/dev/null
check_status 'rmdir fails on a non empty directory' 1 $?
check_dir 'rmdir leaves a non empty directory' full

mkdir -p chain/a/b
rmdir -p chain/a/b >/dev/null 2>&1 || true
check_absent 'rmdir -p removes empty parents' chain

# --- ln -------------------------------------------------------------------

printf 'linked\n' > link-target.txt
ln -s link-target.txt softlink
check_file 'ln -s creates a link that reads as a file' softlink
check_equal 'ln -s reads the target contents' 'linked' "$(cat softlink)"

target=$(readlink softlink)
check_equal 'ln -s stores the target path' 'link-target.txt' "$target"

printf 'other\n' > other.txt
ln -sf other.txt softlink
target=$(readlink softlink)
check_equal 'ln -sf replaces a link' 'other.txt' "$target"

ln link-target.txt hardlink
inode_target=$(ls -i link-target.txt | awk '{print $1}')
inode_link=$(ls -i hardlink | awk '{print $1}')
check_equal 'ln makes a hard link to the same inode' "$inode_target" "$inode_link"

# --- touch ----------------------------------------------------------------

touch fresh.txt
check_file 'touch creates an empty file' fresh.txt
check_equal 'touch creates it empty' '' "$(cat fresh.txt)"

printf 'content\n' > stamped.txt
touch -t 202401010900 stamped.txt
case "$(uname -s)" in
  Darwin) year=$(stat -f '%Sm' -t '%Y' stamped.txt) ;;
  *) year=$(stat -c '%y' stamped.txt | cut -c1-4) ;;
esac
check_equal 'touch -t sets the year' '2024' "$year"

touch -c absent.txt
check_absent 'touch -c does not create a file' absent.txt

touch -r stamped.txt reference.txt
case "$(uname -s)" in
  Darwin) stamp_a=$(stat -f '%m' stamped.txt); stamp_b=$(stat -f '%m' reference.txt) ;;
  *) stamp_a=$(stat -c '%Y' stamped.txt); stamp_b=$(stat -c '%Y' reference.txt) ;;
esac
check_equal 'touch -r copies the timestamp' "$stamp_a" "$stamp_b"

# --- chmod ----------------------------------------------------------------

printf '#!/bin/sh\necho ran\n' > script.sh
chmod u+x script.sh
output=$(./script.sh)
check_equal 'chmod u+x makes a script runnable' 'ran' "$output"

chmod 644 script.sh
mode=$(ls -l script.sh | cut -c1-10)
check_equal 'chmod 644 sets a readable mode' '-rw-r--r--' "$mode"

chmod go-rwx script.sh
mode=$(ls -l script.sh | cut -c1-10)
check_equal 'chmod symbolic removes group and other bits' '-rw-------' "$mode"

mkdir -p permtree/inner
printf 'z\n' > permtree/inner/file.txt
chmod -R go-rwx permtree
mode=$(ls -ld permtree | cut -c1-10)
check_equal 'chmod -R changes the directory' 'drwx------' "$mode"
mode=$(ls -l permtree/inner/file.txt | cut -c1-10)
check_equal 'chmod -R changes files in the tree' '-rw-------' "$mode"

# --- chown and chgrp ------------------------------------------------------

me=$(id -un)
mygroup=$(id -gn)

chown "$me" script.sh
check_status 'chown to the current owner succeeds' 0 $?

chown "$me:$mygroup" script.sh
check_status 'chown user:group succeeds' 0 $?

chgrp "$mygroup" script.sh
check_status 'chgrp to a group you belong to succeeds' 0 $?

group_now=$(ls -l script.sh | awk '{print $4}')
check_equal 'chgrp sets the group name' "$mygroup" "$group_now"

chown no-such-user-mth script.sh >/dev/null 2>&1
if [ $? -ne 0 ]; then
  pass 'chown fails for an unknown user'
else
  fail 'chown fails for an unknown user'
fi

# --- xattr ----------------------------------------------------------------

if skip_if_macos_only 'xattr reads and writes an attribute' 'extended attributes'; then
  printf 'tagged\n' > tagged.txt
  xattr -w com.example.mth test tagged.txt
  value=$(xattr -p com.example.mth tagged.txt)
  check_equal 'xattr -w and -p round trip' 'test' "$value"

  listed=$(xattr tagged.txt)
  check_contains 'xattr lists the attribute name' "$listed" 'com.example.mth'

  xattr -d com.example.mth tagged.txt
  xattr -p com.example.mth tagged.txt >/dev/null 2>&1
  if [ $? -ne 0 ]; then
    pass 'xattr -d removes the attribute'
  else
    fail 'xattr -d removes the attribute'
  fi
fi

# --- rsync ----------------------------------------------------------------

if require_command 'rsync copies a tree' rsync; then
  mkdir -p rsync-src
  printf 'one\n' > rsync-src/one.txt
  printf 'two\n' > rsync-src/two.txt
  rsync -a rsync-src/ rsync-dest/
  check_file 'rsync -a copies the first file' rsync-dest/one.txt
  check_file 'rsync -a copies the second file' rsync-dest/two.txt

  printf 'three\n' > rsync-src/three.txt
  rsync -an rsync-src/ rsync-dest/ >/dev/null 2>&1
  check_absent 'rsync -n does not copy' rsync-dest/three.txt

  printf 'extra\n' > rsync-dest/extra.txt
  rsync -a --delete rsync-src/ rsync-dest/ >/dev/null 2>&1
  check_absent 'rsync --delete removes extra files' rsync-dest/extra.txt
  check_file 'rsync --delete keeps the source files' rsync-dest/three.txt
fi

summary
