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

show_menu() {
    clear
    echo "Current folder: $CURRENT_DIR"
    echo ""
    echo "Installers found:"

    # Scan for installers and store in array
    local -a installers=()
    for pattern in "${INSTALLER_PATTERNS[@]}"; do
        while IFS= read -r -d '' file; do
            installers+=("$file")
        done < <(find "$CURRENT_DIR" -maxdepth 1 -name "$pattern" -type f -print0 | sort -z)
    done

    # Display menu
    if [[ ${#installers[@]} -eq 0 ]]; then
        echo "No installers found."
    else
        for i in "${!installers[@]}"; do
            echo "$((i + 1))) $(basename "${installers[$i]}")"
        done
    fi

    echo ""
    echo "Options:"
    echo "$((${#installers[@]} + 1))) Change folder"
    echo "$((${#installers[@]} + 2))) Exit"
    echo ""

    # Return the number of installers found (used in main loop)
    return ${#installers[@]}
}

main() {
    while true; do
        show_menu
        local num_installers=$?
        local change_folder_option=$((num_installers + 1))
        local exit_option=$((num_installers + 2))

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

        # Handle installer selection (1 to num_installers)
        if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le "$num_installers" ]]; then
            local installer_index=$((choice - 1))
            # We'll implement the install function in Task 2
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
