cd /w
for i in 1 2 3 4; do gcc -O2 -std=c99 -o mz$i drv.c mut$i.c -I. || exit 1; done
gcc -O2 -std=c99 -o mz0 drv.c sha256.c -I.
for L in 6400 6401 8191 8192 65536 2097151 2097152 536870911 536870912; do
  ref=$(head -c $L /dev/zero | sha256sum | cut -d' ' -f1)
  line="L=$L bits=$((L*8)) orig:"; [ "$(./mz0 zero $L | cut -d' ' -f1)" = "$ref" ] && line="$line ok" || line="$line DIFF"
  for i in 1 2 3 4; do [ "$(./mz$i zero $L | cut -d' ' -f1)" = "$ref" ] && line="$line m$i:ok" || line="$line m$i:DIFF"; done
  echo "$line"
done
diff orig_sha256.c mut3.c; diff orig_sha256.c mut4.c; diff orig_sha256.c mut1.c; diff orig_sha256.c mut2.c
