import re,sys,subprocess,collections
elf,lg=sys.argv[1],sys.argv[2]
nm=subprocess.run(['sparc64-linux-gnu-nm','-S','--defined-only',elf],capture_output=True,text=True).stdout
fr=sorted((int(p[0],16),int(p[0],16)+int(p[1],16),p[3]) for p in (l.split() for l in nm.splitlines()) if len(p)==4 and p[2] in 'tTwW')
pcs=collections.Counter()
for l in open(lg):
    m=re.search(r'\[([0-9a-f]{8})/',l)
    if m: pcs[int(m.group(1),16)]+=1
c=collections.Counter()
for pc,k in pcs.items():
    for a,b,n in fr:
        if a<=pc<b: c[n]+=k; break
    else: c['?']+=k
print('total=%d'%sum(pcs.values()),' '.join(f"{n}={v}" for n,v in sorted(c.items()) if v>300))
