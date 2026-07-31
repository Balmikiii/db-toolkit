#!/bin/bash

# ==========================================
# Database Restore Module
# ==========================================


# ------------------------------------------
# Find Backup Files
# ------------------------------------------

find_backup_files()
{
    BACKUP_FILES=()

    while IFS= read -r file
    do
        BACKUP_FILES+=("$file")

    done < <(
        find "$RESTORE_PATH" -maxdepth 1 \
        -type f \( -name "*.sql" -o -name "*.sql.gz" \) \
        | sort
    )
}



# ------------------------------------------
# Select Backup File
# ------------------------------------------

select_backup_file()
{
    while true
    do
        read -p "Backup File or Directory [Current Directory]: " RESTORE_PATH

        RESTORE_PATH=${RESTORE_PATH:-.}


        # Direct file
        if [ -f "$RESTORE_PATH" ]
        then
            BACKUP_FILE="$RESTORE_PATH"
            break
        fi


        # Directory
        if [ -d "$RESTORE_PATH" ]
        then
            find_backup_files


            if [ ${#BACKUP_FILES[@]} -eq 0 ]
            then
                echo -e "${RED}No .sql or .sql.gz backup found${RESET}"
                continue
            fi


            echo
            echo "Available Backup Files"
            echo "----------------------"


            local count=1

            for file in "${BACKUP_FILES[@]}"
            do
                echo "$count) $(basename "$file")"
                ((count++))
            done


            echo


            while true
            do
                read -p "Select Backup File: " choice


                if [[ "$choice" =~ ^[0-9]+$ ]] &&
                   [ "$choice" -ge 1 ] &&
                   [ "$choice" -le "${#BACKUP_FILES[@]}" ]
                then
                    BACKUP_FILE="${BACKUP_FILES[$((choice-1))]}"
                    break 2
                else
                    echo -e "${RED}Invalid option${RESET}"
                fi

            done

        else
            echo -e "${RED}Path does not exist${RESET}"
        fi

    done
}



# ------------------------------------------
# Restore Database Selection
# ------------------------------------------

select_restore_database()
{
    get_databases


    echo
    echo "Available Databases"
    echo "--------------------"


    local count=1


    for db in "${DATABASES[@]}"
    do
        echo "$count) $db"
        ((count++))
    done


    # New database option
    CREATE_DB_OPTION=$count

    echo "$CREATE_DB_OPTION) Create New Database"


    echo


    while true
    do

        read -p "Restore Database: " choice


        # Existing database selection
        if [[ "$choice" =~ ^[0-9]+$ ]] &&
           [ "$choice" -ge 1 ] &&
           [ "$choice" -lt "$CREATE_DB_OPTION" ]
        then

            RESTORE_DB="${DATABASES[$((choice-1))]}"
            break


        # Create new database
        elif [ "$choice" -eq "$CREATE_DB_OPTION" ]
        then

            read -p "New Database Name: " RESTORE_DB


            if [ -z "$RESTORE_DB" ]
            then
                echo -e "${RED}Database name cannot be empty${RESET}"
                continue
            fi


            if database_exists "$RESTORE_DB"
            then
                echo -e "${YELLOW}Database already exists${RESET}"
                break
            fi


            echo
            echo "Creating database: $RESTORE_DB"


            "${MYSQL_CMD[@]}" \
            -e "CREATE DATABASE \`$RESTORE_DB\`;"



            if [ $? -eq 0 ]
            then
                echo -e "${GREEN}Database created successfully${RESET}"
                break
            else
                echo -e "${RED}Database creation failed${RESET}"
            fi


        else

            echo -e "${RED}Invalid selection${RESET}"

        fi

    done
}



# ------------------------------------------
# Restore Process
# ------------------------------------------

restore_database()
{
    select_backup_file

    select_restore_database



    if ! database_exists "$RESTORE_DB"
    then

        echo
        echo "Database does not exist:"
        echo "$RESTORE_DB"
        echo


        read -p "Create database? (Y/n): " create_db


        if [[ "$create_db" != "n" && "$create_db" != "N" ]]
        then
            "${MYSQL_CMD[@]}" \
            -e "CREATE DATABASE \`$RESTORE_DB\`;"
        else
            return
        fi

    fi



    echo
    echo "--------------------------------"
    echo "Backup File : $BACKUP_FILE"
    echo "Database    : $RESTORE_DB"
    echo "--------------------------------"
    echo



    read -p "Continue Restore? (Y/n): " confirm


    if [[ "$confirm" == "n" || "$confirm" == "N" ]]
    then
        echo "Restore cancelled"
        return
    fi



    echo
    echo "Starting Restore..."
    echo



    case "$BACKUP_FILE" in


    *.sql.gz)

        gunzip -c "$BACKUP_FILE" \
        | pv \
        | "${MYSQL_CMD[@]}" "$RESTORE_DB"

        RESULT=${PIPESTATUS[2]}

        ;;


    *.sql)

        pv "$BACKUP_FILE" \
        | "${MYSQL_CMD[@]}" "$RESTORE_DB"

        RESULT=${PIPESTATUS[1]}

        ;;


    *)

        echo -e "${RED}Unsupported file format${RESET}"
        return

        ;;

    esac



    if [ "$RESULT" -eq 0 ]
    then
        echo
        echo -e "${GREEN}Restore Completed Successfully${RESET}"

    else
        echo
        echo -e "${RED}Restore Failed${RESET}"
    fi
}
