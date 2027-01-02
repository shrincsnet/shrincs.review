#!/usr/bin/env python3
"""mrun.py <schnorr448 checkout> <elf> <model: ibex|e902|arm7> <n> <seed>
Runs schnorr448_sign of the unmodified library in Unicorn for n random secret keys (one fixed digest and aux), checks every signature against the pin's
tests/reference.py, and charges each executed multiply the cycle count the core's multiplier takes for the operand value it looks at:
 ibex (RV32MSlow, data_ind_timing=0, ibex_multdiv_slow.sv MD_OP_MULL): MUL = max(bitlen(rs2),1)+1; MULH/MULHU/MULHSU fixed 33 (no early exit)
 e902 (openE902 cr_iu_mad.v, ff1 on rs2): index of the leading one of rs2 (|rs2| for MUL/MULH), one iteration per bit
 arm7 (ARM7TDMI TRM DDI 0210C 6.20): m = 1..4 by how many upper bytes of Rs are zero (UMULL/UMLAL), zero or one (MUL/MLA/SMULL/SMLAL)
The cycles are also split by phase: "x ladder" = every multiply before the public key is encoded (only x*G has run), "k phase" = the multiplies between
the two Element.encode calls (nonce derivation and k*G), "encode" = inside the two encodings, whose operands become public.
Also prints the executed instruction count (must be identical for all keys) so the difference is in the multiplier only."""
import sys,struct,random,importlib.util,collections,subprocess,re
from unicorn import *
from unicorn.riscv_const import *
from unicorn.arm_const import *
pin,elf,model,n,seed=sys.argv[1],sys.argv[2],sys.argv[3],int(sys.argv[4]),int(sys.argv[5])
sp=importlib.util.spec_from_file_location('ref',pin+'/tests/reference.py'); ref=importlib.util.module_from_spec(sp); sp.loader.exec_module(ref)
F=open(elf,'rb').read(); assert F[4]==1 and F[5]==1
phoff,shoff=struct.unpack_from('<II',F,28); phs,phn,shs,shn=struct.unpack_from('<HHHH',F,42)
rv=model in('ibex','e902')
u=Uc(UC_ARCH_RISCV,UC_MODE_RISCV32) if rv else Uc(UC_ARCH_ARM,UC_MODE_ARM)
segs=[]
for i in range(phn):
    t,off,va,pa,fs,ms,fl,al=struct.unpack_from('<8I',F,phoff+i*phs)
    if t!=1: continue
    lo,hi=va&~0xfff,(va+ms+0xfff)&~0xfff
    for a in range(lo,hi,4096):
        try: u.mem_map(a,4096)
        except UcError: pass
    u.mem_write(va,F[off:off+fs]); segs.append((va,off,fs,fl))
