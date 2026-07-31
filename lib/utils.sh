#!/bin/bash

# ==========================================
# Utility Functions
# ==========================================


# ------------------------------------------
# Press Enter Pause
# ------------------------------------------

press_enter()
{
    echo
    read -p "Press Enter to continue..."
}



# ------------------------------------------
# Check Root/Sudo
# ------------------------------------------

check_sudo()
{
    if ! sudo -v >/dev/null 2>&1
    then
        echo -e "${RED}Sudo permission required${RESET}"
        exit 1
    fi
}



# ------------------------------------------
# File Size Display
# ------------------------------------------

show_file_size()
{
    local file="$1"

    if [ -f "$file" ]
    then
        du -h "$file" | awk '{print $1}'
    else
        echo "0"
    fi
}



# ------------------------------------------
# Confirm Action
# ------------------------------------------

confirm_action()
{
    local message="$1"

    read -p "$message (Y/n): " answer


    if [[ "$answer" == "n" || "$answer" == "N" ]]
    then
        return 1
    fi

    return 0
}



# ------------------------------------------
# Check Database Exists
# ------------------------------------------

database_exists()
{
    local db="$1"


    RESULT=$(
        "${MYSQL_CMD[@]}" \
        -N \
        -e "SHOW DATABASES LIKE '$db';"
    )


    if [ "$RESULT" == "$db" ]
    then
        return 0
    else
        return 1
    fi
}
