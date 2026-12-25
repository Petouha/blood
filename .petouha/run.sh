set -u; mkdir -p out; cp .petouha/silent.sh out/
blood build apps/repro -o out/dev 2>&1 | tail -1; git apply .petouha/fix.patch; blood build apps/repro -o out/patched 2>&1 | tail -1
cd out; for v in dev patched dev patched; do echo "MEASURE $v: $(bash silent.sh ./$v 3)"; done; for v in dev patched; do echo "MEASURE $v, client leaves 0.2 s after connecting: $(bash silent.sh ./$v 0.2)"; done
