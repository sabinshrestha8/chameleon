# chameleon 🦎

A simple CLI tool to manage and switch between multiple `.env` files without any trouble.

Works on **macOS**, **Linux** (including **WSL**), and **Windows** (via Git Bash / MSYS2 / Cygwin).

**Alias:** `cham` - Use `cham` instead of `chameleon` for quicker commands!

## Features

- 📁 **Save** multiple env profiles per project
- 🔄 **Switch** between profiles instantly
- 📋 **List** all saved profiles
- 🔍 **Diff** compare two profiles
- ✏️ **Edit** profiles directly
- 📤 **Import/Export** env files
- 🗂️ **Project-aware** - profiles are stored per project directory

## Installation

### Quick Install

```bash
git clone https://github.com/ayxsth/chameleon.git
cd chameleon
./install.sh
```

On **Windows**, run the same command from a **Git Bash** (or MSYS2 / Cygwin) prompt.
The installer detects these automatically: it skips `sudo`, installs into `~/bin`
(which Git Bash adds to your `PATH` on startup), and creates the `cham` alias as a
copy instead of a symlink. Open a new terminal afterwards so `cham` is found.

Under **WSL** you're running a real Linux environment, so the installer follows the
**Linux** path above — `sudo` into `/usr/local/bin` — not the `~/bin` flow.

### Manual Install

**macOS / Linux:**

```bash
# Copy the script to your PATH
sudo cp bin/chameleon /usr/local/bin/chameleon
sudo chmod +x /usr/local/bin/chameleon

# Create short alias
sudo ln -sf /usr/local/bin/chameleon /usr/local/bin/cham
```

**Windows (Git Bash):**

```bash
# Copy the script into ~/bin (no sudo, already on PATH in Git Bash)
mkdir -p ~/bin
cp bin/chameleon ~/bin/chameleon
chmod +x ~/bin/chameleon

# Create the short alias (copy, since symlinks need admin on Windows)
cp bin/chameleon ~/bin/cham
chmod +x ~/bin/cham
```

### Custom Install Location

```bash
CHAM_INSTALL_DIR=~/bin ./install.sh
```

## Uninstallation

```bash
./uninstall.sh
```

Or manually:

```bash
# Remove the binaries
sudo rm /usr/local/bin/chameleon /usr/local/bin/cham

# Optionally remove saved profiles
rm -rf ~/.chameleon
```

## Usage

### Initialize chameleon in your project

```bash
cd /your/project
cham init
```

### Save your current .env as a profile

```bash
cham save development
cham save production
cham save staging
```

### List all saved profiles

```bash
cham list
# or
cham ls
```

Output:

```
Saved profiles:
  ● development (active)
  ○ production
  ○ staging
```

### Switch to a different profile

```bash
cham use production
```

### View current active profile

```bash
cham current
```

### Show contents of a profile

```bash
# Show current .env
cham show

# Show a specific profile
cham show production
```

### Compare two profiles

```bash
cham diff development production

# Compare with current .env
cham diff . production
cham diff current production
```

### Edit a profile

```bash
cham edit development
# Opens in $EDITOR (defaults to vim)
```

### Copy a profile

```bash
cham copy development development-backup
```

### Rename a profile

```bash
cham rename staging qa
```

### Import an external env file

```bash
cham import /path/to/.env.example example
```

### Export a profile

```bash
cham export production > .env.production.backup
```

### Delete a profile

```bash
cham delete staging
# or
cham rm staging
```

### List all projects with saved profiles

```bash
cham projects
```

## Commands Reference

| Command                | Aliases           | Description                                 |
| ---------------------- | ----------------- | ------------------------------------------- |
| `list`                 | `ls`              | List all saved profiles for current project |
| `use <profile>`        | `switch`          | Switch to a specific profile                |
| `save <profile>`       | `add`             | Save current .env as a new profile          |
| `show [profile]`       | `cat`             | Show contents of a profile                  |
| `current`              | `status`          | Show which profile is currently active      |
| `delete <profile>`     | `rm`, `remove`    | Delete a saved profile                      |
| `diff <p1> <p2>`       | `compare`         | Show differences between two profiles       |
| `edit <profile>`       | -                 | Edit a profile with $EDITOR                 |
| `copy <src> <dst>`     | `cp`              | Copy a profile to a new name                |
| `import <file> <name>` | -                 | Import an env file as a profile             |
| `export <profile>`     | -                 | Export a profile to stdout                  |
| `init`                 | -                 | Initialize chameleon for current project    |
| `projects`             | -                 | List all projects with saved profiles       |
| `help`                 | `-h`, `--help`    | Show help message                           |
| `version`              | `-v`, `--version` | Show version                                |

## Environment Variables

| Variable           | Default          | Description                             |
| ------------------ | ---------------- | --------------------------------------- |
| `CHAM_HOME`        | `~/.chameleon`   | Base directory for chameleon storage    |
| `EDITOR`           | `vim`            | Editor for `cham edit` command          |
| `CHAM_INSTALL_DIR` | `/usr/local/bin` (`~/bin` on Windows) | Installation directory (for install.sh) |

## How It Works

chameleon stores profiles in `~/.chameleon/store/` organized by project path:

```
~/.chameleon/
└── store/
    └── Users_username_myproject/
        ├── .current          # tracks active profile
        ├── development
        ├── production
        └── staging
```

When you run `cham use <profile>`, it:

1. Checks for unsaved changes in your current `.env`
2. Optionally saves those changes
3. Copies the selected profile to `.env`
4. Updates the `.current` tracker

## Example Workflow

```bash
# Start a new project
cd ~/projects/myapp

# Initialize chameleon
cham init

# Save your local development config
cham save local

# Create and save production config
# Edit .env with production values...
cham save production

# Create staging config from production
cham copy production staging
cham edit staging

# Switch between environments
cham use local      # For local development
cham use staging    # For staging tests
cham use production # For production deployment

# Compare environments
cham diff local production
```

## Tips

- Use descriptive profile names: `local`, `development`, `staging`, `production`, `testing`
- Run `cham diff . production` before deploying to see what's different
- Use `cham export` to backup profiles or share them securely
- Add `.env` to `.gitignore` but commit `.env.example`

## License

MIT
