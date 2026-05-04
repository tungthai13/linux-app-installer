#!/bin/bash

set -euo pipefail

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Error handler
trap 'echo -e "${RED}An error occurred. Returning to menu...${NC}" >&2; read -p "Press Enter to continue..."' ERR

# Default to Downloads, allow user to change
CURRENT_DIR="${HOME}/Downloads"

# Supported installer types
INSTALLER_PATTERNS=("*.deb" "*.sh" "*.AppImage" "*.tar.gz")

# Global array to store installer list
INSTALLERS=()

get_installers() {
    local -a installers=()

    # Use glob expansion with nullglob to avoid errors on no matches
    shopt -s nullglob
    for file in "$CURRENT_DIR"/{*.deb,*.sh,*.AppImage,*.tar.gz}; do
        [[ -f "$file" ]] && installers+=("$file")
    done
    shopt -u nullglob

    # Sort and print
    printf '%s\n' "${installers[@]}" | sort
}

show_menu() {
    clear
    echo "Current folder: $CURRENT_DIR"
    echo ""

    # Clear previous results and populate array with new scan
    INSTALLERS=()
    mapfile -t INSTALLERS < <(get_installers)

    if [[ ${#INSTALLERS[@]} -eq 0 ]]; then
        echo "No installers found in this folder."
    else
        echo "Installers found:"
        for i in "${!INSTALLERS[@]}"; do
            local size=$(du -h "${INSTALLERS[$i]}" | cut -f1)
            echo "$((i + 1))) $(basename "${INSTALLERS[$i]}") [$size]"
        done
    fi

    echo ""
    echo "Options:"
    echo "$((${#INSTALLERS[@]} + 1))) Change folder"
    echo "$((${#INSTALLERS[@]} + 2))) Exit"
    echo ""
}

install_file() {
    local file="$1"
    local filename=$(basename "$file")

    # Confirm before installing
    echo ""
    read -p "Install $filename? (y/n): " confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        echo "Cancelled."
        read -p "Press Enter to continue..."
        return 0
    fi

    echo ""
    echo "Installing $filename..."
    echo ""

    # Determine file type and run appropriate installer
    case "$file" in
        *.deb)
            install_deb "$file"
            ;;
        *.sh)
            install_sh "$file"
            ;;
        *.AppImage)
            install_appimage "$file"
            ;;
        *.tar.gz)
            install_targz "$file"
            ;;
        *)
            echo -e "${RED}Unknown file type: $file${NC}" >&2
            ;;
    esac

    echo ""
    read -p "Press Enter to continue..."
}

install_deb() {
    local file="$1"

    # Install the package
    if sudo dpkg -i "$file"; then
        echo -e "${GREEN}Package installed successfully.${NC}"
        echo ""
        echo "Resolving dependencies..."

        # Fix any missing dependencies
        if sudo apt install -f -y; then
            echo -e "${GREEN}Dependencies resolved.${NC}"
        else
            echo -e "${YELLOW}Some dependencies could not be resolved. Run 'sudo apt install -f' manually.${NC}" >&2
        fi
    else
        echo -e "${RED}Installation failed. Check error messages above.${NC}" >&2
        return 1
    fi
}

install_sh() {
    local file="$1"

    # Run the shell script
    if bash "$file"; then
        echo -e "${GREEN}Script executed successfully.${NC}"
    else
        echo -e "${RED}Script execution failed. Check error messages above.${NC}" >&2
        return 1
    fi
}

install_appimage() {
    local file="$1"

    # Make executable and run
    if ! chmod +x "$file"; then
        echo -e "${RED}AppImage execution failed: Could not make executable.${NC}" >&2
        return 1
    fi

    if "$file"; then
        echo -e "${GREEN}AppImage executed successfully.${NC}"
    else
        echo -e "${RED}AppImage execution failed. Check error messages above.${NC}" >&2
        return 1
    fi
}

install_targz() {
    local file="$1"
    local extract_dir=$(dirname "$file")

    echo "Extracting $file to $extract_dir..."

    if tar -xzf "$file" -C "$extract_dir"; then
        echo -e "${GREEN}Archive extracted successfully.${NC}"
        echo "Contents have been extracted to: $extract_dir"
    else
        echo -e "${RED}Extraction failed. Check error messages above.${NC}" >&2
        return 1
    fi
}

main() {
    while true; do
        show_menu

        # Cache the installer count to avoid repeated calculations
        local count=${#INSTALLERS[@]}
        local change_folder_option=$((count + 1))
        local exit_option=$((count + 2))

        read -p "Pick an option: " choice

        # Handle exit
        if [[ "$choice" == "$exit_option" ]]; then
            echo "Exiting."
            exit 0
        fi

        # Handle change folder
        if [[ "$choice" == "$change_folder_option" ]]; then
            read -p "Enter folder path: " new_dir

            # Expand ~ to home directory
            new_dir="${new_dir/#\~/$HOME}"

            # Convert to absolute path if relative
            if [[ ! "$new_dir" = /* ]]; then
                # Try to change to the directory and get its absolute path
                if cd "$new_dir" 2>/dev/null; then
                    new_dir="$(pwd)"
                    cd - > /dev/null  # Return to original directory
                else
                    echo -e "${RED}Invalid folder: $new_dir${NC}" >&2
                    read -p "Press Enter to continue..."
                    continue
                fi
            elif [[ ! -d "$new_dir" ]]; then
                echo -e "${RED}Invalid folder: $new_dir${NC}" >&2
                read -p "Press Enter to continue..."
                continue
            fi

            CURRENT_DIR="$new_dir"
            continue
        fi

        # Handle installer selection
        if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le "$count" ]]; then
            local installer_index=$((choice - 1))
            install_file "${INSTALLERS[$installer_index]}"
        else
            echo -e "${RED}Invalid option${NC}" >&2
            read -p "Press Enter to continue..."
        fi
    done
}

# Call main function
main
