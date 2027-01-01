#!/bin/sh
# The drivers and programs that WIN98PC takes, already built, from its two
# sister repositories:
#
#   built/win98-drivers/     every driver
#   built/win98-apps/        every program
#
# Each has its files where that repository's build puts them, and a
# SOURCE.TXT that names the commit they come from. The same commit builds
# the same files byte for byte, so that is all it takes to check them.
#
#   ./update.sh win98-drivers|win98-apps [commit]
#       build that commit (default: what is on GitHub's main) and copy its
#       files in here. The commit must be on GitHub.
#   ./update.sh --check win98-drivers|win98-apps
#       build the commit SOURCE.TXT names and compare: fails if any file
#       here differs.
#
# The repository has to be checked out next to this one (or in $CHECKOUT).
# It is built in a temporary worktree: the checkout itself is not touched.
set -eu
root=$(cd "$(dirname "$0")" && pwd)
check=0
if [ "${1:-}" = --check ]; then check=1; shift; fi
repo=${1:-}
# parts: the folders to build. files: what is taken, as named under build/
case $repo in
win98-drivers)
    parts="cards camera laptop network bluetooth"
    files="cards/sd/RICOHSD.MPD cards/sd/RICOHSD.INF
           cards/memstick/RICOHMS.MPD cards/memstick/RICOHMS.INF
           camera/W98CAM.SYS camera/W98CAM.INF camera/README.TXT
           laptop/W98KEYS.VXD laptop/W98CPU.VXD laptop/samsung-n150/W98KEYS.VXD
           network/wifi/W98ATH.SYS network/wifi/W98ATH.INF network/wifi/ATHLOOK.EXE
           network/ethernet/W98ALC.SYS network/ethernet/W98ALC.INF network/ethernet/ALCLOOK.EXE
           network/W98WIFI.VXD
           bluetooth/W98BT.SYS bluetooth/W98BT.INF" ;;
win98-apps)
    parts="camera laptop network bluetooth"
    files="camera/CAMERA.EXE
           laptop/FNKEYS.EXE laptop/FNHOOK.DLL laptop/LAPMGR.EXE laptop/samsung-n150/LAPMGR.EXE
           network/NETTRAY.EXE
           bluetooth/BTTRAY.EXE" ;;
*)
    echo "usage: $0 [--check] win98-drivers|win98-apps [commit]" >&2
    exit 2 ;;
esac
dst=$root/built/$repo
src=$(cd "${CHECKOUT:-$root/../$repo}" && pwd)
git -C "$src" rev-parse --git-dir >/dev/null
git -C "$src" fetch -q origin
if [ $check = 1 ]; then
    want=$(tr -d '\r' < "$dst/SOURCE.TXT" | sed -n 's/^Commit: *//p')
    [ -n "$want" ] || { echo "built/$repo/SOURCE.TXT names no commit" >&2; exit 1; }
else
    want=${2:-origin/main}
fi
commit=$(git -C "$src" rev-parse --verify "$want^{commit}")
if [ -z "$(git -C "$src" branch -r --contains "$commit")" ]; then
    echo "$repo $commit is not on GitHub: push it first" >&2
    exit 1
fi

work=$(mktemp -d)
trap 'git -C "$src" worktree remove --force "$work/tree" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
git -C "$src" worktree add -q --detach "$work/tree" "$commit"
# the parts do not depend on each other: built at the same time
pids=
for p in $parts; do
    (cd "$work/tree" && ./build.sh "$p") > "$work/$p.log" 2>&1 & pids="$pids $!:$p"
done
bad=0
for j in $pids; do
    wait "${j%%:*}" || { echo "$repo: ${j#*:} did not build:" >&2; tail -20 "$work/${j#*:}.log" >&2; bad=1; }
done
[ $bad = 0 ] || exit 1
for f in $files; do
    [ -f "$work/tree/build/$f" ] || { echo "$repo $commit has no $f after its build" >&2; exit 1; }
done

if [ $check = 1 ]; then
    for f in $files; do
        if cmp -s "$work/tree/build/$f" "$dst/$f"; then
            echo "same      $f"
        else
            echo "DIFFERENT $f"
            bad=1
        fi
    done
    [ $bad = 0 ] && echo "built/$repo is what $repo $commit builds"
    exit $bad
fi

# the folder holds only that repository's files: empty it, then fill it
mkdir -p "$dst"
find "$dst" -type f -delete
find "$dst" -mindepth 1 -type d -empty -delete
for f in $files; do
    mkdir -p "$dst/$(dirname "$f")"
    cp "$work/tree/build/$f" "$dst/$f"
done
{
    printf 'Built from %s\r\n' "$(git -C "$src" remote get-url origin)"
    printf 'Commit: %s\r\n' "$commit"
    printf 'Date: %s\r\n' "$(git -C "$src" log -1 --format=%cs "$commit")"
    printf 'Subject: %s\r\n' "$(git -C "$src" log -1 --format=%s "$commit")"
    printf '\r\n'
    printf 'with its build.sh. The same commit builds these files byte for byte;\r\n'
    printf './update.sh --check %s compares them.\r\n' "$repo"
} > "$dst/SOURCE.TXT"
echo "built/$repo: $(git -C "$src" log -1 --format='%h %s' "$commit")"
(cd "$dst" && find . -type f | sort | xargs ls -l)
