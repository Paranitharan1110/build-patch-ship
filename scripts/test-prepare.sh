#!/bin/bash
# Regression checks with fake CLIs. These do not establish OS compatibility
# or exercise real Docker pulls. Run with Bash 3.2 or newer.
set -eu
script_dir=$(cd "$(dirname "$0")" && pwd)
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
mkdir "$test_dir/bin"
export TEST_LOG="$test_dir/calls"
export TEST_STATE="$test_dir"
cat > "$test_dir/bin/uname" <<'STUB'
#!/bin/bash
if [[ $1 == -s ]]; then
    printf '%s\n' "${TEST_OS:-Darwin}"
else
    printf '%s\n' arm64
fi
STUB
cat > "$test_dir/bin/pack" <<'STUB'
#!/bin/bash
printf '%s\n' "$TEST_PACK"
exit "${TEST_PACK_EXIT:-0}"
STUB
cat > "$test_dir/bin/docker" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >> "$TEST_LOG"
case "$1" in
    --version) echo 'Docker version test';;
    info) exit "${TEST_DOCKER_EXIT:-0}";;
    image)
        key=run
        [[ $* == *builder-jammy* ]] && key=builder
        if [[ ${TEST_IMAGES:-cached} == absent && ! -f "$TEST_STATE/$key" ]]; then
            exit 1
        fi
        if [[ $* == *--format* ]]; then
            [[ ${TEST_INSPECT_FAIL:-0} == 1 ]] && exit 1
            echo sha256:test-image
        fi
        ;;
    pull)
        [[ ${TEST_PULL_FAIL:-0} == 1 ]] && exit 1
        key=run
        [[ $* == *builder-jammy* ]] && key=builder
        : > "$TEST_STATE/$key"
        ;;
    *) exit 2;;
esac
STUB
chmod +x "$test_dir/bin/"*

check() {
    local name=$1 expected=$2 status=0 output
    : > "$TEST_LOG"
    # Only the three stubs are on PATH: no jq, numfmt, sed, grep, cut or sort.
    output=$(PATH="$test_dir/bin" "$BASH" "$script_dir/prepare.sh" 2>&1) || status=$?
    if [[ $status != "$expected" ]]; then
        printf 'FAIL: %s (exit %s)\n%s\n' "$name" "$status" "$output"
        exit 1
    fi
    if [[ $expected != 0 && $output == *"Environment is READY"* ]]; then
        printf 'FAIL: %s reported ready\n' "$name"
        exit 1
    fi
    printf 'PASS: %s\n' "$name"
}

export TEST_PACK
for TEST_PACK in '0.41.0' '0.41.0+git-bc895ba.build-7212' 'v0.41.0' '0.100.0' '1.0.0' $'0.41.0\r'; do
    check "accepted version ${TEST_PACK%$'\r'}" 0
    [[ $(< "$TEST_LOG") != *pull* ]]
done
for TEST_PACK in '0.9.0' '0.40.99' '0.0.0' '' 'unknown' '0.41' '0.41.0-rc.1' '0.41.0 junk'; do
    check "rejected version $TEST_PACK" 1
done
TEST_PACK=0.41.0
export TEST_PACK_EXIT=1
check 'Pack command failure' 1
unset TEST_PACK_EXIT
export TEST_DOCKER_EXIT=1
check 'Docker unavailable' 1
[[ $(< "$TEST_LOG") != *pull* ]]
unset TEST_DOCKER_EXIT
export TEST_IMAGES=absent
check 'pull both missing images' 0
[[ $(< "$TEST_LOG") == *"pull paketobuildpacks/builder-jammy-base"* ]]
[[ $(< "$TEST_LOG") == *"pull paketobuildpacks/run-jammy-base"* ]]
check 'repeat run reuses images' 0
[[ $(< "$TEST_LOG") != *pull* ]]
rm "$test_dir/builder" "$test_dir/run"
export TEST_PULL_FAIL=1
check 'image pull failure' 1
unset TEST_PULL_FAIL TEST_IMAGES
export TEST_INSPECT_FAIL=1
check 'metadata inspection failure' 1
unset TEST_INSPECT_FAIL
for TEST_OS in Linux MINGW64_NT-10.0 MSYS_NT-10.0; do
    export TEST_OS
    check "simulated platform branch $TEST_OS (not an OS test)" 0
done
TEST_OS=unknown
check 'unsupported platform' 1
