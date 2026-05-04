# App Installer Tool

A lightweight CLI tool to install applications from your Downloads folder or any directory.

## Usage

```bash
./install-app.sh
```

## Features

- **Interactive menu** - Select installers from a numbered list
- **Multi-format support** - Handles .deb, .sh, .AppImage, and .tar.gz files
- **File sizes displayed** - See the size of each installer before selecting
- **Automatic dependency resolution** - Fixes dependencies after .deb installs
- **Folder switching** - Change directories without exiting the tool
- **Safe installation** - Confirms before installing each app
- **Error handling** - Graceful error messages and recovery

## Supported Formats

| Format | Handler | Notes |
|--------|---------|-------|
| `.deb` | dpkg installer | Auto-resolves dependencies with `apt install -f` |
| `.sh` | Bash script execution | Executes the shell script as-is |
| `.AppImage` | Portable Linux application | Makes executable and runs directly |
| `.tar.gz` | Archive extraction | Extracts to the same directory |

## Installation

1. Make the script executable:
```bash
chmod +x install-app.sh
```

2. Run from Downloads folder:
```bash
./install-app.sh
```

Or add to PATH for system-wide access:
```bash
sudo ln -s $(pwd)/install-app.sh /usr/local/bin/install-app
install-app
```

## Menu Guide

When you run the tool, you'll see:
- A numbered list of installer files in the current folder
- File sizes for each installer
- Options to change folder or exit

Select an option by entering its number. The tool will confirm before installing.

## Examples

### Install a .deb package
1. Place package in Downloads folder
2. Run `./install-app.sh`
3. Select the package number
4. Confirm installation
5. Tool automatically resolves dependencies

### Extract a tar.gz archive
1. Place archive in Downloads folder
2. Run `./install-app.sh`
3. Select the archive number
4. Confirm extraction
5. Contents are extracted to the same directory

### Navigate to a different folder
1. Run `./install-app.sh`
2. Select "Change folder" option
3. Enter path (supports `~` for home directory and relative paths)
4. Tool shows installers in the new location

## Requirements

- Bash 4.0+
- Standard Unix tools (dpkg, apt, tar, find, du)
- sudo access (for package installation and dependency resolution)

## Error Handling

The tool provides clear error messages for:
- Invalid folder paths
- Invalid menu selections
- Installation failures
- File not found errors

All errors are recoverable—you'll be returned to the menu to try again.

## Troubleshooting

**"sudo: a terminal is required to read the password"**
- This is normal for .deb files. The tool will prompt for your password.

**"Some dependencies could not be resolved"**
- Try running `sudo apt install -f` manually to resolve remaining issues.

**AppImage won't run**
- Ensure the system has the necessary libraries. Try running the AppImage directly from terminal to see detailed error messages.

**Extraction fails for tar.gz**
- Check that you have write permissions in the Downloads folder.

## License

Free to use and modify for personal use.
