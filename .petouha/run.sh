set -u
run() { blood test std/sys/ --all-reaching 2>&1 | tail -30; r=${PIPESTATUS[0]}; blood check std 2>&1 | tail -3; return $r;
}
rc=0
echo "##### BEFORE (tests of the patch, old code)"
git apply --include='*_tests.blood' .petouha/fix.patch; run; echo "before exit $?"
git checkout -q -- . 
echo "##### AFTER"
git apply .petouha/fix.patch; git diff --stat; run; rc=$?; echo "after exit $rc"
exit $rc
