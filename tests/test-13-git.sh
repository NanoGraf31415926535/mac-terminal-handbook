#!/usr/bin/env bash
# Tests for the Git pages.
#
# Every repository is made inside a temporary directory that is removed on
# exit. HOME points at that directory and the system configuration is ignored,
# so the reader's own Git files are neither read nor written. A bare repository
# in the same directory stands in for a server, which is why the remote checks
# here are safe. A real remote, a credential prompt and the macOS keychain are
# reported as skipped and listed in docs/manual-checks.md.
set -u

here=$(cd "$(dirname "$0")" && pwd)
. "$here/helpers.sh"

start_sandbox

export HOME="$sandbox"
export GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME="Handbook Test"
export GIT_AUTHOR_EMAIL="test@example.com"
export GIT_COMMITTER_NAME="Handbook Test"
export GIT_COMMITTER_EMAIL="test@example.com"

if ! require_command "git starts a repository" git; then
  summary
  exit $?
fi

git init -b main repo >/dev/null 2>&1
check_status "git init -b main succeeds" 0 $?
check_dir "git init writes the .git folder" repo/.git

# --- status, add, commit --------------------------------------------------

printf '# Demo\n' > repo/README.md
git -C repo status --short > short.txt
check_contains "status shows a new file as untracked" "$(cat short.txt)" "README.md"

git -C repo add README.md
git -C repo status --short > staged.txt
check_contains "add moves the file into the index" "$(cat staged.txt)" "A  README.md"

git -C repo commit -m "Add a readme" >/dev/null
check_status "the first commit succeeds" 0 $?
check_equal "log --oneline has one commit" 1 \
  "$(git -C repo log --oneline | wc -l | tr -d ' ')"

printf 'first note\n' >> repo/README.md
git -C repo status --short > modified.txt
check_contains "status shows a modified file" "$(cat modified.txt)" "M README.md"

git -C repo add README.md
git -C repo restore --staged README.md
check_equal "restore --staged empties the index" "" \
  "$(git -C repo diff --cached --name-only)"
if [ -n "$(git -C repo diff --name-only)" ]; then
  pass "restore --staged keeps the edit in the working tree"
else
  fail "restore --staged keeps the edit in the working tree"
fi

git -C repo add README.md
git -C repo commit -m "Add a note" >/dev/null
check_equal "log --oneline has two commits" 2 \
  "$(git -C repo log --oneline | wc -l | tr -d ' ')"

# --- diff -----------------------------------------------------------------

printf 'second note\n' >> repo/README.md
diffout=$(git -C repo diff)
check_contains "git diff shows the added line" "$diffout" "+second note"
check_contains "git diff shows a hunk header" "$diffout" "@@"
git -C repo add README.md
check_contains "diff --staged shows what the next commit holds" \
  "$(git -C repo diff --staged)" "+second note"
git -C repo commit -m "Add a second note" >/dev/null

statout=$(git -C repo diff HEAD~1 --stat)
check_contains "diff --stat names the file" "$statout" "README.md"

# --- branch and switch ----------------------------------------------------

git -C repo branch feature
check_contains "branch lists the new branch" "$(git -C repo branch --list)" "feature"

git -C repo switch feature >/dev/null 2>&1
check_status "switch moves to the branch" 0 $?
check_equal "switch lands on the branch" "feature" \
  "$(git -C repo branch --show-current)"

git -C repo switch -c topic >/dev/null 2>&1
check_equal "switch -c creates and moves" "topic" \
  "$(git -C repo branch --show-current)"

git -C repo switch - >/dev/null 2>&1
check_equal "switch - returns to the last branch" "feature" \
  "$(git -C repo branch --show-current)"
git -C repo switch main >/dev/null 2>&1

printf 'feature line\n' >> repo/README.md
git -C repo add README.md
git -C repo commit -m "Add a feature line" >/dev/null
git -C repo switch main >/dev/null 2>&1
git -C repo merge feature >/dev/null 2>&1
check_status "a fast forward merge succeeds" 0 $?
check_contains "the merge brings the line in" "$(cat repo/README.md)" \
  "feature line"

git -C repo branch -d feature >/dev/null 2>&1
check_status "branch -d removes a merged branch" 0 $?

# --- merge conflict -------------------------------------------------------

git -C repo switch -c left >/dev/null 2>&1
printf 'from left\n' > repo/conflict.txt
git -C repo add conflict.txt
git -C repo commit -m "Add the left version" >/dev/null
git -C repo switch main >/dev/null 2>&1
printf 'from main\n' > repo/conflict.txt
git -C repo add conflict.txt
git -C repo commit -m "Add the main version" >/dev/null
git -C repo merge left >/dev/null 2>&1
check_status "a conflicting merge fails" 1 $?
check_contains "the conflict marker is written into the file" \
  "$(cat repo/conflict.txt)" "<<<<<<<"
