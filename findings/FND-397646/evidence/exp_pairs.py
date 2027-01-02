"""Fixed two-input pairs for the saved candidates (all inputs are synthetic test values).
 A: key generation with two secret keys of different bit length.
 B: sign with one key and digest, two aux_rand values whose nonces differ in bit length.
 C: sign with two secret keys, same digest, no aux."""
import numpy as np, json
from s1lib import *
def pat(n, mul, bias): return bytes((i*mul+bias) & 0xff for i in range(n))
# secret keys: byte i = (37*i+11) mod 256 (as in tests), reduced into range, with chosen top bits
base=int.from_bytes(pat(56,37,11),'little')
KA=(base % (1<<445)) | (1<<445)            # bit 445 set  (0 leading zero bits)
if KA>=L: KA-=1<<444
KB=(base % (1<<429)) | (1<<429)            # top bit 429  (16 leading zero bits)
KC=(base % (1<<413)) | (1<<413)            # top bit 413  (32 leading zero bits)
assert 0<KA<L and lz446(KA)==0 and lz446(KB)==16 and lz446(KC)==32
D=pat(32,29,7)
out,res,_=run([f"pub {h56(k)} {n}" for n,k in [('KA',KA),('KB',KB),('KC',KC)]],"runs/pairs_pub.txt")
pk={o.split()[1]:bytes.fromhex(o.split('pk=')[1]) for o in out}
# B: search aux_rand = counter (32-byte big-endian) for nonce bit lengths
want={0:None,4:None,8:None,12:None,16:None}
i=0
while any(v is None for v in want.values()) and i<3_000_000:
    aux=i.to_bytes(32,'big'); k=nonce(KA,pk['KA'],D,aux); z=lz446(k)
    if z in want and want[z] is None: want[z]=(i,k)
    i+=1
print("aux search tries",i,{z:(v[0] if v else None) for z,v in want.items()})
cmds=[]
for z,v in want.items():
    if v: cmds.append(f"sign {h56(KA)} {D.hex()} {v[0].to_bytes(32,'big').hex()} B_lz{z}")
for n,k in [('KA',KA),('KB',KB),('KC',KC)]:
    cmds.append(f"sign {h56(k)} {D.hex()} - C_{n}")
out2,res2,_=run(cmds,"runs/pairs_sign.txt")
assert all('verify=0' in o for o in out2), out2
info={'KA':h56(KA),'KB':h56(KB),'KC':h56(KC),'digest':D.hex(),
      'aux':{str(z):(v[0],h56(v[1])) for z,v in want.items() if v},
      'nonce_noaux':{n:[h56(nonce(k,pk[n],D,None)),lz446(nonce(k,pk[n],D,None))] for n,k in [('KA',KA),('KB',KB),('KC',KC)]},
      'pk':{n:pk[n].hex() for n in pk},
      'sig':{o.split()[1]:{'R':o.split('sig=')[1][:112],'s':o.split('sig=')[1][112:]} for o in out2}}   # R and s kept apart (56 bytes each)
json.dump(info,open('runs/pairs_info.json','w'),indent=1)
np.savez_compressed("runs/pairs.npz",**{k:v for k,v in list(res.items())+list(res2.items())})
print(json.dumps(info['nonce_noaux'],indent=0)[:400])
