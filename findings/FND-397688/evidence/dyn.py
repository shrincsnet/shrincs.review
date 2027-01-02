#!/usr/bin/env python3
"""dyn.py tag arch fn n [seed] [model]: run fn with n random secrets, check outputs against the pin's pure-Python reference, report secret-dependent instruction counts by function/line"""
import sys,os,subprocess as S,random,collections as C,re,bisect,importlib.util,tempfile
R='/work/s448run/'
sp=importlib.util.spec_from_file_location('ref',R+'pin/tests/reference.py'); ref=importlib.util.module_from_spec(sp); sp.loader.exec_module(ref)
OD=os.environ.get('OD','llvm-objdump-18')
def sign(sk,dg,aux): r=ref.signature(int.from_bytes(sk,'little'),dg,aux); return r if isinstance(r,bytes) else r[-1]
def main():
    tag,arch,fn,n=sys.argv[1:5]; n=int(n); seed=int(sys.argv[5]) if len(sys.argv)>5 else 1; model=sys.argv[6] if len(sys.argv)>6 else '-1'
    rnd=random.Random(seed); elf=R+'work/%s/x.elf'%tag; inp=[]; exp=[]; dg=rnd.randbytes(32); aux=rnd.randbytes(32)
    M=os.environ.get('MODE','sign'); L=ref.L; KB=[int(x) for x in os.environ.get('KB','').split(',') if x]; kb=iter(KB*1000)
    r56=lambda: ((lambda b: (1<<(b-1)|rnd.getrandbits(b-1)) % L)(next(kb)) if KB else rnd.randrange(1,L)).to_bytes(56,'little'); I=lambda z:int.from_bytes(z,'little'); e0=rnd.randrange(1,L).to_bytes(56,'little'); rep=os.environ.get('REPEAT')
    BO='big' if open(elf,'rb').read(6)[5]==2 else 'little'
    fe=lambda: b''.join(rnd.getrandbits(28).to_bytes(4,BO) for _ in range(16)); fv=lambda z: sum(int.from_bytes(z[4*i:4*i+4],BO)<<(28*i) for i in range(16))%ref.P
    # mode: input sizes, output length, generator, expected
    T={'sign':('56,32,32',112,lambda:r56()+dg+aux,lambda z:sign(z[:56],dg,aux)),
       'mul':('56,56',56,lambda:e0+r56(),lambda z:(I(z[:56])*I(z[56:])%L).to_bytes(56,'little')),   # fixed public challenge e, random secret x
       'add':('56,56',56,lambda:r56()+r56(),lambda z:((I(z[:56])+I(z[56:]))%L).to_bytes(56,'little')),
       'sub':('56,56',56,lambda:r56()+r56(),lambda z:((I(z[:56])-I(z[56:]))%L).to_bytes(56,'little')),
       'parse':('56',56,r56,lambda z:z),
       'wide':('112',56,lambda:rnd.randbytes(112),lambda z:(I(z)%L).to_bytes(56,'little')),
       'femul':('64,64',64,lambda:fe()+fe(),lambda z:fv(z[:64])*fv(z[64:])%ref.P),
       'fesq':('64',64,fe,lambda z:fv(z)**2%ref.P),
       'fsel':('64,64',64,lambda:fe()+fe(),lambda z:None),
       'pub':('56',56,r56,lambda z:ref.public(I(z)))}[M]
    for i in range(n): inp.append(inp[0] if rep and i else T[2]())
    f=tempfile.NamedTemporaryFile(delete=False); f.write(b''.join(inp)); f.close()
    out=S.run([R+'bin/run',elf,arch,model,fn,f.name,T[0],str(T[1])],stdin=S.DEVNULL,capture_output=True,text=True,timeout=3000)
    if out.stderr: print('stderr',out.stderr[:400])
    # disassembly addresses
    ad=[];tx={};cur='';fnm=[]
    od=os.environ.get('ODF','').split()
    for l in S.run([OD,'-d','--no-show-raw-insn']+od+[elf],capture_output=True,text=True).stdout.split('\n'):
        m=re.match(r'^([0-9a-f]+) <(.*)>:',l)
        if m:
            if not re.match(r'\.L0|\.LBB|\$|\.LJTI',m[2]): cur=m[2]
            continue
        m=re.match(r'^\s*([0-9a-f]+):\s*(.*)',l)
        if m: a=int(m[1],16); ad.append(a); tx[a]=(cur,m[2])
    runs=[];cnt=None
    for l in out.stdout.split('\n'):
        if l.startswith('R '): p=l.split(); cnt=C.Counter(); runs.append((p[1],bytes.fromhex(p[2]),cnt))
        elif l:
            a,s,k=l.split(); a=int(a,16); s=int(s,16); i=bisect.bisect_left(ad,a); k=int(k)
            while i<len(ad) and ad[i]<a+s: cnt[ad[i]]+=k; i+=1
    chk=(lambda r:fv(r)) if M in('femul','fesq') else (lambda r:r)
    ok=sum(T[3](k)==chk(r[1]) for k,r in zip(inp,runs)); tot=[sum(r[2].values()) for r in runs]
    print('per-run insns',tot) if os.environ.get('PR') else 0
    print('%s %s n=%d seed=%d correct %d/%d insns %d..%d spread %d distinct %d'%(tag,fn,n,seed,ok,n,min(tot),max(tot),max(tot)-min(tot),len(set(tot))))
    var={a for r in runs for a in r[2] if len({q[2][a] for q in runs})>1}
    by=C.Counter(tx[a][0] for a in var); print(' varying PCs %d in %s'%(len(var),dict(by)))
    if os.environ.get('FS'):
        for g in sorted({tx[a][0] for a in var}): print('  per-run insns in %-28s %s'%(g,[sum(c for a,c in r[2].items() if tx.get(a,('',))[0]==g) for r in runs]))
    if var:
        va=sorted(a for a in var); q='\n'.join(hex(a) for a in va)
        o=S.run(['llvm-symbolizer-18','--obj='+elf,'--no-inlines','--functions=none'],input=q,capture_output=True,text=True).stdout.split('\n\n')
        ln=C.defaultdict(list)
        for a,x in zip(va,o): ln[(tx[a][0],re.sub(r'^.*/','',x.strip()).rsplit(':',1)[0])].append(a)
        for (g,x),A in sorted(ln.items())[:int(os.environ.get('MAXL','60'))]: print('   %-34s %-22s PCs %d  e.g. %x %s  counts %s'%(g[:34],x,len(A),A[0],tx[A[0]][1].replace('\t',' ')[:40],sorted({r[2][A[0]] for r in runs})[:6]))
    os.unlink(f.name)
main()