sym={}
for i in range(shn):
    s=struct.unpack_from('<10I',F,shoff+i*shs)
    if s[1]!=2: continue
    so=struct.unpack_from('<10I',F,shoff+s[6]*shs)[4]
    for k in range(s[5]//16):
        nm,val,sz,info,oth,shx=struct.unpack_from('<IIIBBH',F,s[4]+k*16); e=F.index(b'\0',so+nm); sym[F[so+nm:e].decode()]=(val,sz,info&15)
funcs=sorted((v,s,k) for k,(v,s,t) in sym.items() if t==2 and s)
def fn_of(a):
    for v,s,k in funcs:
        if v<=a<v+s: return k
    return '?'
# multiply sites: addresses from the disassembler, operand register decoded from the instruction word
od=subprocess.run(['llvm-objdump-18','-d','--no-show-raw-insn']+([] if rv else ['--triple=armv6'])+[elf],capture_output=True,text=True).stdout
sites={}
for l in od.split('\n'):
    m=re.match(r'^\s*([0-9a-f]+):\s+(\S+)',l)
    if not m: continue
    a=int(m[1],16); mn=m[2]
    if rv and mn in('mul','mulh','mulhu','mulhsu'):
        w=struct.unpack('<I',bytes(u.mem_read(a,4)))[0]; assert w&0x7f==0x33 and w>>25==1
        sites[a]=(mn,UC_RISCV_REG_X0+((w>>20)&31))
    elif not rv and re.fullmatch(r'(mul|mla|umull|umlal|smull|smlal)s?(eq|ne|cs|cc|mi|pl|vs|vc|hi|ls|ge|lt|gt|le)?',mn):
        w=struct.unpack('<I',bytes(u.mem_read(a,4)))[0]; assert (w>>4)&15==9 and (w>>24)&15==0
        sites[a]=(re.match(r'(umull|umlal|smull|smlal|mul|mla)',mn)[1],UC_ARM_REG_R0+((w>>8)&15) if (w>>8)&15<13 else {13:UC_ARM_REG_SP,14:UC_ARM_REG_LR}[(w>>8)&15])
bl=int.bit_length
def cost(mn,v):
    if model=='ibex': return (max(bl(v),1)+1) if mn=='mul' else 33
    if model=='e902':
        if mn in('mul','mulh') and v>>31: v=(-v)&0xffffffff
        return max(bl(v)-1,0)
    if mn in('umull','umlal'): return 1 if v<256 else 2 if v<65536 else 3 if v<1<<24 else 4
    if v>>31: v=~v&0xffffffff
    return 1 if v<256 else 2 if v<65536 else 3 if v<1<<24 else 4
acc=collections.Counter(); cnt=collections.Counter(); st=[0]
def hmul(uc,a,size,ud):
    mn,r=sites[a]; c=cost(mn,uc.reg_read(r)); acc[ud]+=c; cnt[ud]+=1
fnsite={a:fn_of(a) for a in sites}
for a in sites: u.hook_add(UC_HOOK_CODE,hmul,fnsite[a],a,a)
ph={'in':False,'ret':0,'enc':0,'marks':[]}
def hblk(uc,a,size,ud):
    st[0]+=size
    if ph['in'] and a==ph['ret']: ph['in']=False; ph['enc']+=sum(acc.values())-ph['t0']
def henc(uc,a,size,ud):
    if not ph['in']:
        ph['in']=True; ph['ret']=uc.reg_read(UC_RISCV_REG_X1 if rv else UC_ARM_REG_LR)&~1; ph['t0']=sum(acc.values()); ph['marks'].append((ph['t0'],ph['enc']))
ENC=sym['decaf448.Element.encode'][0]; u.hook_add(UC_HOOK_CODE,henc,None,ENC,ENC)
u.hook_add(UC_HOOK_BLOCK,hblk)
STK,DAT,RET=0x70000000,0x60000000,0x50000000
u.mem_map(STK,0x100000); u.mem_map(DAT,0x10000); u.mem_map(RET,0x1000)
rnd=random.Random(seed); dg=rnd.randbytes(32); aux=rnd.randbytes(32); L=ref.L
keys=[rnd.randrange(1,L).to_bytes(56,'little') for _ in range(n)]; keys.append(keys[0])
XL=[];KP=[]
fa=sym['schnorr448_sign'][0]; tot=[]; per=collections.defaultdict(list); ok=0; blk=[]; nm=[]
print('%s model=%s seed=%d multiply sites %d'%(elf.split('/')[-2],model,seed,len(sites)),flush=True)
for i,k in enumerate(keys):
    acc.clear(); cnt.clear(); st[0]=0; ph.update({'in':False,'enc':0,'marks':[]})
    u.mem_write(DAT,b'\0'*0x2000); u.mem_write(DAT+0x400,k); u.mem_write(DAT+0x800,dg); u.mem_write(DAT+0xc00,aux)
    A=[DAT,DAT+0x400,DAT+0x800,DAT+0xc00]
    if rv:
        for j,v in enumerate(A): u.reg_write(UC_RISCV_REG_X10+j,v)
        u.reg_write(UC_RISCV_REG_X2,STK+0xf0000); u.reg_write(UC_RISCV_REG_X1,RET)
    else:
        for j,v in enumerate(A): u.reg_write(UC_ARM_REG_R0+j,v)
        u.reg_write(UC_ARM_REG_SP,STK+0xf0000); u.reg_write(UC_ARM_REG_LR,RET)
    u.emu_start(fa,RET)
    sig=bytes(u.mem_read(DAT,112)); r=ref.signature(int.from_bytes(k,'little'),dg,aux); r=r if isinstance(r,bytes) else r[-1]
    ok+=sig==r; tot.append(sum(acc.values())); blk.append(st[0]); nm.append(sum(cnt.values()))
    for f in acc: per[f].append((cnt[f],acc[f]))
    assert len(ph['marks'])==2 and not ph['in']; xl=ph['marks'][0][0]; kp=ph['marks'][1][0]-ph['marks'][1][1]-xl; XL.append(xl); KP.append(kp)
    print('  key %2d%s: signature %s, code bytes executed %d, multiplies %d, modelled multiplier cycles %d = x ladder %d + k phase %d + encode %d + rest %d'%(i,' (key 0 again)' if i==n else '','correct' if sig==r else 'WRONG',st[0],nm[-1],tot[-1],xl,kp,ph['enc'],tot[-1]-xl-kp-ph['enc']),flush=True)
t=tot[:n]
print(' signatures correct %d/%d; executed code identical for all keys: %s; multiply count identical: %s'%(ok,n+1,len(set(blk))==1,len(set(nm))==1))
print(' modelled multiplier cycles %d..%d spread %d distinct %d/%d; same key again identical: %s'%(min(t),max(t),max(t)-min(t),len(set(t)),n,tot[n]==tot[0]))
print(' x ladder (secret key only, before any output exists): cycles %d..%d spread %d distinct %d/%d'%(min(XL[:n]),max(XL[:n]),max(XL[:n])-min(XL[:n]),len(set(XL[:n])),n))
print(' k phase (nonce ladder): cycles %d..%d spread %d distinct %d/%d'%(min(KP[:n]),max(KP[:n]),max(KP[:n])-min(KP[:n]),len(set(KP[:n])),n))
for f in sorted(per):
    c=[x[1] for x in per[f][:n]]; print('   %-34s muls %8d cycles %d..%d spread %d distinct %d'%(f[:34],per[f][0][0],min(c),max(c),max(c)-min(c),len(set(c))))
