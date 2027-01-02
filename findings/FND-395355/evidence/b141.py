import hashlib,struct
H=lambda b:hashlib.sha256(hashlib.sha256(b).digest()).digest()
vi=lambda n:bytes([n]) if n<253 else b'\xfd'+struct.pack('<H',n)
def ser(tx,wit):
    o=struct.pack('<i',2)+(b'\0\1' if wit else b'')+vi(len(tx['in']))
    for t,i,ss,_ in tx['in']: o+=t+struct.pack('<I',i)+vi(len(ss))+ss+b'\xff'*4
    o+=vi(len(tx['out']))
    for v,s in tx['out']: o+=struct.pack('<q',v)+vi(len(s))+s
    if wit:
        for *_,w in tx['in']: o+=vi(len(w))+b''.join(vi(len(x))+x for x in w)
    return o+b'\0'*4
txid=lambda tx:H(ser(tx,0))
def wprog(s): return 4<=len(s)<=42 and (s[0]==0 or 0x51<=s[0]<=0x60) and s[1]==len(s)-2
def wtxid_141(tx,prev):   # BIP141 L47-59 as written: new formula, except "all txins are not witness program"
    return txid(tx) if not any(wprog(p) for p in prev) else H(ser(tx,1))
def wtxid_144(tx,prev):   # BIP144 L77/L97-99, Bitcoin Core: empty witness -> old serialization
    return txid(tx) if not any(i[3] for i in tx['in']) else H(ser(tx,1))
def root(l):
    while len(l)>1:
        if len(l)&1:l=l+l[-1:]
        l=[H(l[i]+l[i+1]) for i in range(0,len(l),2)]
    return l[0]
commit=lambda l:H(root([b'\0'*32]+l)+b'\0'*32).hex()
for nm,spk in (('v1, 2-byte program 4e73 (pay-to-anchor)',bytes.fromhex('51024e73')),('v3, 32-byte program',b'\x53\x20'+b'\x11'*32),('control: P2PKH-style non-witness output',bytes.fromhex('76a914')+b'\x22'*20+b'\x88\xac')):
    tx={'in':[(b'\x33'*32,0,b'',[])],'out':[(0,b'\x6a')]}
    a,b=wtxid_141(tx,[spk]),wtxid_144(tx,[spk])
    print(nm,'\n  txid      ',txid(tx).hex(),'\n  BIP141 txt',a.hex(),'\n  BIP144    ',b.hex(),'\n  commitment BIP141',commit([a]),'\n  commitment BIP144',commit([b]),'->','SAME' if a==b else 'DIFFERENT: one side rejects the block')
print('\n== funding chain')
# real secp256k1 ECDSA (RFC-free random k) over legacy sighash; Bob re-signs his own input
p=2**256-2**32-977;n=0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G=(0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)
def add(P,Q):
    if P is None:return Q
    if Q is None:return P
    if P[0]==Q[0]:
        if (P[1]+Q[1])%p==0:return None
        l=3*P[0]**2*pow(2*P[1],-1,p)
    else:l=(Q[1]-P[1])*pow(Q[0]-P[0],-1,p)
    x=(l*l-P[0]-Q[0])%p;return x,(l*(P[0]-x)-P[1])%p
def mul(k,P=G):
    R=None
    while k:
        if k&1:R=add(R,P)
        P=add(P,P);k>>=1
    return R
def der(x): b=x.to_bytes(33,'big').lstrip(b'\0'); b=(b'\0' if b[0]>127 else b'')+b; return b'\2'+bytes([len(b)])+b
def sign(d,z,k):
    r=mul(k)[0]%n;s=pow(k,-1,n)*(z+r*d)%n;s=min(s,n-s);b=der(r)+der(s);return (r,s),b'\x30'+bytes([len(b)])+b+b'\1'
def verify(Q,z,rs): r,s=rs;w=pow(s,-1,n);return add(mul(z*w%n),mul(r*w%n,Q))[0]%n==r
pk=lambda d:(lambda P:bytes([2+(P[1]&1)])+P[0].to_bytes(32,'big'))(mul(d))
h160=lambda b:hashlib.new('ripemd160',hashlib.sha256(b).digest()).digest()
bob=0xB0B;alice=0xA11CE;spkB=b'\x76\xa9\x14'+h160(pk(bob))+b'\x88\xac'
ms=b'\x52\x21'+pk(alice)+b'\x21'+pk(bob)+b'\x52\xae'; out=[(10**8,b'\0\x20'+hashlib.sha256(ms).digest())]
inA=(b'\xaa'*32,0,b'',[b'sigA',pk(alice)])
z=int.from_bytes(H(ser({'in':[inA,(b'\xbb'*32,0,spkB,[])],'out':out},0)+struct.pack('<I',1)),'big')  # legacy SIGHASH_ALL, input 1
ids=[]
for k in(12345,67890):
    rs,sg=sign(bob,z,k);ss=vi(len(sg))+sg+b'\x21'+pk(bob)
    t={'in':[inA,(b'\xbb'*32,0,ss,[])],'out':out};ids.append(txid(t)[::-1].hex());print('Bob legacy P2PKH input, signature',k,'valid',verify(mul(bob),z,rs),'funding txid',ids[-1])
print('Alice input segwit in both; funding txid changed:',ids[0]!=ids[1],'-> refund pre-signed for the first outpoint cannot spend the second')
ids=[txid({'in':[inA,(b'\xbb'*32,0,b'',[b'sigB%d'%k,pk(bob)])],'out':out})[::-1].hex() for k in(1,2)]
print('control, Bob input P2WPKH: funding txid unchanged:',ids[0]==ids[1])
