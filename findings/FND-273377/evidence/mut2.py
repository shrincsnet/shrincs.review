import subprocess,json,shutil,os
K=json.load(open('kill.json'))
muts={
 'pristine':None,
 'verify_mask9':('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','(((uint32_t)signature[0] << 8) + (uint32_t)signature[1]) & 0x1ffu;'),
 'verify_mask15':('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','(((uint32_t)signature[0] << 8) + (uint32_t)signature[1]) & 0x7fffu;'),
 'verify_signext':('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','(uint32_t)((int32_t)(int8_t)signature[0] * 256) + (uint32_t)signature[1];'),
 'sign_store_hi_mask1':('signature[0] = (uint8_t)(counter >> 8);','signature[0] = (uint8_t)((counter >> 8) & 1u);'),
}
for name,m in muts.items():
    d='/w_'+name; shutil.rmtree(d,ignore_errors=True); shutil.copytree('/s_src',d)
    if m:
        s=open(d+'/wots.c').read(); assert s.count(m[0])==1; open(d+'/wots.c','w').write(s.replace(m[0],m[1]))
    for prog in ('v','s'):
        r=subprocess.run(f'gcc -std=c99 -O2 -I/s_inc -I{d} /{prog}.c {d}/wots.c {d}/thash.c {d}/sha256.c {d}/util.c -o {d}/{prog}',shell=True,capture_output=True,text=True)
        assert r.returncode==0,r.stderr
    vin=''.join(f"{pk} {dg} {h} {i} {sig}\n" for pk,dg,h,i,sig,_ in K['verify'])
    out=subprocess.run([d+'/v'],input=vin,capture_output=True,text=True).stdout.splitlines()
    vres=['ok' if o=='0 '+e else 'DIFF' for o,(_,_,_,_,_,e) in zip(out,K['verify'])]
    sk,pk,dg,h,i,b,dp,esig,c2,n=K['sign']
    o=subprocess.run([d+'/s'],input=f"{sk} {pk} {dg} {h} {i} {b} {dp}\n",capture_output=True,text=True).stdout.strip()
    sres='ok' if o=='0 '+esig else 'DIFF'
    print(f"{name:22s} verify@{[hex(int(v[4][:4],16)) for v in K['verify']]} -> {vres}  sign@{c2} -> {sres}")
