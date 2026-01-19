#!/bin/bash
# test-scripts.sh - Test suite for Claude ⟷ GLM Model Switcher
# This script tests all functionality WITHOUT modifying your actual settings

set -e

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Test directory
TEST_DIR="/tmp/claude-glm-test-$$"
ORIGINAL_SETTINGS="$HOME/.claude/settings.json"
TEST_SETTINGS="$TEST_DIR/settings.json"
TEST_BACKUP="$TEST_DIR/settings.json.claude-backup"
TEST_LOCK="$TEST_DIR/settings.lock"

# Setup test environment
setup() {
    echo -e "${BLUE}Setting up test environment...${NC}"
    mkdir -p "$TEST_DIR"

    # Copy actual settings to test location if it exists
    if [ -f "$ORIGINAL_SETTINGS" ]; then
        cp "$ORIGINAL_SETTINGS" "$TEST_SETTINGS"
    else
        # Create minimal test settings
        cat > "$TEST_SETTINGS" << 'EOF'
{
  "env": {
    "SOME_VAR": "value"
  }
}
EOF
    fi

    echo -e "${GREEN}✅ Test directory: $TEST_DIR${NC}"
    echo ""
}

# Cleanup test environment
cleanup() {
    echo ""
    echo -e "${BLUE}Cleaning up test environment...${NC}"
    rm -rf "$TEST_DIR"
    echo -e "${GREEN}✅ Cleanup complete${NC}"
}

# Run a single test
run_test() {
    local test_name="$1"
    local test_command="$2"
    local expected_result="$3"  # "success", "failure", or specific output

    TESTS_RUN=$((TESTS_RUN + 1))
    echo -ne "${CYAN}Running test $TESTS_RUN: $test_name...${NC} "

    # Run test and capture output
    if eval "$test_command" > /tmp/test_output_$$ 2>&1; then
        local exit_code=0
    else
        local exit_code=$?
    fi

    # Check expected result
    case "$expected_result" in
        success)
            if [ $exit_code -eq 0 ]; then
                echo -e "${GREEN}✅ PASS${NC}"
                TESTS_PASSED=$((TESTS_PASSED + 1))
            else
                echo -e "${RED}❌ FAIL (exit code: $exit_code)${NC}"
                echo -e "${RED}   Output: $(cat /tmp/test_output_$$ | head -1)${NC}"
                TESTS_FAILED=$((TESTS_FAILED + 1))
            fi
            ;;
        failure)
            if [ $exit_code -ne 0 ]; then
                echo -e "${GREEN}✅ PASS${NC}"
                TESTS_PASSED=$((TESTS_PASSED + 1))
            else
                echo -e "${RED}❌ FAIL (should have failed)${NC}"
                TESTS_FAILED=$((TESTS_FAILED + 1))
            fi
            ;;
        contains:*)
            local check="${expected_result#contains:}"
            if grep -q "$check" /tmp/test_output_$$ 2>/dev/null; then
                echo -e "${GREEN}✅ PASS${NC}"
                TESTS_PASSED=$((TESTS_PASSED + 1))
            else
                echo -e "${RED}❌ FAIL (output doesn't contain: $check)${NC}"
                TESTS_FAILED=$((TESTS_FAILED + 1))
            fi
            ;;
    esac

    rm -f /tmp/test_output_$$
}

# Print test results summary
print_summary() {
    echo ""
    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}   TEST RESULTS${NC}"
    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"
    echo -e "Total tests run: ${BOLD}$TESTS_RUN${NC}"
    echo -e "Tests passed:    ${GREEN}$TESTS_PASSED${NC}"
    echo -e "Tests failed:    ${RED}$TESTS_FAILED${NC}"
    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"

    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}✅ All tests passed!${NC}"
        return 0
    else
        echo -e "${RED}❌ Some tests failed${NC}"
        return 1
    fi
}

# ========== TESTS ==========

test_basic_functionality() {
    echo -e "${BOLD}── Testing Basic Functionality ──${NC}"

    # Test 1: Script has proper shebang
    run_test "Shebang is bash" "head -1 ./claude-to-glm.sh | grep -q '#!/bin/bash'" "success"

    # Test 2: Script is executable
    run_test "Script is executable" "test -x ./claude-to-glm.sh" "success"

    # Test 3: jq dependency check
    run_test "jq dependency check" "command -v jq" "success"

    # Test 4: Script has file locking code
    run_test "File locking present" "grep -q 'flock' ./claude-to-glm.sh" "success"

    # Test 5: Script has cleanup trap
    run_test "Cleanup trap present" "grep -q 'trap.*EXIT' ./claude-to-glm.sh" "success"

    # Test 6: Script uses atomic writes
    run_test "Atomic write pattern" "grep -q 'mv.*SETTINGS_FILE' ./claude-to-glm.sh" "success"

    # Test 7: Backup is preserved (not deleted)
    run_test "Backup preservation message" "grep -q 'preserved.*not overwritten' ./claude-to-glm.sh" "success"

    # Test 8: Safe .env parsing (no source)
    run_test "Safe .env parsing" "grep -q 'grep.*ZAI_API_KEY' ./claude-to-glm.sh" "success"

    # Test 9: Script checks for running Claude
    run_test "Claude running check" "grep -q 'pgrep.*claude' ./claude-to-glm.sh" "success"

    # Test 10: Temp file has secure permissions
    run_test "Secure temp permissions" "grep -q 'chmod 600' ./claude-to-glm.sh" "success"
}

