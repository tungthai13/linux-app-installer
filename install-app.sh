#!/bin/bash

set -euo pipefail

# Default to Downloads, allow user to change
CURRENT_DIR="${HOME}/Downloads"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Supported installer types
INSTALLER_PATTERNS=("*.deb" "*.sh" "*.AppImage" "*.tar.gz")

# Global array to store installer list
INSTALLERS=()

get_installers() {
    local -a installers=()

    # Collect all matching files
    for pattern in "${INSTALLER_PATTERNS[@]}"; do
        while IFS= read -r file; do
            if [[ -f "$file" ]]; then
                installers+=("$file")
            fi
        done < <(find "$CURRENT_DIR" -maxdepth 1 -name "$pattern" -type f 2>/dev/null | sort)
    done

    # Print installers one per line
    printf '%s\n' "${installers[@]}"
}

show_menu() {
    clear
    echo "Current folder: $CURRENT_DIR"
    echo ""

    # Get installers into an array
    mapfile -t INSTALLERS < <(get_installers)

    if [[ ${#INSTALLERS[@]} -eq 0 ]]; then
        echo "No installers found in this folder."
    else
        echo "Installers found:"
        for i in "${!INSTALLERS[@]}"; do
            echo "$((i + 1))) $(basename "${INSTALLERS[$i]}")"
        done
    fi

    echo ""
    echo "Options:"
    echo "$((${#INSTALLERS[@]} + 1))) Change folder"
    echo "$((${#INSTALLERS[@]} + 2))) Exit"
    echo ""
}

main() {
    while true; do
        show_menu

        local change_folder_option=$((${#INSTALLERS[@]} + 1))
        local exit_option=$((${#INSTALLERS[@]} + 2))

        read -p "Pick an option: " choice

        # Handle exit
        if [[ "$choice" == "$exit_option" ]]; then
            echo "Exiting."
            exit 0
        fi

        # Handle change folder
        if [[ "$choice" == "$change_folder_option" ]]; then
            read -p "Enter folder path: " new_dir
            if [[ -d "$new_dir" ]]; then
                CURRENT_DIR="$new_dir"
            else
                echo -e "${RED}Invalid folder: $new_dir${NC}"
                read -p "Press Enter to continue..."
            fi
            continue
        fi

        # Handle installer selection
        if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le "${#INSTALLERS[@]}" ]]; then
            local installer_index=$((choice - 1))
            # Installation handler will be implemented in Task 3
            echo "Installation handler will be implemented in Task 3"
            read -p "Press Enter to continue..."
        else
            echo -e "${RED}Invalid option${NC}"
            read -p "Press Enter to continue..."
        fi
    done
}

# Call main function
main
