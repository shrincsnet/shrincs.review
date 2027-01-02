"""Population run: N random secret keys and digests through the full sign call of the instrumented tree.
Writes runs/pop.npz with res[N][seg][site][order][model], lz of key and nonce."""
import random, numpy as np, sys
from s1lib import *
N=int(sys.argv[1]) if len(sys.argv)>1 else 300
random.seed(448_2026)
keys=[random.randrange(1,L) for _ in range(N)]
digs=[random.getrandbits(256).to_bytes(32,'big') for _ in range(N)]
out,res,_=run([f"pub {h56(k)} p{i}" for i,k in enumerate(keys)],"runs/pop_pub.txt")
pks=[bytes.fromhex(o.split('pk=')[1]) for o in out]
ks=[nonce(keys[i],pks[i],digs[i],None) for i in range(N)]
cmds=[f"sign {h56(keys[i])} {digs[i].hex()} - s{i}" for i in range(N)]
out,res,_=run(cmds,"runs/pop_sign.txt")
bad=[o for o in out if 'verify=0' not in o]
assert not bad, bad[:3]
# cross-check the reference nonce: R = first 56 bytes of sig must equal encode(k*G) -> compare with pub of k
out2,_,_=run([f"pub {h56(ks[i])} k{i}" for i in range(8)],"runs/pop_chk.txt")
for i in range(8):
    assert out2[i].split('pk=')[1]==out[i].split('sig=')[1][:112], i
arr=np.stack([res[f"s{i}"] for i in range(N)])
np.savez_compressed("runs/pop.npz",res=arr,lzx=np.array([lz446(k) for k in keys]),lzk=np.array([lz446(k) for k in ks]))
print("ok",arr.shape,"lzk max",max(lz446(k) for k in ks),"events per sign",arr[0,:,:,0,0].sum(),"by seg",arr[0,:,:,0,0].sum(axis=1))
