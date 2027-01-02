#!/bin/bash
# tr2.sh qemu bin : ops 1,3,4,5,6 with pattern inputs
q=$1; b=$2
for op in 1 3 4 5 6; do for pr in "1 255" "128 127" "254 1"; do
 python3 - "$q" "$b" "$op" $pr <<'PY'
import subprocess,sys,re,os,collections
q,b,op,x,y=sys.argv[1:6]
def run(pat):
    log='/tmp/p_%d_%s.log'%(os.getpid(),pat)
    subprocess.run([q,'-d','exec,nochain','-D',log,b,op,'1',pat],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    c=collections.Counter(); s=[]
    for l in open(log):
        m=re.match(r'Trace \d+: \S+ \[[0-9a-f]+/([0-9a-f]+)/[^\]]*\] ?(\S*)',l)
        if m: s.append(m.group(1)); c[m.group(2)]+=1
    os.unlink(log); return s,c
A,ca=run(x); B,cb=run(y)
d=[k for k in set(ca)|set(cb) if ca[k]!=cb[k]]
print('op',op,'pat',x,'vs',y,'same' if A==B else 'DIFFER '+' '.join('%s:%d/%d'%(k,ca[k],cb[k]) for k in d))
PY
done; done
