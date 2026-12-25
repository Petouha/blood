set -u
sudo apt-get install -y -qq clang-19 lld-19 clang-18 lld-18 >/dev/null 2>&1
echo 'deb [signed-by=/etc/apt/keyrings/llvm.asc] https://apt.llvm.org/noble/ llvm-toolchain-noble-21 main' | sudo tee /etc/apt/sources.list.d/llvm21.list >/dev/null; sudo apt-get update -qq; sudo apt-get install -y -qq clang-21 lld-21 >/dev/null 2>&1
ls /usr/lib/llvm-*/bin/wasm-ld; node --version; mkdir -p out
echo "##### AFTER unit tests"; git apply .petouha/fix.patch
blood test compiler/llvm/llvm_simd_tests.blood -k "f16 results are rounded" 2>&1 | tail -25; echo "unit exit ${PIPESTATUS[0]}"
echo "##### build patched compiler"; blood build --dev blood.drive.main -o out/blood-dev 2>&1 | tail -15; ls -la out; ./out/blood-dev --version