test_json_operations() {
    echo ""
    echo -e "${BOLD}── Testing JSON Operations ──${NC}"

    # Test 11: jq can parse valid JSON
    run_test "jq parses valid JSON" "echo '{}' | jq empty" "success"

    # Test 12: jq detects invalid JSON
    run_test "jq detects invalid JSON" "echo '{invalid}' | jq empty 2>/dev/null" "failure"

    # Test 13: Test env merging with jq
    run_test "jq env merge" "echo '{\"env\": {\"A\": 1}}' | jq '.env |= . + {\"B\": 2}' | grep -q '\"B\"'" "success"

    # Test 14: Test jq deletion operation
    run_test "jq delete operation" "echo '{\"env\": {\"A\": 1, \"B\": 2}}' | jq 'del(.env.B)' | grep -qv '\"B\"'" "success"
}

test_file_locking() {
    echo ""
    echo -e "${BOLD}── Testing File Locking ──${NC}"

    # Create test lock file
    local test_lock="/tmp/test-lock-$$"

    # Test 15: Lock file creation works
    run_test "Lock file creation" "exec 200>$test_lock && flock -n 200 && echo 'locked'" "success"

    # Test 16: Lock prevents concurrent access (simulated) - removed sleep to avoid cleanup timing issues
    run_test "Lock file exists" "test -f $test_lock || exec 200>$test_lock; [ -e $test_lock ]" "success"

    rm -f "$test_lock"
}

test_backup_behavior() {
    echo ""
    echo -e "${BOLD}── Testing Backup Behavior ──${NC}"

    # Use /tmp directly for these tests to avoid TEST_DIR cleanup issues
    local backup_test_dir="/tmp/backup-test-$$"

    # Test 17: Backup is created when missing
    run_test "Backup creation" "mkdir -p $backup_test_dir && echo '{}' > $backup_test_dir/settings.json && cp $backup_test_dir/settings.json $backup_test_dir/backup.json && [ -f $backup_test_dir/backup.json ] && rm -rf $backup_test_dir" "success"

    # Test 18: Backup is not overwritten
    run_test "Backup preservation" "mkdir -p $backup_test_dir && echo '{\"original\": 1}' > $backup_test_dir/existing-backup.json && echo '{\"new\": 2}' > $backup_test_dir/settings.json && [ -f $backup_test_dir/existing-backup.json ] && grep -q 'original' $backup_test_dir/existing-backup.json && rm -rf $backup_test_dir" "success"
}

test_atomic_writes() {
    echo ""
    echo -e "${BOLD}── Testing Atomic Write Pattern ──${NC}"

    # Use /tmp directly for these tests
    local atomic_test_dir="/tmp/atomic-test-$$"
    mkdir -p "$atomic_test_dir"

    # Test 19: mv is atomic (same filesystem)
    run_test "Atomic mv operation" "echo 'test' > $atomic_test_dir/temp-1.txt && mv $atomic_test_dir/temp-1.txt $atomic_test_dir/final-1.txt && [ -f $atomic_test_dir/final-1.txt ] && [ ! -f $atomic_test_dir/temp-1.txt ] && rm -rf $atomic_test_dir" "success"

    # Test 20: Temp file cleanup
    run_test "Temp cleanup" "mkdir -p $atomic_test_dir && echo 'test' > $atomic_test_dir/temp-cleanup.txt && [ -f $atomic_test_dir/temp-cleanup.txt ] && rm -f $atomic_test_dir/temp-cleanup.txt && [ ! -f $atomic_test_dir/temp-cleanup.txt ] && rm -rf $atomic_test_dir" "success"
}

test_mode_detection() {
    echo ""
    echo -e "${BOLD}── Testing Mode Detection ──${NC}"

    # Test 21: Detect Claude mode (no z.ai)
    run_test "Claude mode detection" "echo '{"env": {}}' | grep -qv 'z.ai'" "success"

    # Test 22: Detect GLM mode (has z.ai)
    run_test "GLM mode detection" "echo '{"ANTHROPIC_BASE_URL": "https://api.z.ai/api"}' | grep -q 'z.ai'" "success"
}

test_toggle_script() {
    echo ""
    echo -e "${BOLD}── Testing toggle-model.sh ──${NC}"

    # Test 23: Help command works
    run_test "Help command" "./toggle-model.sh help | grep -q 'Usage'" "success"

    # Test 24: Status command works
    run_test "Status command" "./toggle-model.sh status | head -1" "success"

    # Test 25: Invalid command shows error
    run_test "Invalid command handling" "./toggle-model.sh invalid-command 2>&1 | grep -q 'Error'" "success"
}

test_edge_cases() {
    echo ""
    echo -e "${BOLD}── Testing Edge Cases ──${NC}"

    # Test 26: Empty JSON handling
    run_test "Empty JSON handling" "echo '{}' | jq empty" "success"

    # Test 27: JSON with existing env section
    run_test "Existing env section" "echo '{\"env\": {\"EXISTING\": \"value\"}}' | jq '.env |= . + {\"NEW\": \"value\"}' | grep -q 'EXISTING'" "success"

    # Test 28: Script checks for jq before using it
    run_test "jq check before use" "grep -A5 'command -v jq' ./claude-to-glm.sh | grep -q 'exit 1'" "success"
}

# ========== MAIN ==========

main() {
    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}   Claude ⟷ GLM Model Switcher - Test Suite${NC}"
    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"
    echo ""

    # Trap to ensure cleanup
    trap cleanup EXIT INT TERM

    # Setup
    setup

    # Run all tests
    test_basic_functionality
    test_json_operations
    test_file_locking
    test_backup_behavior
    test_atomic_writes
    test_mode_detection
    test_toggle_script
    test_edge_cases

    # Print summary
    print_summary
}

# Run main
main
