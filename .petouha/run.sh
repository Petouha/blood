set -u; R=$PWD; mkdir -p out; blood --version; (sudo apt-get install -y -qq sqlite3 >/dev/null 2>&1)
export GIT_AUTHOR_NAME=a GIT_AUTHOR_EMAIL=a@example.com GIT_COMMITTER_NAME=a GIT_COMMITTER_EMAIL=a@example.com
W=$(mktemp -d); cp -r .petouha/* $W; blood build bsqlitecli.main -o out/bsqlite 2>&1 | tail -1
for p in cl substatus repro; do (cd $W/$p; [ $p = cl ] || blood pkg lock 2>&1 | tail -1; blood build . -o $R/out/$p 2>&1 | tail -1); done
echo "##### 5243"; mkdir $W/t; (cd $W/t; $R/out/cl >&- 2>/dev/null; echo "RESULT 5243 data: $(tr '\n' '|' < data)"; $R/out/bsqlite a.db 'create table t(x); insert into t values (1),(2)'; $R/out/bsqlite a.db "select 'hello hello hello hello' from t" >&-; echo "RESULT 5243 exit $? rows: $(sqlite3 a.db 'select count(*) from t' 2>&1 | head -1)")
echo "##### 5245"; cp .petouha/silent.sh $W; (cd $W; echo "RESULT 5245 shutdown: $(bash silent.sh $R/out/repro 3)")
for k in ctime:5265 sub:5288; do mkdir $W/${k%%:*}; (cd $W/${k%%:*}; bash ../${k%%:*}.sh >/dev/null 2>&1; echo "RESULT ${k##*:} git: $(git -C app status --porcelain | tr '\n' '|') blood: $($R/out/substatus | tr '\n' '|')"); done
mkdir $W/j; (cd $W/j; cp $R/out/bsqlite .; PATH=$PWD:$PATH; echo "RESULT 5359 delete: $(bash ../journal.sh 2>&1 | tail -4 | tr '\n' ' ')"; sed 's/crash.py delete /crash.py wal /' ../journal.sh > w.sh; echo "RESULT 5359 wal: $(bash w.sh 2>&1 | tail -2 | tr '\n' ' ')"); true
