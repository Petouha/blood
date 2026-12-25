# kill.py BINARY SECONDS MODE: a writer is killed (SIGKILL) at a random moment on an empty app.db beside a leftover; every row it had confirmed must survive
import subprocess as s,sys,os,shutil,tempfile,time,collections,random,signal
B,secs,mode=os.path.abspath(sys.argv[1]),float(sys.argv[2]),sys.argv[3]; root=tempfile.mkdtemp(dir=os.path.dirname(os.path.abspath(__file__)))
crash='''import sqlite3,os,sys
c=sqlite3.connect('app.db',isolation_level=None);c.execute('pragma journal_mode='+sys.argv[1]);c.execute('create table old(x)')
c.executemany('insert into old values(?)',[('x'*500,)]*100);c.execute('pragma cache_size=2');c.execute('begin');c.execute('update old set x=x||x');os._exit(0)'''
os.mkdir(root+'/seed'); s.run([sys.executable,'-I','-c',crash,mode],cwd=root+'/seed',check=True); left='app.db-wal' if mode=='wal' else 'app.db-journal'
q=f"PRAGMA journal_mode={'WAL' if mode=='wal' else 'DELETE'}; CREATE TABLE t(n INTEGER);"+''.join(f"INSERT INTO t VALUES ({i}); SELECT 'row{i}';" for i in range(12))
t=time.monotonic(); d=root+'/r'; os.mkdir(d); s.run([B,'app.db',q],cwd=d,capture_output=True); full=time.monotonic()-t
random.seed(1); n=0; c=collections.Counter(); bad=[]; end=time.monotonic()+secs
while time.monotonic()<end:
    shutil.rmtree(d,ignore_errors=True); os.mkdir(d); shutil.copy(root+'/seed/'+left,d); open(d+'/app.db','w').close()
    with open(d+'/out','w') as o: p=s.Popen([B,'app.db',q],cwd=d,stdout=o,stderr=s.DEVNULL)
    time.sleep(random.random()*full*1.1); p.send_signal(signal.SIGKILL); p.wait()
    ack={int(x[3:]) for x in open(d+'/out').read().split() if x.startswith('row')}; n+=1; c['confirmed rows']+=len(ack); c['killed before the end']+=p.returncode<0
    tool=(B,'sqlite3')[n%2]; r=s.run([tool,'app.db','select name from sqlite_schema; pragma integrity_check'],cwd=d,capture_output=True,text=True)
    if 'old' in r.stdout: c['OLD TABLE BACK']+=1
    if 'ok' not in r.stdout: c['not ok: '+(r.stderr or r.stdout).strip()[:60]]+=1
    rows={int(x) for x in s.run([tool,'app.db','select n from t'],cwd=d,capture_output=True,text=True).stdout.split()}
    if not ack<=rows: c['LOST CONFIRMED ROW']+=1; bad.append((n,sorted(ack-rows),tool[-8:]))
print('kill',os.path.basename(B),mode,'rounds',n,dict(c),bad[:3])
