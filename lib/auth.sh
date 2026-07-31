#!/bin/bash

# ==========================================
# MySQL Authentication Module
# ==========================================

MYSQL_CMD=()
MYSQL_DUMP_CMD=()


mysql_authentication()
{
    echo
    echo "Checking MySQL Authentication..."
    echo


    # Ubuntu socket authentication
    if sudo mysql -e "SELECT 1;" >/dev/null 2>&1
    then

        echo -e "${GREEN}Using sudo MySQL authentication${RESET}"

        MYSQL_CMD=(sudo mysql)
        MYSQL_DUMP_CMD=(sudo mysqldump)

        return 0

    fi



    echo
    echo "MySQL login required"
    echo


    read -rp "MySQL Username [root]: " MYSQL_USER

    MYSQL_USER=${MYSQL_USER:-root}


    read -rsp "MySQL Password: " MYSQL_PASS
    echo



    MYSQL_CMD=(
        mysql
        -u "$MYSQL_USER"
        --password="$MYSQL_PASS"
    )


    MYSQL_DUMP_CMD=(
        mysqldump
        -u "$MYSQL_USER"
        --password="$MYSQL_PASS"
    )



    if ! "${MYSQL_CMD[@]}" -e "SELECT 1;" >/dev/null 2>&1
    then
        echo -e "${RED}MySQL authentication failed${RESET}"
        exit 1
    fi



    echo -e "${GREEN}MySQL authentication successful${RESET}"
}
