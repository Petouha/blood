# race.py BINARY SECONDS MODE [shim]: N writers start together on an empty app.db beside a leftover log or journal; every exit 0 must leave its row
import subprocess as s,sys,os,shutil,tempfile,time,collections
B,secs,mode=os.path.abspath(sys.argv[1]),float(sys.argv[2]),sys.argv[3]; shim=next((x for x in sys.argv[4:] if x.endswith('.so')),None); mix='mix' in sys.argv[4:]
H=os.path.dirname(os.path.abspath(__file__))+'/'; root=tempfile.mkdtemp(dir=H); env=dict(os.environ)
crash='''import sqlite3,os,sys
c=sqlite3.connect('app.db',isolation_level=None);c.execute('pragma journal_mode='+sys.argv[1]);c.execute('create table old(x)')
c.executemany('insert into old values(?)',[('x'*500,)]*100);c.execute('pragma cache_size=2');c.execute('begin');c.execute('update old set x=x||x');os._exit(0)'''
os.mkdir(root+'/seed'); s.run([sys.executable,'-I','-c',crash,mode],cwd=root+'/seed',check=True); left='app.db-wal' if mode=='wal' else 'app.db-journal'; assert os.path.getsize(root+'/seed/'+left)>0
K=4; end=time.monotonic()+secs; n=0; c=collections.Counter(); bad=[]
while time.monotonic()<end:
    d=f'{root}/r'; shutil.rmtree(d,ignore_errors=True); os.mkdir(d); shutil.copy(root+'/seed/'+left,d); open(d+'/app.db','w').close()
    ps=[]
    for k in range(K):
        e=dict(env); 
        if shim and k==0: e['LD_PRELOAD']=shim
        tool='sqlite3' if (mix and k%2) else B
        sql=(f".timeout 0\n" if tool=='sqlite3' else '')
        q=f"PRAGMA journal_mode={'WAL' if mode=='wal' else 'DELETE'}; CREATE TABLE IF NOT EXISTS t(n INTEGER); INSERT INTO t VALUES ({k})"
        ps.append(s.Popen(['bash','-c','for i in $(seq 400); do "$0" app.db "$1" >/dev/null 2>err.$2 && exit 0; done; cat err.$2 >&2; exit 1',tool,q,str(k)],cwd=d,env=e,stdout=s.DEVNULL,stderr=s.PIPE,text=True))
        if shim and k==0: time.sleep(.1)
    errs=[p.communicate()[1].strip()[:70] for p in ps]; ok={k for k,p in enumerate(ps) if p.returncode==0}
    for e,p in zip(errs,ps):
        if p.returncode: c['refused: '+e]+=1
    c['saved']+=len(ok); n+=1; c['all four saved']+=len(ok)==K
    for tool in (B,'sqlite3'):
        r=s.run([tool,'app.db','select n from t order by n; select name from sqlite_schema; pragma integrity_check'],cwd=d,capture_output=True,text=True); out=r.stdout.split()
        rows={int(x) for x in out if x.isdigit()}
        if not ok<=rows: c[os.path.basename(tool)+' LOST ROW']+=1; bad.append((n,ok,rows,r.stderr[:80]))
        if 'old' in out: c['OLD TABLE BACK']+=1
        if 'ok' not in out: c[os.path.basename(tool)+' not ok: '+(r.stderr or r.stdout).strip()[:60]]+=1
c['all four saved']=c['all four saved']
print(os.path.basename(B),mode,'shim' if shim else '','with sqlite3' if mix else '','rounds',n,dict(c),bad[:3])
