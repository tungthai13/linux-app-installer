# App Installer Tool Design

**Date:** 2026-05-04  
**Purpose:** Create a CLI tool to install applications from the Downloads folder by selecting from a menu

## Overview

A lightweight bash script that scans a directory for installer files, presents them in an interactive menu, and installs them with appropriate handlers for different file types.

## Architecture & Workflow

The tool operates as a single bash script with these phases:

1. **Startup** — Initialize in `~/Downloads` (user can change folder anytime)
2. **Scan** — Find all .deb, .sh, .AppImage, .tar.gz files in current directory
3. **Display** — Show numbered menu of found installers
4. **Menu Loop** — User selects: install a file, change folder, or exit
5. **Confirmation** — Before installing, show filename and ask for confirmation
6. **Install** — Execute with method appropriate to file type
7. **Post-install** — For .deb files, automatically run `sudo apt install -f` to resolve dependencies

The script is self-contained with no external dependencies beyond standard Unix tools.

## Menu Structure & User Interaction

Main menu displays:
- Current folder path
- Numbered list of found installers (sorted alphabetically)
- Options to change folder or exit

Example:
```
Current folder: /home/user/Downloads

Installers found:
1) firefox.deb
2) discord.sh
3) blender.tar.gz
4) gimp.AppImage

Options:
5) Change folder
6) Exit

Pick an option:
```

**User flows:**

- **Select installer (1-4):** Shows prompt "Install firefox.deb? (y/n): "
  - If yes: Execute installation, show output, return to menu
  - If no: Return to menu

- **Change folder (5):** Prompt user for path (absolute or relative)
  - If valid directory: Update current folder, redisplay menu
  - If invalid: Show error message, stay in current folder

- **Exit (6):** Clean exit

## File Detection & Installation Logic

**Detection:**
- Scan directory for files matching: `*.deb`, `*.sh`, `*.AppImage`, `*.tar.gz`
- Only show regular files (skip directories)
- Sort alphabetically for consistent ordering

**Installation methods:**

| File Type | Command | Notes |
|-----------|---------|-------|
| `.deb` | `sudo dpkg -i <file>` | Then run `sudo apt install -f` |
| `.sh` | `bash <file>` | Script prompts for sudo if needed |
| `.AppImage` | `chmod +x <file> && ./<file>` | Make executable and run (no sudo needed) |
| `.tar.gz` | `tar -xzf <file>` | Extract in place, user handles extracted files |

**Post-install for .deb:**
- After `dpkg -i` succeeds, run `sudo apt install -f` to resolve any missing dependencies
- Show result to user

## Error Handling

| Scenario | Behavior |
|----------|----------|
| No installers found | Show "No installers found in [folder]", return to menu |
| Invalid folder path | Show error, stay in current folder |
| Installation fails | Show error message (exit code and stderr), return to menu |
| Permission denied | Let sudo handle password prompt |
| File disappears | Show "File not found", return to menu |
| Dependency resolution fails | Show what `apt install -f` failed on, user can retry or fix manually |

All errors result in returning to the menu so user can try again or switch folders.

## Implementation Details

**File structure:**
- Single script file: `install-app.sh` (or similar name)
- Can be placed in `~/Downloads` or added to `$PATH`

**Script structure:**
- Bash shebang: `#!/bin/bash`
- Configuration: Current folder variable (defaults to `~/Downloads`)
- Functions: scan_installers(), show_menu(), install_file(), change_folder()
- Main loop: Read user input, dispatch to appropriate function

**Testing:**
- Test with sample .deb file (e.g., a simple package)
- Test folder switching
- Test invalid paths
- Test cancellation (y/n prompt)

## Success Criteria

1. ✓ Displays installer files in clean numbered menu
2. ✓ User can select and install a file
3. ✓ Confirmation prompt prevents accidental installs
4. ✓ Automatic dependency fixing after .deb install
5. ✓ Folder switching works smoothly
6. ✓ Error messages are clear and recoverable
7. ✓ Script is self-contained and easy to run
