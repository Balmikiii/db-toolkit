#!/bin/bash

# ==========================================
# Database Management Toolkit
# MySQL/MariaDB Backup & Restore Utility
# ==========================================

VERSION="1.0"

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LIB_DIR="$BASE_DIR/lib"


# ------------------------------------------
# Load Libraries
# ------------------------------------------

load_library()
{
    local file="$1"

    if [ -f "$LIB_DIR/$file" ]; then
        source "$LIB_DIR/$file"
    else
        echo "Missing library: $file"
        exit 1
    fi
}


load_library "colors.sh"
load_library "utils.sh"
load_library "dependency.sh"
load_library "auth.sh"
load_library "backup.sh"
load_library "restore.sh"



# ------------------------------------------
# Banner
# ------------------------------------------

show_banner()
{
    clear

    echo -e "${BLUE}"
    echo "=========================================="
    echo "       Database Management Toolkit"
    echo "              Version $VERSION"
    echo "=========================================="
    echo -e "${RESET}"
}



# ------------------------------------------
# Main Menu
# ------------------------------------------

main_menu()
{

while true
do

    show_banner


    echo "1) Backup Database"
    echo "2) Restore Database"
    echo "3) Exit"
    echo


    read -p "Select Option: " choice


    case $choice in

        1)
            check_dependencies
            mysql_authentication

            backup_database

            press_enter
            ;;


        2)
            check_dependencies
            mysql_authentication

            restore_database

            press_enter
            ;;


        3)
            echo
            echo "Goodbye!"
            exit 0
            ;;


        *)
            echo
            echo "Invalid Option"
            sleep 2
            ;;

    esac

done

}



# ------------------------------------------
# Start Program
# ------------------------------------------

main_menu