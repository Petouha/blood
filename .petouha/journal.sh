cat > crash.py <<'EOF'
import sqlite3, os, sys
c = sqlite3.connect('app.db', isolation_level=None)
c.execute('pragma journal_mode=' + sys.argv[1])
c.execute('create table old(x)')
c.executemany('insert into old values(?)', [('x' * 500,)] * 100)
c.execute('pragma cache_size=2')
c.execute('begin')
c.execute('update old set x=x||x')
os._exit(0)  # killed in the middle of a transaction
EOF
rm -f app.db*; python3 crash.py delete   # or: wal
rm -f app.db app.db-shm; : > app.db
bsqlite app.db 'create table new(y); select name from sqlite_schema'
