set -u
mkdir -p out
nproc; free -m
echo "== build the compiler from this checkout"
/usr/bin/time -v blood build --dev blood.drive.main -o out/blood-dev 2> >(tee time.txt >&2)
echo "exit $?"
grep -E 'Maximum resident|Elapsed' time.txt
ls -la out && ./out/blood-dev --version
