#!/usr/bin/env python3
# tr.py <qemu> <bin> <op> <seedA> <seedB> [more args for both]: compare TB traces, per-symbol counts
import subprocess,sys,collections,re,os
q,b,op,sa,sb=sys.argv[1:6]; extra=sys.argv[6:]
def run(seed):
    log='/tmp/tr_%s_%s.log'%(os.getpid(),seed)
    subprocess.run([q,'-d','exec,nochain','-D',log,b,op,seed]+extra,check=True,stdout=subprocess.DEVNULL)
    seq=[];cnt=collections.Counter()
    with open(log) as f:
        for l in f:
            m=re.match(r'Trace \d+: \S+ \[[0-9a-f]+/([0-9a-f]+)/[^\]]*\] ?(\S*)',l)
            if m: seq.append(int(m.group(1),16)); cnt[m.group(2)]+=1
    os.unlink(log); return seq,cnt
A,ca=run(sa); B,cb=run(sb)
print('len',len(A),len(B))
n=min(len(A),len(B)); i=next((k for k in range(n) if A[k]!=B[k]),n)
print('first divergence at',i, hex(A[i]) if i<len(A) else '-', hex(B[i]) if i<len(B) else '-')
for s in sorted(set(ca)|set(cb)):
    if ca[s]!=cb[s]: print('  DIFF',s,ca[s],cb[s])
if len(sys.argv)>0 and os.environ.get('CTX'):
    import bisect
    nm=subprocess.run([os.environ.get('NM','nm'),'-n',b],capture_output=True,text=True).stdout.split('\n')
    syms=[(int(x.split()[0],16),x.split()[2]) for x in nm if len(x.split())==3 and x.split()[1] in 'tTwW']
    addrs=[s[0] for s in syms]
    def sym(a): j=bisect.bisect_right(addrs,a)-1; return '%s+%x'%(syms[j][1],a-syms[j][0])
    for k in range(max(0,i-8),min(n,i+4)): print(k, sym(A[k]), sym(B[k]))
