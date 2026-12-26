set -e
export DOCKER_HOST=unix:///Users/jakubszwedo/.colima/default/docker.sock
N=lib1c30m
docker rm -f $N >/dev/null 2>&1 || true
docker create --name $N --network none --cpus 2 --memory 4g --pids-limit 512 gcc:latest sleep 900 >/dev/null
docker cp ../src $N:/base
docker cp ../c21/run.sh $N:/run.sh
docker start $N >/dev/null
cat > m.py <<'PY'
import subprocess,sys
muts={
 'ctrl_mask9_verify': ('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','(((uint32_t)signature[0] << 8) + (uint32_t)signature[1]) & 0x1ffu;'),
 'ctrl_mask15_verify': ('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','(((uint32_t)signature[0] << 8) + (uint32_t)signature[1]) & 0x7fffu;'),
 'signext_verify': ('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','(uint32_t)((int32_t)(int8_t)signature[0] * 256) + (uint32_t)signature[1];'),
 'hgrind_hi_mask1': ('buf[GRIND_AT_COUNTER] = (uint8_t)(counter >> 8);','buf[GRIND_AT_COUNTER] = (uint8_t)((counter >> 8) & 1u);'),
 'hgrind_hi_mask7': ('buf[GRIND_AT_COUNTER] = (uint8_t)(counter >> 8);','buf[GRIND_AT_COUNTER] = (uint8_t)((counter >> 8) & 0x7fu);'),
 'sign_store_hi_mask1': ('signature[0] = (uint8_t)(counter >> 8);','signature[0] = (uint8_t)((counter >> 8) & 1u);'),
 'sign_store_hi_mask7': ('signature[0] = (uint8_t)(counter >> 8);','signature[0] = (uint8_t)((counter >> 8) & 0x7fu);'),
 'verify_plus_to_or_swap': ('((uint32_t)signature[0] << 8) + (uint32_t)signature[1];','((uint32_t)signature[1] << 8) + (uint32_t)signature[0];'),
}
# the swap mutant is expected killed (control: 280=0x0118 vs 0x1801)
for k,(a,b) in muts.items():
    d='/m_'+k
    subprocess.run(['cp','-r','/base',d],check=True)
    s=open(d+'/src/wots.c').read()
    assert s.count(a)==1,(k,s.count(a))
    open(d+'/src/wots.c','w').write(s.replace(a,b))
    r=subprocess.run(['sh','/run.sh',d],capture_output=True,text=True)
    print(k,'|',r.stdout.strip().replace('\n',' ; ')[-160:],flush=True)
    subprocess.run(['rm','-rf',d])
d='/m_base';subprocess.run(['cp','-r','/base',d]);r=subprocess.run(['sh','/run.sh',d],capture_output=True,text=True);print('baseline |',r.stdout.strip().replace('\n',' ; ')[-160:])
PY
docker cp m.py $N:/m.py
docker exec $N python3 /m.py
docker rm -f $N >/dev/null
