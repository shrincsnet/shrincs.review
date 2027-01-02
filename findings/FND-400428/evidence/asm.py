# prints the instructions of secp521r1_adaptor_extract around schnorrsig/main_impl.h:309 from out/ (run repro.sh first)
import re
for w in ('INT64','INT128_STRUCT'):
  for m in ('i586','i686'):
    T=open('out/%s.%s.Oz.s'%(w,m)).read().split('\n');files={}
    for l in T:
        x=re.match(r'\s*\.file\s+(\d+)\s+(?:"[^"]*"\s+)?"([^"]+)"',l)
        if x: files[x[1]]=x[2].split('/')[-1]
    on=False;loc=None;out=[];hit=[]
    for l in T:
        if l.startswith('secp521r1_adaptor_extract:'): on=True
        elif on and re.match(r'^\.Lfunc_end',l): break
        x=re.match(r'\s*\.loc\s+(\d+)\s+(\d+)',l)
        if x: loc=(files.get(x[1]),int(x[2]))
        if on and (re.match(r'\s+[a-z]',l) and not re.match(r'\s+\.',l) or re.match(r'^\.LBB',l)):
            out.append((loc,l.split('#')[0].rstrip()))
            if loc==('main_impl.h',309): hit.append(len(out)-1)
    print('=== clang 18.1.3 -march=%s -Oz %s  secp521r1_adaptor_extract  (instructions attributed to main_impl.h:309 marked *)'%(m,w))
    a,b=max(0,hit[0]-6),min(len(out),hit[-1]+8)
    for i in range(a,b): print('%s %-18s %s'%('*' if i in hit else ' ', '%s:%s'%(out[i][0] or ('',0)),out[i][1]))
