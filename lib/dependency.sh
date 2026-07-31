#!/bin/bash

# ==========================================
# Dependency Checker
# ==========================================


check_command()
{
    command -v "$1" >/dev/null 2>&1
}


install_package()
{

    echo -e "${YELLOW}Installing $1 ...${RESET}"


    if command -v apt >/dev/null 2>&1
    then
        sudo apt update
        sudo apt install -y "$1"


    elif command -v dnf >/dev/null 2>&1
    then
        sudo dnf install -y "$1"


    elif command -v yum >/dev/null 2>&1
    then
        sudo yum install -y "$1"


    else
        echo -e "${RED}Package manager not supported${RESET}"
        exit 1
    fi

}



check_dependencies()
{

    echo

    REQUIRED=("mysql" "mysqldump" "gzip" "pv")


    for cmd in "${REQUIRED[@]}"
    do

        if check_command "$cmd"
        then
            echo -e "${GREEN}✔ $cmd found${RESET}"

        else
            echo -e "${YELLOW}$cmd not found${RESET}"


            read -p "Install $cmd? (Y/n): " ans


            if [[ "$ans" != "n" && "$ans" != "N" ]]
            then
                install_package "$cmd"
            else
                echo -e "${RED}$cmd is required${RESET}"
                exit 1
            fi

        fi

    done

    echo

}