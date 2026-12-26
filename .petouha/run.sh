set -u
sed -i -e "s/\"compiler\", //" -e "s/, \"bench\/wasm\/resolver-probe\"//" workspace.blood; blood --version
echo "##### $PHASE"
case $PHASE in before) git apply --include='*_tests.blood' .petouha/fix.patch;; *after) git apply .petouha/fix.patch;; esac
case $PHASE in compare-*)
 blood build bbat.main -o $RUNNER_TEMP/bbat 2>&1 | tail -2; cd $RUNNER_TEMP
 curl -fsSL https://github.com/sharkdp/bat/releases/download/v0.27.0/bat-v0.27.0-x86_64-unknown-linux-musl.tar.gz | tar xz; BAT=$(find . -name bat -type f | head -1); $BAT --version
 python3 $GITHUB_WORKSPACE/.petouha/cmp.py $BAT ./bbat; r=$?
 python3 -c "open('late','wb').write(b'a line of text\\n'*100+b'x\\0y\\n')"; echo "RESULT late: bat $($BAT -n late 2>/dev/null | wc -l) lines, bbat $(./bbat -n late 2>/dev/null | wc -l) lines"; echo "$PHASE exit $r"; exit $r;;
esac
blood test apps/bbat/ --all-reaching 2>&1 | grep -v "pass cases" | tail -30; r=${PIPESTATUS[0]}
blood check apps/bbat/ 2>&1 | tail -2; echo "$PHASE exit $r"; [ $PHASE = before ] || exit $r
