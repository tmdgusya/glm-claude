#!/bin/bash
# claude-to-glm.sh - Configure Claude Code to use Z.ai GLM models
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
}

# Signal handlers to ensure cleanup
trap cleanup EXIT INT TERM

echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}   Claude Code: Configuring Z.ai GLM Models${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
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
    echo -e "${YELLOW}Please ensure Claude Code is installed and initialized.${NC}"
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
if grep -q "z.ai" "$SETTINGS_FILE" 2>/dev/null; then
    echo -e "${YELLOW}⚠️  Already in GLM mode (Z.ai configuration detected)${NC}"
    echo -e "${GREEN}✅ No changes needed.${NC}"
    exit 0
fi

echo -e "${BLUE}📋 Current configuration:${NC} Claude mode detected"
echo ""

# Create backup if it doesn't exist (never overwrite existing backup)
if [ ! -f "$BACKUP_FILE" ]; then
    echo -e "${BLUE}📦 Creating backup of original Claude settings...${NC}"
    cp "$SETTINGS_FILE" "$BACKUP_FILE"
    chmod 600 "$BACKUP_FILE"
    echo -e "${GREEN}✅ Backup created: $BACKUP_FILE${NC}"
    echo ""
else
    echo -e "${YELLOW}ℹ️  Backup already exists: $BACKUP_FILE${NC}"
    echo -e "${YELLOW}   (Original backup preserved - not overwritten)${NC}"
    echo ""
fi

# Get Z.ai API key (check multiple sources)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZAI_API_KEY=""

# 1. Check environment variable
if [ -n "$ZAI_API_KEY" ]; then
    echo -e "${GREEN}✅ Using API key from ZAI_API_KEY environment variable${NC}"
elif [ -n "$ZHIPU_API_KEY" ]; then
    ZAI_API_KEY="$ZHIPU_API_KEY"
    echo -e "${GREEN}✅ Using API key from ZHIPU_API_KEY environment variable${NC}"
# 2. Check .env file in script directory (safe parsing - no source)
elif [ -f "$SCRIPT_DIR/.env" ]; then
    # Safely extract API key from .env without sourcing
    ZAI_API_KEY=$(grep '^ZAI_API_KEY=' "$SCRIPT_DIR/.env" 2>/dev/null | cut -d'=' -f2-)
    if [ -z "$ZAI_API_KEY" ]; then
        ZAI_API_KEY=$(grep '^ZHIPU_API_KEY=' "$SCRIPT_DIR/.env" 2>/dev/null | cut -d'=' -f2-)
    fi
    if [ -n "$ZAI_API_KEY" ]; then
        echo -e "${GREEN}✅ Using API key from .env file${NC}"
    fi
# 3. Check ~/.zai_api_key file
elif [ -f "$HOME/.zai_api_key" ]; then
    ZAI_API_KEY=$(cat "$HOME/.zai_api_key" | tr -d '[:space:]')
    echo -e "${GREEN}✅ Using API key from ~/.zai_api_key file${NC}"
# 4. Interactive prompt
else
    echo -e "${YELLOW}🔑 Z.ai API Key Required${NC}"
    echo -e "${BLUE}You can get your API key from:${NC} https://z.ai/manage-apikey/apikey-list"
    echo ""
    echo -e "${BLUE}💡 Tip:${NC} Create a .env file with ZAI_API_KEY to skip this prompt"
    echo -e "   ${BLUE}Example:${NC} cp .env.example .env && edit .env"
    echo ""
    read -sp "Enter your Z.ai API key: " ZAI_API_KEY
    echo ""
fi

echo ""

# Validate API key (basic check - not empty)
if [ -z "$ZAI_API_KEY" ]; then
    echo -e "${RED}❌ Error: API key cannot be empty${NC}"
    echo -e "${YELLOW}💡 Set it via one of these methods:${NC}"
    echo -e "   ${BLUE}1. .env file (recommended):${NC}"
    echo -e "      cp .env.example .env"
    echo -e "      # Edit .env and add your key"
    echo -e "   ${BLUE}2. Environment variable:${NC}"
    echo -e "      export ZAI_API_KEY='your-key-here'"
    echo -e "   ${BLUE}3. User config file:${NC}"
    echo -e "      echo 'your-key-here' > ~/.zai_api_key"
    exit 1
fi

# Confirm before proceeding
echo -e "${YELLOW}⚠️  This will modify your Claude Code configuration to use GLM models.${NC}"
echo -e "${BLUE}Press Enter to continue, or Ctrl+C to cancel...${NC}"
read

echo ""
echo -e "${BLUE}🔧 Configuring GLM models...${NC}"

# Create temporary file with secure permissions
TMP_FILE=$(mktemp)
chmod 600 "$TMP_FILE"

# Add GLM configuration using jq - properly nested in env section
jq --arg api_key "$ZAI_API_KEY" \
   --arg base_url "https://api.z.ai/api/anthropic" \
   --arg timeout "3000000" \
   --arg opus_model "glm-4.7" \
   --arg sonnet_model "glm-4.7" \
   --arg haiku_model "glm-4.7-flashx" \
   '. + {
       "env": ((.env // {}) + {
           "ANTHROPIC_AUTH_TOKEN": $api_key,
           "ANTHROPIC_BASE_URL": $base_url,
           "API_TIMEOUT_MS": $timeout,
           "ANTHROPIC_DEFAULT_OPUS_MODEL": $opus_model,
           "ANTHROPIC_DEFAULT_SONNET_MODEL": $sonnet_model,
           "ANTHROPIC_DEFAULT_HAIKU_MODEL": $haiku_model
       })
   }' "$SETTINGS_FILE" > "$TMP_FILE"

# Validate JSON
if jq empty "$TMP_FILE" 2>/dev/null; then
    # Atomic write: use mv instead of cp
    # Create a temp file in same directory first for atomicity
    FINAL_TMP="$SETTINGS_FILE.tmp.$(date +%s%N)"
    cp "$TMP_FILE" "$FINAL_TMP"
    mv "$FINAL_TMP" "$SETTINGS_FILE"
    rm -f "$TMP_FILE"
    echo -e "${GREEN}✅ Configuration updated successfully${NC}"
else
    echo -e "${RED}❌ Error: Failed to update configuration (invalid JSON)${NC}"
    rm -f "$TMP_FILE"
    exit 1
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}   ✅ Successfully switched to GLM mode${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${BLUE}📍 Configuration:${NC}"
echo -e "   Provider: ${BLUE}Z.ai (GLM Models)${NC}"
echo -e "   API Endpoint: https://api.z.ai/api/anthropic"
echo -e "   Model Mapping (via env section):"
echo -e "     • Claude Opus   → ${BLUE}glm-4.7${NC}"
echo -e "     • Claude Sonnet → ${BLUE}glm-4.7${NC}"
echo -e "     • Claude Haiku  → ${BLUE}glm-4.7-flash${NC}"
echo -e "   Settings: $SETTINGS_FILE"
echo ""
echo -e "${GREEN}💡 All your plugins and hooks are preserved!${NC}"
echo -e "${YELLOW}💡 You can switch back to Claude anytime with:${NC} ${GREEN}./toggle-model.sh claude${NC}"
echo ""
