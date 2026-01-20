#!/bin/bash
# toggle-model.sh - Unified interface for switching between Claude and GLM models
# Part of Claude ⟷ GLM Model Switcher System

set -e

# Color codes for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m' # No Color

SETTINGS_FILE="$HOME/.claude/settings.json"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Function to detect current mode
detect_mode() {
    if [ ! -f "$SETTINGS_FILE" ]; then
        echo "unknown"
        return
    fi

    if grep -q "z.ai" "$SETTINGS_FILE" 2>/dev/null; then
        echo "glm"
    else
        echo "claude"
    fi
}

# Function to display current status
show_status() {
    local mode=$(detect_mode)

    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}   Claude Code - Model Configuration Status${NC}"
    echo -e "${BOLD}═══════════════════════════════════════════════════════${NC}"
    echo ""

    case $mode in
        claude)
            echo -e "${GREEN}✅ Current Mode: Anthropic Claude${NC}"
            echo -e "   ${GREEN}●${NC} Provider: Anthropic"
            echo -e "   ${GREEN}●${NC} Models: Claude Opus 4.5, Sonnet 4.5, Haiku"
            ;;
        glm)
            echo -e "${BLUE}✅ Current Mode: Z.ai GLM${NC}"
            echo -e "   ${BLUE}●${NC} Provider: Z.ai"
            echo -e "   ${BLUE}●${NC} Models: glm-4.7 (Opus/Sonnet), glm-4.7-flashx (Haiku)"
            echo -e "   ${BLUE}●${NC} Endpoint: https://api.z.ai/api/anthropic"
            ;;
        unknown)
            echo -e "${RED}❌ Unknown: Settings file not found${NC}"
            ;;
    esac

    echo ""
    echo -e "${BOLD}Available Actions:${NC}"
    if [ "$mode" = "claude" ]; then
        echo -e "   ${BLUE}./toggle-model.sh glm${NC}     - Switch to GLM models"
    elif [ "$mode" = "glm" ]; then
        echo -e "   ${GREEN}./toggle-model.sh claude${NC}  - Switch to Claude models"
    fi
    echo -e "   ${YELLOW}./toggle-model.sh${NC}         - Auto-toggle to opposite mode"
    echo ""
}

# Function to perform the switch
switch_to_mode() {
    local target_mode=$1
    local current_mode=$(detect_mode)

    if [ "$current_mode" = "$target_mode" ]; then
        echo -e "${YELLOW}Already in $target_mode mode. No changes needed.${NC}"
        return 0
    fi

    case $target_mode in
        claude)
            if ! bash "$SCRIPT_DIR/glm-to-claude.sh"; then
                echo -e "${RED}❌ Failed to switch to Claude mode${NC}"
                return 1
            fi
            ;;
        glm)
            if ! bash "$SCRIPT_DIR/claude-to-glm.sh"; then
                echo -e "${RED}❌ Failed to switch to GLM mode${NC}"
                return 1
            fi
            ;;
        *)
            echo -e "${RED}❌ Error: Invalid mode '$target_mode'${NC}"
            return 1
            ;;
    esac
}

# Main logic
case ${1:-""} in
    status|--status|-s)
        show_status
        ;;
    claude)
        switch_to_mode "claude"
        ;;
    glm)
        switch_to_mode "glm"
        ;;
    help|--help|-h)
        echo -e "${BOLD}Claude ⟷ GLM Model Switcher${NC}"
        echo ""
        echo "Usage: ./toggle-model.sh [command]"
        echo ""
        echo "Commands:"
        echo "  claude      Switch to Anthropic Claude models"
        echo "  glm         Switch to Z.ai GLM models"
        echo "  status      Show current configuration"
        echo "  (no args)   Auto-toggle to opposite mode"
        echo "  help        Show this help message"
        echo ""
        echo "Examples:"
        echo "  ./toggle-model.sh           # Quick toggle"
        echo "  ./toggle-model.sh glm       # Switch to GLM"
        echo "  ./toggle-model.sh claude    # Switch to Claude"
        echo "  ./toggle-model.sh status    # Check current mode"
        echo ""
        ;;
    "")
        # Auto-toggle: switch to opposite mode
        current_mode=$(detect_mode)
        case $current_mode in
            claude)
                echo -e "${BLUE}🔄 Auto-toggling: Claude → GLM${NC}"
                echo ""
                switch_to_mode "glm"
                ;;
            glm)
                echo -e "${GREEN}🔄 Auto-toggling: GLM → Claude${NC}"
                echo ""
                switch_to_mode "claude"
                ;;
            unknown)
                echo -e "${RED}❌ Error: Cannot detect current mode${NC}"
                exit 1
                ;;
        esac
        ;;
    *)
        echo -e "${RED}❌ Error: Unknown command '$1'${NC}"
        echo "Run './toggle-model.sh help' for usage information"
        exit 1
        ;;
esac
