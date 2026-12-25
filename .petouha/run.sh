set -u
sed -i -e "s/\"compiler\", //" -e "s/, \"bench\/wasm\/resolver-probe\"//" workspace.blood; grep members workspace.blood; blood --version
echo "##### $PHASE"
if [ $PHASE = before ]; then git apply --include='*_tests.blood' .petouha/fix.patch; else git apply .petouha/fix.patch; fi
git diff --stat
blood test pkg/http/*_tests.blood --all-reaching 2>&1 | grep -v "pass cases" | tail -40; r=${PIPESTATUS[0]}
blood check pkg/http/ 2>&1 | tail -3
echo "$PHASE exit $r"
[ $PHASE = before ] || exit $r
