set -u; mkdir -p out; (sudo apt-get install -y -qq sqlite3 gcc >/dev/null 2>&1); sqlite3 --version
blood build bsqlitecli.main -o out/bsqlite-dev 2>&1 | tail -1; git apply .petouha/fix.patch; blood build bsqlitecli.main -o out/bsqlite-patched 2>&1 | tail -1
cc -shared -fPIC .petouha/slow.c -o out/slow.so; S=$PWD/out/slow.so
echo "##### without the patch"; for m in wal delete; do python3 .petouha/race.py out/bsqlite-dev 6 $m; done
echo "##### with the patch: four writers at once"; for a in "wal" "delete" "wal mix" "delete mix" "wal $S" "delete $S"; do python3 .petouha/race.py out/bsqlite-patched 25 $a; done
echo "##### with the patch: writer killed"; for m in wal delete; do python3 .petouha/kill.py out/bsqlite-patched 25 $m; done; true
