# usage: rel.sh mode driver...   mode: abs | rel (needs git 2.48) | fake (relative links written by hand)
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@example.com GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@example.com
m=$1; shift; T=$(mktemp -d -p "$PWD"); cd $T; c="commit -q --allow-empty -m c"
git init -q -b main lib; git -C lib $c; git init -q -b main app; git -C app $c
case $m in abs) git -C lib worktree add -q -b linked ../app/sub;; rel) git -C lib worktree add -q --relative-paths -b linked ../app/sub;;
fake) git -C lib worktree add -q -b linked ../app/sub; echo 'gitdir: ../../lib/.git/worktrees/sub' > app/sub/.git; echo '../../../../app/sub/.git' > lib/.git/worktrees/sub/gitdir;; esac
cat app/sub/.git
show() { [ $m = fake ] && ver "$1" "$2"; echo "[$m] $1: git=[$(git --no-optional-locks -C app status --porcelain 2>&1 | head -2 | tr '\n' '|')]"; for d in $D; do echo "    $(basename $d): [$(timeout 20 $d 2>&1 | grep -v ^end | head -3 | cut -c1-200 | tr '\n' '|')]"; done; }
ver() { :; }
D="$*"; git -C app add sub 2>/dev/null; git -C app $c
show "staged and committed"
git -C lib $c; show "commit on the other repository's main"
git -C app/sub $c; show "commit on the linked branch"
if [ $m = fake ]; then git -C lib config core.repositoryformatversion 1; git -C lib config extensions.relativeWorktrees true; m=fake+ext; show "same, with the extension set"; fi
git -C app/sub checkout -q --detach HEAD~1 2>/dev/null; show "linked checkout back on the staged commit"
