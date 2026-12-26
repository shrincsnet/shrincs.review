import hashlib,random,subprocess,sys
def H(b): return hashlib.sha256(b).digest()[:16]
def adrs(h,i,t,w1=0,w2=0,w3=0): return bytes([h])+i.to_bytes(8,'big')+bytes([t])+w1.to_bytes(4,'big')+w2.to_bytes(4,'big')+w3.to_bytes(4,'big')
def th(pk,a,m): return H(pk+bytes(48)+a+m)
def digits(x): return [d for b in x for d in (b>>4,b&15)]
def grind(pk,dg,h,i,c): return H(pk+bytes(48)+adrs(h,i,22)[:10]+dg+bytes(4)+c.to_bytes(2,'big'))
def chain(n,s,e,pk,h,i,ci):
    for j in range(s,e): n=th(pk,adrs(h,i,16,0,ci,j),n)
    return n
def pfs(sig,dg,pk,h,i):
    c=int.from_bytes(sig[:2],'big'); ix=digits(grind(pk,dg,h,i,c))
    if sum(ix)!=240: return None
    tips=b''.join(chain(sig[2+16*k:18+16*k],ix[k],15,pk,h,i,k) for k in range(32))
    return th(pk,adrs(h,i,17),tips)
random.seed(30)
cases=[]
ranges=[(0x7f00,0x80ff),(0xff00,0xffff),(0x8000,0xbfff),(0xc000,0xfffe),(0,0xff),(0x100,0x1ff)]
for k in range(60):
    pk=random.randbytes(16);dg=random.randbytes(32)
    h=random.choice([0,255,random.randrange(256)]);i=random.choice([0,2**64-1,random.getrandbits(64)])
    lo,hi=ranges[k%len(ranges)]
    good=[c for c in range(lo,hi+1) if sum(digits(grind(pk,dg,h,i,c)))==240]
    if not good: continue
    pick=[good[0],good[-1]]+random.sample(good,min(2,len(good)))
    for c in pick:
        cases.append((pk,dg,h,i,c.to_bytes(2,'big')+random.randbytes(512)))
    bad=next(c for c in range(hi,lo-1,-1) if sum(digits(grind(pk,dg,h,i,c)))!=240)
    cases.append((pk,dg,h,i,bad.to_bytes(2,'big')+random.randbytes(512)))
    for m in (0x8000,0x0100,0x0001):
        c2=good[0]^m
        cases.append((pk,dg,h,i,c2.to_bytes(2,'big')+random.randbytes(512)))
inp=''.join(f"{pk.hex()} {dg.hex()} {h} {i} {s.hex()}\n" for pk,dg,h,i,s in cases)
out=subprocess.run(['./v'],input=inp,capture_output=True,text=True).stdout.splitlines()
bad=0;acc=0;hiacc=0
for (pk,dg,h,i,s),line in zip(cases,out):
    r=pfs(s,dg,pk,h,i)
    e='-1 ' if r is None else '0 '+r.hex()
    if r is not None:
        acc+=1
        if int.from_bytes(s[:2],'big')>=0x8000: hiacc+=1
    if line!=e: bad+=1;print('MISMATCH',h,i,s[:2].hex(),line,e)
print('cases',len(cases),'lines',len(out),'accepted',acc,'accepted_counter>=0x8000',hiacc,'bad',bad)
