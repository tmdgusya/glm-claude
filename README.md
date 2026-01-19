# Claude ⟷ GLM Model Switcher

Seamlessly switch between Anthropic Claude models and Z.ai GLM models in Claude Code without losing your configuration (plugins, hooks, etc.).

## 📑 Table of Contents

- [Features](#-features)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
  - [Shell Alias Setup](#-recommended-add-shell-alias-optional)
- [Usage](#-usage)
- [How It Works](#-how-it-works)
- [Safety Features](#-safety-features)
- [Troubleshooting](#-troubleshooting)
- [Advanced Usage](#-advanced-usage)

## 🎯 Features

- **One-Command Toggle**: Switch between Claude and GLM with a single command
- **Safe Backup System**: Automatic backup before configuration changes
- **Configuration Preservation**: All plugins, hooks, and custom settings remain intact
- **Model Tier Mapping**: Automatic mapping of Claude tiers to GLM equivalents
- **Fault Tolerant**: Dual restoration methods (backup + surgical removal)
- **Clear Status Display**: Color-coded output shows current configuration

## 📋 Prerequisites

- **Claude Code** installed and initialized
- **jq** JSON processor installed
  ```bash
  # Ubuntu/Debian
  sudo apt install jq

  # macOS
  brew install jq
  ```
- **Z.ai API Key** - Get yours from [Z.ai API Key Management](https://z.ai/manage-apikey/apikey-list)

## 🚀 Quick Start

### Installation

The scripts are located in the project root directory and are ready to use:

```bash
./toggle-model.sh status  # Check current configuration
```

### 💡 Recommended: Add Shell Alias (Optional)

For easier usage, add an alias to your shell config:

```bash
# Add to ~/.bashrc or ~/.zshrc
alias toggle='cd /path/to/glm-claude && ./toggle-model.sh'
alias glm='cd /path/to/glm-claude && ./toggle-model.sh glm'
alias claude='cd /path/to/glm-claude && ./toggle-model.sh claude'
```

Then you can use from anywhere:
```bash
toggle          # Check status or auto-toggle
glm             # Switch to GLM
claude          # Switch to Claude
```

**Alternative: Add to PATH** (see [Advanced Usage](#advanced-usage) below)

### First Time Setup: Switch to GLM

```bash
./toggle-model.sh glm
```

You'll be prompted for your Z.ai API key. The script will:
1. Create a backup of your current Claude settings
2. Configure GLM models with tier mapping
3. Preserve all your plugins and hooks

### Switch Back to Claude

```bash
./toggle-model.sh claude
```

This restores your original Claude configuration from the backup.

### Quick Toggle (Auto-Detect)

```bash
./toggle-model.sh
```

Automatically switches to the opposite mode:
- If currently using Claude → switches to GLM
- If currently using GLM → switches to Claude

## 📖 Usage

### Commands

```bash
./toggle-model.sh [command]
```

| Command | Description |
|---------|-------------|
| `glm` | Switch to Z.ai GLM models |
| `claude` | Switch to Anthropic Claude models |
| `status` | Show current configuration |
| *(no args)* | Auto-toggle to opposite mode |
| `help` | Show help message |

### Examples

```bash
# Check what mode you're currently in
./toggle-model.sh status

# Switch to GLM (will prompt for API key on first use)
./toggle-model.sh glm

# Switch back to Claude
./toggle-model.sh claude

# Quick toggle without specifying mode
./toggle-model.sh
```

## 🔧 How It Works

### Model Tier Mapping

When switching to GLM, Claude model tiers are automatically mapped:

| Claude Model | GLM Model |
|--------------|-----------|
| Claude Opus 4.5 | GLM-4.7 |
| Claude Sonnet 4.5 | GLM-4.7 |
| Claude Haiku | GLM-4.5-Air |

### Configuration Changes

The scripts modify **only** these environment variables in `~/.claude/settings.json`:

**GLM Mode Adds:**
- `ANTHROPIC_AUTH_TOKEN`: Your Z.ai API key
- `ANTHROPIC_BASE_URL`: `https://api.z.ai/api/anthropic`
- `API_TIMEOUT_MS`: `3000000`
- `ANTHROPIC_DEFAULT_OPUS_MODEL`: `GLM-4.7`
- `ANTHROPIC_DEFAULT_SONNET_MODEL`: `GLM-4.7`
- `ANTHROPIC_DEFAULT_HAIKU_MODEL`: `GLM-4.5-Air`

**Claude Mode:**
- Removes all GLM variables above
- Restores original settings from backup

**Preserved Always:**
- All enabled plugins
- All configured hooks
- Custom settings and configurations

### Backup System

- **Backup Location**: `~/.claude/settings.json.claude-backup`
- **Created**: Automatically on first GLM switch
- **Persistent**: Backup is never deleted, allowing multiple switches
- **Restoration**: Primary method for returning to Claude mode

### Fault Tolerance

If the backup file is missing or corrupted, the restoration script uses a fallback method that surgically removes only GLM-related variables using `jq`, preserving everything else.

## 🔒 Safety Features

1. **JSON Validation**: All modifications validate JSON integrity before applying
2. **Automatic Backup**: Created before any changes
3. **Rollback Support**: Original settings always preserved
4. **Idempotent**: Safe to run scripts multiple times
5. **Error Handling**: Clear error messages with recovery instructions

## 📁 File Structure

```
~/.claude/
├── settings.json                    # Active configuration
└── settings.json.claude-backup      # Original Claude backup

./
├── claude-to-glm.sh                 # Configure GLM models
├── glm-to-claude.sh                 # Restore Claude models
├── toggle-model.sh                  # Unified toggle interface
├── .env.example                     # API key template (tracked by git)
├── .env                            # Your actual API key (gitignored)
├── .gitignore                      # Git ignore rules
├── README.md                        # This file
└── QUICKSTART.md                    # Quick start guide
```

## 🐛 Troubleshooting

### "jq command not found"

Install jq:
```bash
# Ubuntu/Debian
sudo apt install jq

# macOS
brew install jq
```

### "Settings file not found"

Ensure Claude Code is installed and has been run at least once:
```bash
claude --version
```

### "Already in [mode] mode"

This is not an error - it means you're already using the requested mode. No changes are needed.

### "Backup file is corrupted"

The script will automatically fall back to surgical removal mode. Your settings will still be preserved.

### Reset Everything

To start fresh:
```bash
# 1. Switch back to Claude mode
./toggle-model.sh claude

# 2. Optional: Remove backup
rm ~/.claude/settings.json.claude-backup
```

## 🚦 Status Display

The status display uses color coding:

- 🟢 **Green**: Claude mode (Anthropic)
- 🔵 **Blue**: GLM mode (Z.ai)
- 🟡 **Yellow**: Warnings/Notes
- 🔴 **Red**: Errors

## 💡 Tips

1. **First Time**: Run `./toggle-model.sh status` to see your current configuration
2. **API Key**: Keep your Z.ai API key handy for the first GLM switch
3. **Quick Switch**: Use `./toggle-model.sh` (no args) for fastest toggling
4. **Backup**: The backup is created automatically - no manual intervention needed
5. **Multiple Projects**: Scripts can be copied to any project directory

## 📝 Advanced Usage

### API Key Auto-Detection

The scripts automatically detect your API key from multiple sources:

**Priority Order:**
1. `ZAI_API_KEY` environment variable
2. `ZHIPU_API_KEY` environment variable
3. `.env` file in script directory (recommended for git projects)
4. `~/.zai_api_key` file (user-level config)
5. Interactive prompt (if none of the above exist)

**Recommended Setup (.env file):**

```bash
# Copy the example file
cp .env.example .env

# Edit .env and add your API key
# The .env file is already in .gitignore
echo "ZAI_API_KEY=your-actual-key-here" > .env

# Run the script - no prompt needed!
./toggle-model.sh glm
```

**Alternative Methods:**

```bash
# Temporary (current session only)
export ZAI_API_KEY="your-api-key-here"
./toggle-model.sh glm

# User-level config (all projects)
echo "your-api-key-here" > ~/.zai_api_key
chmod 600 ~/.zai_api_key
./toggle-model.sh glm

# Add to shell profile for persistent env var
echo 'export ZAI_API_KEY="your-api-key-here"' >> ~/.bashrc
```

### Adding to PATH

<a name="advanced-usage"></a>

For system-wide access, add scripts to your PATH:

```bash
# Add to ~/.bashrc or ~/.zshrc (replace with your actual path)
export PATH="$PATH:/path/to/glm-claude"

# Or create symlinks in a directory already in PATH
sudo ln -s /path/to/glm-claude/toggle-model.sh /usr/local/bin/toggle-claude

# Then use from anywhere
toggle-model.sh status
# or
toggle-claude status
```

### Automation

The scripts can be used in automation workflows:

```bash
# Switch to GLM for a specific task
./toggle-model.sh glm
claude "your task here"

# Switch back to Claude
./toggle-model.sh claude
```

## 🔄 Update Process

If Z.ai updates their configuration requirements:

1. Edit the relevant script (`claude-to-glm.sh`)
2. Update the environment variables in the `jq` command
3. Test with `./toggle-model.sh status`

## 📚 Reference

- [Z.ai Documentation](https://docs.z.ai/devpack/tool/claude)
- [Z.ai API Key Management](https://z.ai/manage-apikey/apikey-list)
- [Claude Code Documentation](https://docs.anthropic.com/claude-code)

## 🤝 Contributing

Found a bug or have a suggestion? Feel free to:
- Report issues
- Submit improvements
- Share feedback

## 📄 License

MIT License - Feel free to modify and distribute

---

**Made with ❤️ for Claude Code users who want the best of both worlds: Claude's capabilities and GLM's cost-effectiveness.**
