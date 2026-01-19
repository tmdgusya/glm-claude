# Shell Aliases Guide for Claude/GLM Model Switcher

## Table of Contents
1. [Introduction](#introduction)
2. [Prerequisites Check](#prerequisites-check)
3. [Bash Shell Alias Setup](#bash-shell-alias-setup)
4. [Zsh Shell Alias Setup](#zsh-shell-alias-setup)
5. [Fish Shell Alias Setup](#fish-shell-alias-setup)
6. [Alternative: Adding Scripts to PATH](#alternative-adding-scripts-to-path)
7. [Testing the Aliases](#testing-the-aliases)
8. [Troubleshooting Common Issues](#troubleshooting-common-issues)

---

## Introduction

This guide shows you how to set up shell aliases to access the Claude/GLM model switcher scripts from any directory, making your workflow more efficient and convenient.

### Why Use Aliases?

- **Convenience**: No need to navigate to the script directory
- **Faster Access**: Run commands with shorter, memorable names
- **Productivity**: Switch models without typing full paths
- **Consistency**: Same commands work across different projects

### Available Scripts

| Script Name | Function |
|-------------|----------|
| `claude-to-glm.sh` | Switch Claude Code to use Z.ai GLM models |
| `glm-to-claude.sh` | Switch back to original Anthropic Claude models |
| `toggle-model.sh` | Unified toggle interface between Claude and GLM |
| `test-scripts.sh` | Test the scripts without modifying your settings |

> **Note**: Replace `SCRIPT_DIR` in the examples below with your actual script directory (e.g., `$HOME/projects/glm-claude` or `$HOME/glm-claude`).

---

## Prerequisites Check

Before setting up aliases, ensure the following:

### 1. Find Your Script Directory

```bash
# Navigate to where you cloned or extracted the scripts
cd /path/to/your/glm-claude

# Set a variable for convenience (add this to your shell config)
export GLM_SWITCHER_DIR="$PWD"
```

### 2. Scripts are Executable

```bash
# Make all scripts executable
chmod +x "$GLM_SWITCHER_DIR"/*.sh

# Or navigate to the directory and run:
cd "$GLM_SWITCHER_DIR" && chmod +x *.sh
```

### 3. Scripts are in Correct Location

```bash
# Verify scripts exist
ls -la "$GLM_SWITCHER_DIR"/*.sh
```

### 4. Required Dependencies

```bash
# Check if jq is installed
if ! command -v jq &> /dev/null; then
    echo "jq is required but not installed."
    echo "Install with: sudo apt install jq  # Ubuntu/Debian"
    echo "            or: brew install jq     # macOS"
fi
```

### 5. Check Current Shell

```bash
# Determine your shell
echo $SHELL
# Common outputs: /bin/bash, /bin/zsh, /usr/bin/fish
```

---

## Bash Shell Alias Setup

For Bash users, add aliases to `~/.bashrc`, `~/.bash_aliases`, or `~/.profile`.

### Quick Setup (One-Liner)

Replace `/path/to/glm-claude` with your actual script directory:

```bash
# Add all aliases to ~/.bashrc and reload
echo -e "\n# Claude/GLM Model Switcher Aliases\nexport GLM_SWITCHER_DIR=\"/path/to/glm-claude\"\nalias to-glm='\$GLM_SWITCHER_DIR/claude-to-glm.sh'\nalias to-claude='\$GLM_SWITCHER_DIR/glm-to-claude.sh'\nalias toggle='\$GLM_SWITCHER_DIR/toggle-model.sh'\nalias test-switch='\$GLM_SWITCHER_DIR/test-scripts.sh'\nalias glm='to-glm'\nalias claude='to-claude'\nalias model='toggle'" >> ~/.bashrc && source ~/.bashrc
```

### Manual Setup

```bash
# Open ~/.bashrc in your preferred editor
nano ~/.bashrc
```

Add the following at the end of the file (replace `/path/to/glm-claude` with your actual path):

```bash
# Claude/GLM Model Switcher Aliases
# Set your script directory here
export GLM_SWITCHER_DIR="/path/to/glm-claude"

# Using environment variable for portability
alias to-glm='$GLM_SWITCHER_DIR/claude-to-glm.sh'
alias to-claude='$GLM_SWITCHER_DIR/glm-to-claude.sh'
alias toggle='$GLM_SWITCHER_DIR/toggle-model.sh'
alias test-switch='$GLM_SWITCHER_DIR/test-scripts.sh'

# Useful shorthand aliases
alias glm='to-glm'
alias claude='to-claude'
alias model='toggle'
alias test-model='test-switch'
```

### Apply the Changes

```bash
# Reload your bash configuration
source ~/.bashrc

# Or start a new terminal session
```

---

## Zsh Shell Alias Setup

For Zsh users, add aliases to `~/.zshrc`.

### Quick Setup (One-Liner)

Replace `/path/to/glm-claude` with your actual script directory:

```bash
# Add all aliases to ~/.zshrc and reload
echo -e "\n# Claude/GLM Model Switcher Aliases\nexport GLM_SWITCHER_DIR=\"/path/to/glm-claude\"\nalias to-glm='\$GLM_SWITCHER_DIR/claude-to-glm.sh'\nalias to-claude='\$GLM_SWITCHER_DIR/glm-to-claude.sh'\nalias toggle='\$GLM_SWITCHER_DIR/toggle-model.sh'\nalias test-switch='\$GLM_SWITCHER_DIR/test-scripts.sh'\nalias glm='to-glm'\nalias claude='to-claude'\nalias model='toggle'" >> ~/.zshrc && source ~/.zshrc
```

### Manual Setup

```bash
# Open ~/.zshrc
nano ~/.zshrc
```

Add these aliases (replace `/path/to/glm-claude` with your actual path):

```bash
# Claude/GLM Model Switcher Aliases
# Set your script directory here
export GLM_SWITCHER_DIR="/path/to/glm-claude"

# Aliases
alias to-glm='$GLM_SWITCHER_DIR/claude-to-glm.sh'
alias to-claude='$GLM_SWITCHER_DIR/glm-to-claude.sh'
alias toggle='$GLM_SWITCHER_DIR/toggle-model.sh'
alias test-switch='$GLM_SWITCHER_DIR/test-scripts.sh'

# Shorter aliases
alias glm='to-glm'
alias claude='to-claude'
alias model='toggle'
alias test-model='test-switch'
```

### Apply the Changes

```bash
# Reload your zsh configuration
source ~/.zshrc
```

---

## Fish Shell Alias Setup

For Fish users, add aliases to `~/.config/fish/config.fish`.

### Quick Setup (One-Liner)

Replace `/path/to/glm-claude` with your actual script directory:

```bash
# Add all aliases to fish config and reload
echo -e "\n# Claude/GLM Model Switcher Aliases\nset -gx GLM_SWITCHER_DIR /path/to/glm-claude\nalias to-glm '\$GLM_SWITCHER_DIR/claude-to-glm.sh'\nalias to-claude '\$GLM_SWITCHER_DIR/glm-to-claude.sh'\nalias toggle '\$GLM_SWITCHER_DIR/toggle-model.sh'\nalias test-switch '\$GLM_SWITCHER_DIR/test-scripts.sh'\nalias glm to-glm\nalias claude to-claude\nalias model toggle" >> ~/.config/fish/config.fish && source ~/.config/fish/config.fish
```

### Manual Setup

```bash
# Open the fish config
nano ~/.config/fish/config.fish
```

Add these aliases (replace `/path/to/glm-claude` with your actual path):

```fish
# Claude/GLM Model Switcher Aliases
# Set your script directory here
set -gx GLM_SWITCHER_DIR /path/to/glm-claude

# Aliases
alias to-glm '$GLM_SWITCHER_DIR/claude-to-glm.sh'
alias to-claude '$GLM_SWITCHER_DIR/glm-to-claude.sh'
alias toggle '$GLM_SWITCHER_DIR/toggle-model.sh'
alias test-switch '$GLM_SWITCHER_DIR/test-scripts.sh'

# Shorter aliases
alias glm to-glm
alias claude to-claude
alias model toggle
alias test-model test-switch
```

### Apply the Changes

```fish
# Restart fish or source the config
source ~/.config/fish/config.fish
```

---

## Alternative: Adding Scripts to PATH

If you prefer not to use aliases, you can add the script directory to your PATH.

### Method 1: Permanent PATH Addition

Replace `/path/to/glm-claude` with your actual script directory:

```bash
# For Bash (~/.bashrc or ~/.bash_aliases)
export PATH="/path/to/glm-claude:$PATH"

# For Zsh (~/.zshrc)
export PATH="/path/to/glm-claude:$PATH"

# For Fish (~/.config/fish/config.fish)
set -x PATH /path/to/glm-claude $PATH
```

### Method 2: Create Local Bin Directory with Symlinks

```bash
# Create a local bin directory if it doesn't exist
mkdir -p ~/bin

# Create symlinks (replace /path/to/glm-claude with your path)
ln -sf /path/to/glm-claude/claude-to-glm.sh ~/bin/to-glm
ln -sf /path/to/glm-claude/glm-to-claude.sh ~/bin/to-claude
ln -sf /path/to/glm-claude/toggle-model.sh ~/bin/toggle
ln -sf /path/to/glm-claude/test-scripts.sh ~/bin/test-switch

# Add ~/bin to PATH (add to your shell config)
export PATH="$HOME/bin:$PATH"
```

### Verify PATH is Updated

```bash
# Check if PATH contains the directory
echo $PATH | grep -q "glm-claude" && echo "PATH updated" || echo "PATH not updated"
```

---

## Testing the Aliases

After setting up your aliases, test them to ensure they work correctly.

### Basic Test Commands

```bash
# Test if aliases are recognized
alias | grep -E "(to-glm|to-claude|toggle|test-switch)"

# Test showing status (safe, doesn't change settings)
toggle status

# Test the toggle command
toggle

# Test the scripts
test-switch
```

### Test in Different Directories

```bash
# Navigate away from the script directory
cd ~
cd /tmp

# Test that aliases still work
toggle status
```

---

## Troubleshooting Common Issues

### 1. "Command not found" Error

**Problem**: Alias not recognized

```bash
# Solution: Check if aliases were loaded
echo $SHELL  # Verify shell type
alias | grep your-alias  # Check if alias exists

# If missing, source your config file
source ~/.bashrc    # for Bash
source ~/.zshrc     # for Zsh
source ~/.config/fish/config.fish  # for Fish
```

### 2. Permission Denied Error

**Problem**: Scripts not executable

```bash
# Solution: Make scripts executable (replace path with your directory)
chmod +x /path/to/glm-claude/*.sh

# Verify permissions
ls -la /path/to/glm-claude/*.sh
```

### 3. Aliases Not Persisting

**Problem**: Aliases work in current session but not new terminal

**Solution**: Make sure you added aliases to the correct config file and sourced it:

```bash
# Verify aliases are in your config file
cat ~/.bashrc | grep to-glm  # for Bash
cat ~/.zshrc | grep to-glm   # for Zsh
cat ~/.config/fish/config.fish | grep to-glm  # for Fish
```

### 4. Script Directory Not Found

**Problem**: Scripts moved or deleted

**Solution**: Verify scripts exist and update `GLM_SWITCHER_DIR` in your aliases:

```bash
# Check if directory exists (replace with your path)
ls -la /path/to/glm-claude/

# Update the GLM_SWITCHER_DIR variable in your shell config
# Then reload: source ~/.bashrc (or ~/.zshrc)
```

### 5. Wrong Script Directory

**Problem**: `GLM_SWITCHER_DIR` points to wrong location

```bash
# Check current value
echo $GLM_SWITCHER_DIR

# Find where scripts actually are
find ~ -name "toggle-model.sh" 2>/dev/null

# Update in your shell config file and reload
```

### 6. Conflicting Aliases

**Problem**: Existing aliases with same names

```bash
# Solution: Find conflicting aliases
alias | grep -E "(glm|claude|toggle)"

# Use different alias names or remove the conflicting alias
unalias toggle  # Remove conflicting alias
```

---

## Quick Reference

### Common Commands by Shell

| Shell | Config File | Reload Command | Quick Test |
|-------|-------------|----------------|------------|
| Bash | `~/.bashrc` | `source ~/.bashrc` | `alias \| grep toggle` |
| Zsh | `~/.zshrc` | `source ~/.zshrc` | `alias \| grep toggle` |
| Fish | `~/.config/fish/config.fish` | `source ~/.config/fish/config.fish` | `alias \| grep toggle` |

### Environment Variable

```bash
# Set this in your shell config (replace with your path)
export GLM_SWITCHER_DIR="/path/to/glm-claude"
```

### Essential Aliases

```bash
# These aliases use the environment variable
alias to-glm='$GLM_SWITCHER_DIR/claude-to-glm.sh'
alias to-claude='$GLM_SWITCHER_DIR/glm-to-claude.sh'
alias toggle='$GLM_SWITCHER_DIR/toggle-model.sh'
alias test-switch='$GLM_SWITCHER_DIR/test-scripts.sh'
```

### Available Commands

| Alias | Action |
|-------|--------|
| `to-glm` or `glm` | Switch to GLM models |
| `to-claude` or `claude` | Switch back to Claude models |
| `toggle` or `model` | Toggle between models |
| `toggle status` | Show current model configuration |
| `test-switch` | Run all tests |

---

## Best Practices

### 1. Use Environment Variable

```bash
# Good - portable and easy to update
export GLM_SWITCHER_DIR="/path/to/glm-claude"
alias toggle='$GLM_SWITCHER_DIR/toggle-model.sh'

# Avoid - hard to maintain if you move scripts
alias toggle='/some/very/long/path/toggle-model.sh'
```

### 2. Document Your Aliases

```bash
# Add comments explaining what each alias does
# Toggle between Claude and GLM models
alias toggle='$GLM_SWITCHER_DIR/toggle-model.sh'

# Switch to GLM models (Z.ai provider)
alias glm='$GLM_SWITCHER_DIR/claude-to-glm.sh'
```

### 3. Backup Your Configuration

```bash
# Before editing config files
cp ~/.bashrc ~/.bashrc.backup
cp ~/.zshrc ~/.zshrc.backup
cp ~/.config/fish/config.fish ~/.config/fish/config.fish.backup
```

### 4. Test After Setup

```bash
# Always test after setting up aliases
toggle status  # Safe test that shows current state
```

### 5. Use Absolute Paths via Variable

```bash
# Good - works from any directory
export GLM_SWITCHER_DIR="/path/to/glm-claude"
alias toggle='$GLM_SWITCHER_DIR/toggle-model.sh'

# Avoid - only works when in the script directory
alias toggle='./toggle-model.sh'
```

---

## Conclusion

Setting up shell aliases makes your Claude/GLM model switching workflow much more efficient. With the aliases configured, you can:

- Switch models from any directory with short, memorable commands
- Quickly check your current model status
- Test your setup without risk
- Use the same commands consistently across different shells and projects

Choose the method that works best for your shell and workflow preferences. Remember to:

1. Replace `/path/to/glm-claude` with your actual script directory
2. Test your aliases after setup
3. Keep your configuration backed up

For a portable setup, use the `GLM_SWITCHER_DIR` environment variable approach - this makes it easy to update the path in one place if you move the scripts.
