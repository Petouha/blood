set -u
run() { blood test pkg/bsqlite/ --all-reaching 2>&1 | grep -v "pass cases" | tail -40; r=${PIPESTATUS[0]}; blood check pkg/bsqlite/ 2>&1 | tail -3; return $r;
}
rc=0
echo "##### BEFORE (tests of the patch, old code)"
git apply --include='*_tests.blood' .petouha/fix.patch; run; echo "before exit $?"
git checkout -q -- . 
echo "##### AFTER"
git apply .petouha/fix.patch; git diff --stat; run; rc=$?; echo "after exit $rc"
exit $rc
