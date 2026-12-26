set -u
sed -i -e 's/"compiler", //' -e 's/, "bench\/wasm\/resolver-probe"//' workspace.blood; blood --version
echo "##### $PHASE"; T=pkg/bsqlite/storage/undo_journal_tests.blood
case $PHASE in
 pr-own-tests) git apply .petouha/pr7221.patch;;
 pr-*) git apply --exclude='*_tests.blood' .petouha/pr7221.patch; git apply --include='*_tests.blood' .petouha/3205.patch;;
 ours-*) git apply .petouha/3205.patch;;
esac
case $PHASE in *-counted) sed -i 's/for count in \[2u32, UJ_COUNT_EOF\]/for count in [2u32]/' $T;; *-nocount) sed -i 's/for count in \[2u32, UJ_COUNT_EOF\]/for count in [UJ_COUNT_EOF]/' $T;; esac
grep -n 'for count in' $T; git diff --stat
blood test $T 2>&1 | grep -v "pass cases" | tail -20; r=${PIPESTATUS[0]}; echo "$PHASE exit $r"
