set -u
echo 'deb [signed-by=/etc/apt/keyrings/llvm.asc] https://apt.llvm.org/noble/ llvm-toolchain-noble-21 main' | sudo tee /etc/apt/sources.list.d/llvm21.list >/dev/null; sudo apt-get update -qq; sudo apt-get install -y -qq clang-21 lld-21 >/dev/null 2>&1
mkdir -p out; blood build --dev blood.drive.main -o out/blood-pr 2>&1 | tail -3
git apply .petouha/fix.patch; echo "##### build"; blood build --dev blood.drive.main -o out/blood-dev 2>&1 | tail -15; ls -la out
echo "##### tests"; blood test compiler/llvm/llvm_simd_tests.blood -k "SIMD fma lowers" 2>&1 | tail -12; blood test compiler/llvm/f16_simd_tests.blood 2>&1 | tail -12
