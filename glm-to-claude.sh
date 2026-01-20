#!/bin/bash
# glm-to-claude.sh - Restore Claude Code to original Anthropic Claude configuration
# Part of Claude ⟷ GLM Model Switcher System

set -e

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

SETTINGS_FILE="$HOME/.claude/settings.json"
BACKUP_FILE="$HOME/.claude/settings.json.claude-backup"
LOCK_FILE="$HOME/.claude/settings.lock"

# File locking to prevent concurrent execution
exec 200>"$LOCK_FILE"
if ! flock -n 200; then
    echo -e "${RED}❌ Error: Another instance is already modifying Claude settings${NC}"
    echo -e "${YELLOW}Please wait for it to complete, or if no other instance is running, remove:${NC} $LOCK_FILE"
    exit 1
fi

# Cleanup function for temp files
cleanup() {
    if [ -n "$TMP_FILE" ] && [ -f "$TMP_FILE" ]; then
        rm -f "$TMP_FILE"
    fi
    if [ -n "$RESTORE_TMP" ] && [ -f "$RESTORE_TMP" ]; then
        rm -f "$RESTORE_TMP"
    fi
}

# Signal handlers to ensure cleanup
trap cleanup EXIT INT TERM

echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}   Claude Code: Restoring Anthropic Claude Models${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""

# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo -e "${RED}❌ Error: jq is required but not installed.${NC}"
    echo -e "${YELLOW}Install with: sudo apt install jq  (Ubuntu/Debian)${NC}"
    echo -e "${YELLOW}            or: brew install jq     (macOS)${NC}"
    exit 1
fi

# Check if settings.json exists
if [ ! -f "$SETTINGS_FILE" ]; then
    echo -e "${RED}❌ Error: Claude Code settings not found at $SETTINGS_FILE${NC}"
    exit 1
fi

# Check if Claude Code is running
if pgrep -f "claude" > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠️  Warning: Claude Code appears to be running${NC}"
    echo -e "${YELLOW}   It's recommended to close Claude Code before switching models${NC}"
    echo -e "${BLUE}Press Enter to continue anyway, or Ctrl+C to cancel...${NC}"
    read
    echo ""
fi

# Check current state
if ! grep -q "z.ai" "$SETTINGS_FILE" 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Already in Claude mode (no Z.ai configuration detected)${NC}"
    echo -e "${GREEN}✅ No changes needed.${NC}"
    exit 0
fi

echo -e "${BLUE}📋 Current configuration:${NC} GLM mode detected"
echo ""

# Method 1: Restore from backup (preferred) - backup is NEVER deleted
if [ -f "$BACKUP_FILE" ]; then
    echo -e "${BLUE}📦 Found backup file, restoring original settings...${NC}"

    # Validate backup JSON first
    if ! jq empty "$BACKUP_FILE" 2>/dev/null; then
        echo -e "${RED}❌ Error: Backup file is corrupted (invalid JSON)${NC}"
        echo -e "${YELLOW}Will attempt surgical removal of GLM variables instead...${NC}"
        echo ""
        BACKUP_CORRUPTED=true
    else
        # Atomic restore from backup using temp file
        RESTORE_TMP=$(mktemp)
        chmod 600 "$RESTORE_TMP"
        cp "$BACKUP_FILE" "$RESTORE_TMP"

        # Validate the copy before replacing
        if jq empty "$RESTORE_TMP" 2>/dev/null; then
            # Atomic write
            FINAL_TMP="$SETTINGS_FILE.tmp.$(date +%s%N)"
            cp "$RESTORE_TMP" "$FINAL_TMP"
            mv "$FINAL_TMP" "$SETTINGS_FILE"
            rm -f "$RESTORE_TMP"
            echo -e "${GREEN}✅ Successfully restored from backup${NC}"
            echo -e "${YELLOW}ℹ️  Backup file preserved at: $BACKUP_FILE${NC}"
        else
            echo -e "${RED}❌ Error: Restoration validation failed${NC}"
            rm -f "$RESTORE_TMP"
            exit 1
        fi
    fi
fi

# Method 2: Surgical removal of GLM variables (fallback or if backup corrupted)
if [ ! -f "$BACKUP_FILE" ] || [ "$BACKUP_CORRUPTED" = true ]; then
    echo -e "${BLUE}🔧 Removing GLM configuration variables...${NC}"

    # Create temporary file with secure permissions
    TMP_FILE=$(mktemp)
    chmod 600 "$TMP_FILE"

    # Remove GLM-specific environment variables from env section
    # Only remove if they match GLM values (preserve pre-existing settings)
    jq 'if .env then .env |= del(
        .ANTHROPIC_AUTH_TOKEN | select(. != null),
        .ANTHROPIC_BASE_URL | select(. == "https://api.z.ai/api/anthropic"),
        .API_TIMEOUT_MS | select(. == "3000000"),
        .ANTHROPIC_DEFAULT_OPUS_MODEL | select(. == "glm-4.7"),
        .ANTHROPIC_DEFAULT_SONNET_MODEL | select(. == "glm-4.7"),
        .ANTHROPIC_DEFAULT_HAIKU_MODEL | select(. == "glm-4.7-flash")
    ) else . end' \
        "$SETTINGS_FILE" > "$TMP_FILE"

    # Validate result
    if jq empty "$TMP_FILE" 2>/dev/null; then
        # Atomic write
        FINAL_TMP="$SETTINGS_FILE.tmp.$(date +%s%N)"
        cp "$TMP_FILE" "$FINAL_TMP"
        mv "$FINAL_TMP" "$SETTINGS_FILE"
        rm -f "$TMP_FILE"
        echo -e "${GREEN}✅ Successfully removed GLM configuration${NC}"
    else
        echo -e "${RED}❌ Error: Failed to remove GLM variables (invalid JSON)${NC}"
        rm -f "$TMP_FILE"
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}   ✅ Successfully switched to Claude mode${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${BLUE}📍 Configuration:${NC}"
echo -e "   Provider: ${GREEN}Anthropic Claude${NC}"
echo -e "   Models: Claude Opus 4.5, Sonnet 4.5, Haiku"
echo -e "   Settings: $SETTINGS_FILE"
echo ""
echo -e "${YELLOW}💡 Note:${NC} Backup preserved at: $BACKUP_FILE"
echo -e "   You can switch back to GLM anytime with: ${BLUE}./toggle-model.sh glm${NC}"
echo ""
