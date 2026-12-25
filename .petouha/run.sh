set -u
echo 'deb [signed-by=/etc/apt/keyrings/llvm.asc] https://apt.llvm.org/noble/ llvm-toolchain-noble-21 main' | sudo tee /etc/apt/sources.list.d/llvm21.list >/dev/null; sudo apt-get update -qq; sudo apt-get install -y -qq clang-21 lld-21 >/dev/null 2>&1
ls /usr/lib/llvm-*/bin/wasm-ld; node --version
echo "##### AFTER"; git apply .petouha/fix.patch; blood test compiler/llvm/llvm_simd_tests.blood -k "f16 results are rounded" 2>&1 | tail -25; echo "after exit ${PIPESTATUS[0]}"
git checkout -q -- .
echo "##### BEFORE"; git apply --include='*_tests.blood' .petouha/fix.patch; blood test compiler/llvm/llvm_simd_tests.blood -k "f16 results are rounded" 2>&1 | tail -12; echo "before exit ${PIPESTATUS[0]}"
git checkout -q -- .
echo "##### BEFORE pair loop"; blood test compiler/llvm/llvm_metadata_tests.blood -k "pair loop over" 2>&1 | tail -12
git apply .petouha/fix.patch
echo "##### AFTER all of compiler/llvm"; timeout 2700 blood test compiler/llvm/ --all-reaching 2>&1 | tail -25; echo "all exit ${PIPESTATUS[0]}"
blood check compiler/llvm/ 2>&1 | tail -3
