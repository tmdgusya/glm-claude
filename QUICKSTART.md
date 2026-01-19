# 🚀 Quick Start Guide - Claude ⟷ GLM Switcher

Get up and running in 2 minutes!

## Prerequisites Check

```bash
# 1. Check if jq is installed
jq --version

# If not installed:
sudo apt install jq        # Ubuntu/Debian
# OR
brew install jq            # macOS
```

```bash
# 2. Check if Claude Code is installed
claude --version
```

```bash
# 3. Setup API key (recommended - do this now!)
cp .env.example .env
# Edit .env and add your Z.ai API key
# Get it from: https://z.ai/manage-apikey/apikey-list
```

## 📍 You Are Here

Your scripts are in the current directory:
```
./ (current directory)
├── toggle-model.sh      ← Main script (use this!)
├── claude-to-glm.sh     ← Switch to GLM
├── glm-to-claude.sh     ← Switch to Claude
├── README.md            ← Full documentation
└── QUICKSTART.md        ← This guide
```

**Note:** Place these scripts anywhere you like. They work from any location.

## 🎯 Three Commands You Need

### 1. Check Current Mode
```bash
./toggle-model.sh status
```

**Output Example:**
```
═══════════════════════════════════════════════════════
   Claude Code - Model Configuration Status
═══════════════════════════════════════════════════════

✅ Current Mode: Anthropic Claude
   ● Provider: Anthropic
   ● Models: Claude Opus 4.5, Sonnet 4.5, Haiku
```

### 2. Switch to GLM (First Time)
```bash
./toggle-model.sh glm
```

**What Happens:**
1. 📦 Creates backup of your current settings (**important!**)
2. 🔑 Prompts for Z.ai API key
3. ⚙️  Configures GLM models
4. ✅ Preserves all plugins and hooks

**You'll Need:**
- Your Z.ai API key from: https://z.ai/manage-apikey/apikey-list

### 3. Switch Back to Claude
```bash
./toggle-model.sh claude
```

**What Happens:**
1. 📦 Restores from backup
2. ✅ All plugins and hooks intact
3. 🔄 Ready to use Claude again

## 🔄 Quick Toggle

Once you've switched at least once, use the auto-toggle:

```bash
./toggle-model.sh
```

This automatically detects your current mode and switches to the opposite one!

## 📋 Complete Workflow Example

```bash
# Day 1: Setup and switch to GLM for cost savings
cd /path/to/glm-claude            # Navigate to where you placed the scripts
./toggle-model.sh status          # Check current: Claude
./toggle-model.sh glm             # Switch to GLM (auto-detects API key)

# Use Claude Code with GLM
claude "Write a function to parse JSON"

# Day 2: Need Claude's capabilities
./toggle-model.sh claude          # Back to Claude

# Use Claude Code with Anthropic models
claude "Complex refactoring task"

# Day 3: Quick toggle
./toggle-model.sh                 # Auto-toggle to opposite mode
```

## 🎨 Model Mapping Reference

| Your Command | GLM Uses | Claude Uses |
|--------------|----------|-------------|
| `claude --model opus ...` | GLM-4.7 | Claude Opus 4.5 |
| `claude --model sonnet ...` | GLM-4.7 | Claude Sonnet 4.5 |
| `claude --model haiku ...` | GLM-4.5-Air | Claude Haiku |

**You don't change your workflow!** The scripts handle model mapping automatically.

## 🔒 Safety Features

✅ **Automatic Backup**: Created before first GLM switch
✅ **Preserved Settings**: Plugins, hooks, all custom config stays
✅ **JSON Validation**: Every change validates before applying
✅ **Rollback Ready**: Can always restore original settings
✅ **Idempotent**: Safe to run multiple times

## 💡 Pro Tips

### Make It Global (Optional)

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
# Replace /path/to/scripts with your actual script location
alias toggle-claude='/path/to/scripts/toggle-model.sh'
alias claude-status='/path/to/scripts/toggle-model.sh status'
```

Then use from anywhere:
```bash
toggle-claude glm
claude-status
```

### Store API Key (Recommended)

The scripts automatically check for your API key in multiple locations:

**Option 1: Environment Variable (Temporary)**
```bash
export ZAI_API_KEY='your-api-key-here'
# OR
export ZHIPU_API_KEY='your-api-key-here'
```

**Option 2: File (Permanent - Recommended)**
```bash
echo 'your-api-key-here' > ~/.zai_api_key
chmod 600 ~/.zai_api_key  # Secure the file
```

**Option 3: Interactive Prompt**
- If neither env var nor file exists, you'll be prompted each time

The scripts check in this order: `ZAI_API_KEY` env → `ZHIPU_API_KEY` env → `~/.zai_api_key` file → prompt

### Quick Verification

After switching, verify it worked:
```bash
# Check settings file
cat ~/.claude/settings.json | jq 'keys'

# Look for ANTHROPIC_BASE_URL:
# - Present with "z.ai" → GLM mode
# - Absent → Claude mode
```

## 🐛 Common Issues

### "jq: command not found"
```bash
sudo apt install jq  # Ubuntu/Debian
```

### "Settings file not found"
Run Claude Code at least once:
```bash
claude --version
claude "Hello"
```

### "Already in [mode] mode"
This means you're already using that mode. No action needed!

### Want to start fresh?
```bash
# Switch back to Claude
./toggle-model.sh claude

# Remove backup (optional)
rm ~/.claude/settings.json.claude-backup
```

## 📊 Verification Commands

```bash
# 1. Check if backup exists
ls -lh ~/.claude/settings.json*

# 2. View current API endpoint
cat ~/.claude/settings.json | jq -r '.ANTHROPIC_BASE_URL // "Default (Anthropic)"'

# 3. View all environment variables in settings
cat ~/.claude/settings.json | jq 'to_entries | map(select(.key | startswith("ANTHROPIC") or . == "API_TIMEOUT_MS"))'

# 4. Count enabled plugins (should never change)
cat ~/.claude/settings.json | jq '.enabledPlugins | length'
```

## 🎯 Next Steps

1. ✅ Run `./toggle-model.sh status` to see current mode
2. ✅ Get your Z.ai API key from https://z.ai/manage-apikey/apikey-list
3. ✅ Try switching: `./toggle-model.sh glm`
4. ✅ Test with a simple Claude command
5. ✅ Switch back: `./toggle-model.sh claude`

## 📚 Learn More

- **Full Documentation**: See `README.md` in this directory
- **Z.ai Docs**: https://docs.z.ai/devpack/tool/claude
- **Get API Key**: https://z.ai/manage-apikey/apikey-list

---

**Questions?** Check the README.md or open an issue!

**Happy Switching! 🎉**
