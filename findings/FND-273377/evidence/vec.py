# generates kill vectors: verify at crafted counters, sign at the smallest counter >= 512
import hashlib,random,json
def H(b): return hashlib.sha256(b).digest()[:16]
def adrs(h,i,t,w1=0,w2=0,w3=0): return bytes([h])+i.to_bytes(8,'big')+bytes([t])+w1.to_bytes(4,'big')+w2.to_bytes(4,'big')+w3.to_bytes(4,'big')
def th(pk,a,m): return H(pk+bytes(48)+a+m)
def digits(x): return [d for b in x for d in (b>>4,b&15)]
def grind(pk,dg,h,i,c): return H(pk+bytes(48)+adrs(h,i,22)[:10]+dg+bytes(4)+c.to_bytes(2,'big'))
def chain(n,s,e,pk,h,i,ci):
    for j in range(s,e): n=th(pk,adrs(h,i,16,0,ci,j),n)
    return n
def prf(pk,sk,h,i,bal,dep,ci): return th(pk,adrs(h,i,21,bal*2**24+dep*2**16,ci,0),sk)
def pfs(sig,dg,pk,h,i):
    c=int.from_bytes(sig[:2],'big'); ix=digits(grind(pk,dg,h,i,c))
    if sum(ix)!=240: return None
    tips=b''.join(chain(sig[2+16*k:18+16*k],ix[k],15,pk,h,i,k) for k in range(32))
    return th(pk,adrs(h,i,17),tips)
def mincounter(pk,dg,h,i):
    for c in range(65536):
        if sum(digits(grind(pk,dg,h,i,c)))==240: return c
pk=bytes(range(16)); sk=bytes(range(16,32)); h=0; i=0
V=[]  # verify vectors
rnd=random.Random(7)
dg=bytes(rnd.randrange(256) for _ in range(32))
for lo in (0x0200,0x1000,0x8000,0xff00):
    c=next(c for c in range(lo,65536) if sum(digits(grind(pk,dg,h,i,c)))==240)
    sig=c.to_bytes(2,'big')+bytes((7*k+3)&255 for k in range(512))
    V.append((pk,dg,h,i,sig,pfs(sig,dg,pk,h,i)))
# sign vector: first digest whose minimal counter is >= 512
S=None;n=0
while S is None:
    d2=hashlib.sha256(b'seed%d'%n).digest(); n+=1
    c=mincounter(pk,d2,h,i)
    if c is not None and c>=512: S=(d2,c)
dg2,c2=S
sig2=bytearray(c2.to_bytes(2,'big'))
ix=digits(grind(pk,dg2,h,i,c2))
for k in range(32): sig2+=chain(prf(pk,sk,h,i,1,0,k),0,ix[k],pk,h,i,k)
json.dump({'verify':[(a.hex(),b.hex(),c,d,e.hex(),(f.hex() if f else None)) for a,b,c,d,e,f in V],'sign':[sk.hex(),pk.hex(),dg2.hex(),h,i,1,0,bytes(sig2).hex(),c2,n]},open('kill.json','w'),indent=0)
print('verify counters',[hex(int.from_bytes(v[4][:2],'big')) for v in V],'sign counter',c2,'digest index',n)