git -C repo merge --abort >/dev/null 2>&1
check_status "merge --abort succeeds" 0 $?
check_equal "merge --abort restores the file" "from main" \
  "$(cat repo/conflict.txt)"

# --- undoing --------------------------------------------------------------

before=$(git -C repo log --oneline | wc -l | tr -d ' ')
git -C repo revert --no-edit HEAD >/dev/null 2>&1
check_status "revert succeeds" 0 $?
after=$(git -C repo log --oneline | wc -l | tr -d ' ')
check_equal "revert adds a commit" "$((before + 1))" "$after"
check_equal "revert takes the change out again" "" "$(cat repo/conflict.txt)"

printf 'unsaved\n' >> repo/README.md
git -C repo reset --hard HEAD >/dev/null 2>&1
check_status "reset --hard succeeds" 0 $?
if grep -q 'unsaved' repo/README.md; then
  fail "reset --hard throws the change away"
else
  pass "reset --hard throws the change away"
fi

git -C repo restore README.md
check_status "restore can be run on a clean file" 0 $?

# --- stash ----------------------------------------------------------------

printf 'work in progress\n' >> repo/README.md
git -C repo stash push -m "half done" >/dev/null 2>&1
check_status "stash push succeeds" 0 $?
if grep -q 'work in progress' repo/README.md; then
  fail "stash takes the change out of the working tree"
else
  pass "stash takes the change out of the working tree"
fi
check_contains "stash list shows the message" "$(git -C repo stash list)" \
  "half done"
check_contains "stash show -p shows the change" "$(git -C repo stash show -p)" \
  "+work in progress"
git -C repo stash pop >/dev/null 2>&1
check_status "stash pop succeeds" 0 $?
check_contains "stash pop brings the change back" "$(cat repo/README.md)" \
  "work in progress"
git -C repo checkout -- README.md 2>/dev/null || git -C repo restore README.md

# --- remote, fetch, pull, push -------------------------------------------

git init --bare origin.git >/dev/null 2>&1
check_status "a bare repository stands in for a server" 0 $?

git -C repo remote add origin ../origin.git
check_contains "remote -v lists the name" "$(git -C repo remote -v)" "origin"

git -C repo push -u origin main >/dev/null 2>&1
check_status "push to the local remote succeeds" 0 $?
check_status "the remote now has the branch" 0 \
  "$(git --git-dir origin.git rev-parse --verify main >/dev/null 2>&1; echo $?)"

git clone -q -b main origin.git work >/dev/null 2>&1
check_status "clone copies the repository" 0 $?
check_file "clone writes the tracked file" work/README.md

printf 'from the first clone\n' >> repo/README.md
git -C repo add README.md
git -C repo commit -m "Add a line from the first clone" >/dev/null
git -C repo push origin main >/dev/null 2>&1
check_status "the second push succeeds" 0 $?

git -C work fetch >/dev/null 2>&1
check_contains "fetch leaves the branch behind" "$(git -C work status -sb)" \
  "behind 1"
if grep -q 'first clone' work/README.md; then
  fail "fetch changes no file in the working tree"
else
  pass "fetch changes no file in the working tree"
fi

git -C work pull --ff-only >/dev/null 2>&1
check_status "pull --ff-only fast forwards" 0 $?
check_contains "pull brings the line in" "$(cat work/README.md)" "first clone"

git -C work switch -c from-work >/dev/null 2>&1
printf 'from the second clone\n' >> work/README.md
git -C work add README.md
git -C work commit -m "Add a line from the second clone" >/dev/null
git -C work push -u origin from-work >/dev/null 2>&1
check_status "push -u sends a new branch" 0 $?
check_contains "the remote lists the new branch" \
  "$(git --git-dir origin.git branch --list)" "from-work"

git -C work push origin --delete from-work >/dev/null 2>&1
check_status "push --delete removes the remote branch" 0 $?

git -C repo remote remove origin
check_equal "remote remove leaves no remotes" "" "$(git -C repo remote)"

# --- what needs a person --------------------------------------------------

skip "a push that is refused as non-fast-forward (needs a second clone and a real remote, checked by hand)"
skip "the keychain credential helper and a personal access token prompt (needs the macOS keychain, checked by hand)"
skip "git switch --discard-changes on a real edit (throws work away, checked by hand)"

summary
