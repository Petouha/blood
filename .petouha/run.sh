set -u
echo 'deb [signed-by=/etc/apt/keyrings/llvm.asc] https://apt.llvm.org/noble/ llvm-toolchain-noble-21 main' | sudo tee /etc/apt/sources.list.d/llvm21.list >/dev/null; sudo apt-get update -qq; sudo apt-get install -y -qq clang-21 lld-21 >/dev/null 2>&1
ls /usr/lib/llvm-*/bin/wasm-ld; node --version
echo "##### BEFORE"; git apply --include='*_tests.blood' .petouha/fix.patch; blood test compiler/llvm/llvm_simd_tests.blood -k "f16 results are rounded" 2>&1 | tail -12; echo "before exit ${PIPESTATUS[0]}"
git checkout -q -- .
echo "##### AFTER"; git apply .petouha/fix.patch; blood test compiler/llvm/llvm_simd_tests.blood -k "f16 results are rounded" 2>&1 | tail -12; echo "after exit ${PIPESTATUS[0]}"
echo "##### build"; mkdir -p out; blood build --dev blood.drive.main -o out/blood-dev 2>&1 | tail -15; ls -la out
echo "##### AFTER all of compiler/llvm"; timeout 2700 blood test compiler/llvm/ --all-reaching 2>&1 | tail -40; echo "all exit ${PIPESTATUS[0]}"
blood check compiler/llvm/ 2>&1 | tail -3
