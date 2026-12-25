set -u; git --version; mkdir -p out; R=$PWD
t() { blood test pkg/git/*_tests.blood --all-reaching 2>&1 | tail -30; }
cp workspace.blood /tmp/ws; cp .petouha/workspace.drv workspace.blood; blood build substatus.main -o out/drv-dev 2>&1 | tail -1
git apply .petouha/fix.patch; blood build substatus.main -o out/drv-patched 2>&1 | tail -1
echo "##### linked worktree"; for m in abs rel; do (cd out; bash ../.petouha/rel.sh $m $R/out/drv-dev $R/out/drv-patched); done
cp /tmp/ws workspace.blood; mv apps/drv2 /tmp/drv2
echo "##### AFTER"; t; blood check pkg/git/ 2>&1 | tail -2
git apply -R .petouha/fix.patch; git apply --include='*_tests.blood' .petouha/fix.patch
echo "##### BEFORE (tests of the patch, old code)"; t; true
