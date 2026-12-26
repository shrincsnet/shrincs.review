set -e
export DOCKER_HOST=unix:///Users/jakubszwedo/.colima/default/docker.sock
N=lib1c30b
docker rm -f $N >/dev/null 2>&1 || true
docker create --name $N --network none --cpus 2 --memory 4g --pids-limit 512 gcc:latest sleep 600 >/dev/null
docker cp ../src/src $N:/s_src; docker cp ../src/include $N:/s_inc
for f in v.c s.c vec.py mut2.py; do docker cp $f $N:/$f; done
docker start $N >/dev/null
docker exec $N sh -c 'cd / && python3 vec.py && python3 mut2.py'
docker cp $N:/kill.json kill.json
docker rm -f $N >/dev/null
