set -e
export DOCKER_HOST=unix:///Users/jakubszwedo/.colima/default/docker.sock
N=lib1c30
docker rm -f $N >/dev/null 2>&1 || true
docker create --name $N --network none --cpus 2 --memory 4g --pids-limit 512 gcc:latest sleep 600 >/dev/null
docker cp ../src/src $N:/s_src; docker cp ../src/include $N:/s_inc; docker cp v.c $N:/v.c; docker cp t.py $N:/t.py
docker start $N >/dev/null
docker exec $N sh -c 'cd / && for O in "-O0 -fsanitize=address,undefined -fno-sanitize-recover=all" "-O2" "-O3"; do gcc -std=c99 $O -I/s_inc -I/s_src v.c /s_src/wots.c /s_src/thash.c /s_src/sha256.c /s_src/util.c -o v && echo "== $O" && timeout 300 python3 t.py; done'
docker rm -f $N >/dev/null
