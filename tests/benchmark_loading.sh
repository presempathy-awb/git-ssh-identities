#!/bin/bash
# shellcheck shell=bash
# Benchmark script to compare loading speeds
# Compiled vs Non-compiled (dynamic loader) vs Naive sourcing

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

ITERATIONS=10

echo -e "${BLUE}=== Library Loading Benchmark ===${NC}\n"

# Ensure compiled file exists
if [ ! -f "_compiled.sh" ]; then
	echo "Generating compiled file..."
	. ./_loader.sh
	loader_compile_master "." "master_manifest.txt" "_compiled.sh" "0" >/dev/null 2>&1
fi

# Test 1: Compiled version (single file)
echo -e "${YELLOW}Test 1: Compiled (single file source)${NC}"
compiled_total=0
for i in $(seq 1 $ITERATIONS); do
	start=$(date +%s%N)
	bash -c ". ${SCRIPT_DIR}/_compiled.sh" 2>/dev/null
	end=$(date +%s%N)
	duration=$((end - start))
	compiled_total=$((compiled_total + duration))
done
compiled_avg=$((compiled_total / ITERATIONS / 1000000))
echo "  Average: ${compiled_avg}ms (${ITERATIONS} iterations)"
echo ""

# Test 2: Dynamic loader (load all libraries)
echo -e "${YELLOW}Test 2: Dynamic Loader (selective loading)${NC}"
loader_total=0
for i in $(seq 1 $ITERATIONS); do
	start=$(date +%s%N)
	bash -c "
        . ${SCRIPT_DIR}/_loader.sh >/dev/null 2>&1
        # Load all libraries
        for lib in ui log platform git ssh github install modes wizard; do
            load_\${lib} '*' 2>/dev/null || true
        done
    " 2>/dev/null
	end=$(date +%s%N)
	duration=$((end - start))
	loader_total=$((loader_total + duration))
done
loader_avg=$((loader_total / ITERATIONS / 1000000))
echo "  Average: ${loader_avg}ms (${ITERATIONS} iterations)"
echo ""

# Test 3: Naive sourcing (source every .sh file individually)
echo -e "${YELLOW}Test 3: Naive Sourcing (all individual files)${NC}"
naive_total=0

# Create a temp script that sources all files
temp_script=$(mktemp) || {
	echo "Failed to create temp file"
	exit 1
}
# cspell:ignore EOFSCRIPT
cat >"$temp_script" <<'EOFSCRIPT'
#!/bin/bash
find . -name "*.sh" ! -name "_compiled.sh" ! -path "./_loader/*" ! -name "test_*.sh" ! -name "rebuild.sh" ! -name "benchmark_*.sh" -type f | while read -r file; do
    . "$file" 2>/dev/null || true
done
EOFSCRIPT

for i in $(seq 1 $ITERATIONS); do
	start=$(date +%s%N)
	bash "$temp_script" 2>/dev/null
	end=$(date +%s%N)
	duration=$((end - start))
	naive_total=$((naive_total + duration))
done
naive_avg=$((naive_total / ITERATIONS / 1000000))
[ -n "$temp_script" ] && [ -f "$temp_script" ] && rm "$temp_script"
echo "  Average: ${naive_avg}ms (${ITERATIONS} iterations)"
echo ""

# Calculate improvements
loader_improvement=$(echo "scale=1; ($naive_avg - $loader_avg) / $naive_avg * 100" | bc)
compiled_improvement=$(echo "scale=1; ($naive_avg - $compiled_avg) / $naive_avg * 100" | bc)
compiled_vs_loader=$(echo "scale=1; ($loader_avg - $compiled_avg) / $loader_avg * 100" | bc)

# Results
echo -e "${BLUE}=== Results ===${NC}"
echo ""
printf "%-25s %10s\n" "Method" "Avg Time"
printf "%-25s %10s\n" "-------------------------" "----------"
printf "%-25s %8sms\n" "Naive Sourcing" "$naive_avg"
printf "%-25s %8sms  (${GREEN}${loader_improvement}%% faster${NC})\n" "Dynamic Loader" "$loader_avg"
printf "%-25s %8sms  (${GREEN}${compiled_improvement}%% faster${NC})\n" "Compiled" "$compiled_avg"
echo ""
echo -e "Compiled vs Dynamic Loader: ${GREEN}${compiled_vs_loader}% faster${NC}"
echo ""

# Context
file_count=$(find . -name "*.sh" ! -name "_compiled.sh" ! -path "./_loader/*" ! -name "test_*.sh" ! -name "rebuild.sh" ! -name "benchmark_*.sh" -type f | wc -l)
echo "Context:"
echo "  Individual files: ${file_count}"
echo "  Compiled file size: $(ls -lh _compiled.sh | awk '{print $5}')"
echo "  Test iterations: ${ITERATIONS}"
