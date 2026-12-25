set -u; mkdir -p out
git apply .petouha/fix.patch
echo "##### build"; timeout 900 blood build --dev blood.drive.main -o out/blood-dev 2>&1 | tail -15; ls -la out
echo "##### AFTER"; timeout 600 blood test compiler/llvm/crash_trace_tests.blood 2>&1 | tail -14
echo "##### all of compiler/llvm"; timeout 1200 blood test compiler/llvm/ --all-reaching 2>&1 | tail -25; echo "exit ${PIPESTATUS[0]}"
blood check compiler/llvm/ 2>&1 | tail -3
