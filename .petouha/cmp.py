# 400 random files: do bat 0.27.0 and bbat agree on hiding or showing each one?
import random,subprocess,sys
r=random.Random(27); bat,bbat=sys.argv[1:]; bad=0; hidden=0; kinds={}
def hide(t):
    p=subprocess.run([t,'-n','--color=never','--paging=never','f'],capture_output=True); return b'Binary content from' in p.stdout+p.stderr
for i in range(400):
    pre=r.choice([b'']*8+[b'\x89PNG\r\n\x1a\n',b'%PDF-1.4\n',b'PK\x03\x04',b'PK\x05\x06',b'PK\x03\x03',b'GIF89a',b'\x7fELF',b'\xef\xbb\xbf'])
    d=bytearray(pre)
    for _ in range(r.randint(1,12)): d+=bytes(r.choices(b'abc def',k=r.choice([0,3,40,300,1000,1100,9000])))+b'\n'
    for _ in range(r.randint(0,2)):
        lim=r.choice([len(d),min(len(d),1100),min(len(d),1026),min(len(d),8200)]); at=r.randrange(len(pre),lim) if lim>len(pre) else None
        if at is not None: d[at]=0
    open('f','wb').write(d); a,b=hide(bat),hide(bbat); hidden+=a
    if a!=b: bad+=1; kinds[(pre[:4],a)]=kinds.get((pre[:4],a),0)+1
print('RESULT files=400 bat_hides=%d different=%d %s'%(hidden,bad,kinds))
