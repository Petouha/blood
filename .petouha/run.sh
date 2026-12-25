set -u
mkdir -p out; blood build --dev blood.drive.main -o out/blood-dev 2>&1 | tail -5; ls -la out
echo "##### bsqlite with the compiler of the pull request"; ./out/blood-dev build bsqlitecli.main -o out/bsqlite-pr 2>&1 | tail -3
echo "##### bsqlite with 0.0.22"; blood build bsqlitecli.main -o out/bsqlite-old 2>&1 | tail -3
sudo apt-get install -y -qq sqlite3 >/dev/null 2>&1; cd out
for v in old pr; do for c in '>&-' '2>&-' '<&-' '<&- >&- 2>&-'; do rm -f $v.db; ./bsqlite-$v $v.db 'create table t(x); insert into t values (1),(2)'; eval "./bsqlite-$v $v.db \"select 'hello hello hello hello' from t\" $c" > o.txt 2> e.txt; code=$?; eval "./bsqlite-$v $v.db 'select nope from t' $c" > o.txt 2> e.txt; echo "RESULT $v closed [$c] exit $code rows=$(sqlite3 $v.db 'select count(*) from t' 2>&1 | head -1) integrity=$(sqlite3 $v.db 'pragma integrity_check' 2>&1 | head -1)"; done; done
