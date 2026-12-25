set -u; mkdir -p out
echo "##### BEFORE"; git apply --include='*_tests.blood' .petouha/fix.patch; blood test compiler/llvm/crash_trace_tests.blood -k "does not get that number" 2>&1 | tail -12; git checkout -q -- .
git apply .petouha/fix.patch
echo "##### AFTER"; blood test compiler/llvm/crash_trace_tests.blood 2>&1 | tail -14
echo "##### build"; blood build --dev blood.drive.main -o out/blood-dev 2>&1 | tail -15; ls -la out
echo "##### all of compiler/llvm"; timeout 2400 blood test compiler/llvm/ --all-reaching 2>&1 | tail -25
blood check compiler/llvm/ 2>&1 | tail -3
