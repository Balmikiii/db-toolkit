#!/bin/bash

# ==========================================
# Database Create Module
# ==========================================


create_database()
{

    echo
    echo "Database Setup"
    echo "==============="
    echo


    read -rp "Database Name: " DB_NAME


    if [ -z "$DB_NAME" ]
    then
        echo -e "${RED}Database name required${RESET}"
        return 1
    fi



    read -rp "Application Database User: " DB_USER


    if [ -z "$DB_USER" ]
    then
        echo -e "${RED}Database user required${RESET}"
        return 1
    fi



    read -rsp "Application Database Password: " DB_PASS
    echo



    echo
    echo "Creating Database and User..."
    echo



    "${MYSQL_CMD[@]}" <<SQL

CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\`
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;


CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASS}';


GRANT ALL PRIVILEGES 
ON \`${DB_NAME}\`.*
TO '${DB_USER}'@'localhost';


FLUSH PRIVILEGES;

SQL



    if [ $? -eq 0 ]
    then

        echo
        echo -e "${GREEN}Database Setup Completed${RESET}"
        echo

        echo "Database : $DB_NAME"
        echo "User     : $DB_USER"

    else

        echo -e "${RED}Database Setup Failed${RESET}"

    fi

}
