#!/bin/bash

# ==========================================
# Database Backup Module
# ==========================================


# ------------------------------------------
# Get Database List
# ------------------------------------------

get_databases()
{
    DATABASES=()

    while IFS= read -r db
    do
        case "$db" in
            information_schema|mysql|performance_schema|sys)
                continue
                ;;
            *)
                DATABASES+=("$db")
                ;;
        esac

    done < <("${MYSQL_CMD[@]}" -N -e "SHOW DATABASES;")
}



# ------------------------------------------
# Select Database
# ------------------------------------------

select_database()
{
    get_databases

    if [ ${#DATABASES[@]} -eq 0 ]
    then
        echo -e "${RED}No database found${RESET}"
        exit 1
    fi


    echo
    echo "Available Databases"
    echo "--------------------"


    local count=1

    for db in "${DATABASES[@]}"
    do
        echo "$count) $db"
        ((count++))
    done


    echo


    while true
    do
        read -p "Select Database: " choice


        if [[ "$choice" =~ ^[0-9]+$ ]] &&
           [ "$choice" -ge 1 ] &&
           [ "$choice" -le "${#DATABASES[@]}" ]
        then
            SELECTED_DB="${DATABASES[$((choice-1))]}"
            break
        else
            echo -e "${RED}Invalid selection${RESET}"
        fi

    done
}



# ------------------------------------------
# Backup Directory
# ------------------------------------------

get_backup_directory()
{
    while true
    do
        read -p "Backup Directory [Current Directory]: " BACKUP_DIR

        BACKUP_DIR=${BACKUP_DIR:-.}


        if [ -d "$BACKUP_DIR" ]
        then

            if [ -w "$BACKUP_DIR" ]
            then
                break
            else
                echo -e "${RED}No write permission${RESET}"
            fi

        else
            echo -e "${RED}Directory does not exist${RESET}"
        fi

    done
}



# ------------------------------------------
# Compression Choice
# ------------------------------------------

choose_compression()
{
    read -p "Compress Backup? (y/N): " compress


    case "$compress" in
        y|Y)
            COMPRESS=true
            ;;
        *)
            COMPRESS=false
            ;;
    esac
}



# ------------------------------------------
# Create Backup
# ------------------------------------------

backup_database()
{
    select_database

    get_backup_directory

    choose_compression


    DATE=$(date +"%Y_%m_%d")


    if [ "$COMPRESS" = true ]
    then
        BACKUP_FILE="$BACKUP_DIR/${DATE}_${SELECTED_DB}.sql.gz"
    else
        BACKUP_FILE="$BACKUP_DIR/${DATE}_${SELECTED_DB}.sql"
    fi



    if [ -f "$BACKUP_FILE" ]
    then
        echo "Backup already exists:"
        echo "$BACKUP_FILE"


        read -p "Overwrite? (Y/n): " ans


        if [[ "$ans" == "n" || "$ans" == "N" ]]
        then
            return
        fi
    fi



    echo
    echo "--------------------------------"
    echo "Database    : $SELECTED_DB"
    echo "Destination : $BACKUP_FILE"
    echo "Compression : $COMPRESS"
    echo "--------------------------------"
    echo



    read -p "Continue Backup? (Y/n): " confirm


    if [[ "$confirm" == "n" || "$confirm" == "N" ]]
    then
        echo "Backup cancelled"
        return
    fi



    echo
    echo "Starting Backup..."
    echo



    if [ "$COMPRESS" = true ]
    then

        echo "Calculating backup size..."

	DUMP_SIZE=$(
	    "${MYSQL_DUMP_CMD[@]}" \
	    --single-transaction \
	    --quick \
	    --skip-comments \
	    "$SELECTED_DB" \
	    | wc -c
	)


	echo "Estimated Size: $(numfmt --to=iec "$DUMP_SIZE")"
	echo


	"${MYSQL_DUMP_CMD[@]}" \
	--single-transaction \
	--quick \
	--skip-comments \
	"$SELECTED_DB" \
	| pv -s "$DUMP_SIZE" \
	| gzip > "$BACKUP_FILE"


    else

        echo "Calculating backup size..."

	DUMP_SIZE=$(
	    "${MYSQL_DUMP_CMD[@]}" \
	    --single-transaction \
	    --quick \
	    --skip-comments \
	    "$SELECTED_DB" \
	    | wc -c
	)


	echo "Starting Backup..."
	echo "Estimated Size: $(numfmt --to=iec "$DUMP_SIZE")"
	echo


	"${MYSQL_DUMP_CMD[@]}" \
	--single-transaction \
	--quick \
	--skip-comments \
	"$SELECTED_DB" \
	| pv -s "$DUMP_SIZE" \
	> "$BACKUP_FILE"

    fi



    if [ ${PIPESTATUS[0]} -eq 0 ]
    then

        SIZE=$(du -h "$BACKUP_FILE" | awk '{print $1}')


        echo
        echo -e "${GREEN}Backup Completed Successfully${RESET}"
        echo
        echo "File : $BACKUP_FILE"
        echo "Size : $SIZE"


    else

        echo
        echo -e "${RED}Backup Failed${RESET}"

    fi
}
