baseDir="./DBs/"

connectDB() {
    case "$choiceTable" in
    1)
        createTable
        ;;
    2)
        listTables
        sleep 2.5
        ;;
    3)
        dropTable
        ;;
    4)
        insertIntoTable
        ;;
    5)
        selectFromTable
        ;;
    6)
        deleteFromTable
        ;;
    7)
        updateTable
        ;;
    8)
        tableOptions
        ;;
    9)
        exit
        ;;
    *)
        exit
        ;;
    esac
}

deleteFromTable() {
    read -rp "Enter the table name: " tablename
    if [ -z "$tablename" ] || [ ! -f "$baseDir/$DB/$tablename" ]; then
        echo "Invalid table name"
        read -rp "Enter the table name: " tablename
    fi
    read -rp "Enter the ID: " id
    if [ -z "$id" ]; then
        echo "No ID entered"
        read -rp "Enter the ID: " id
    fi
    tableID=$(sed -n '3,$p' "$baseDir/$DB/$tablename" | cut -d',' -f1)

    if sed -i "/^$tableID/d" "$baseDir/$DB/$tablename"; then
        echo "Record deleted"
    else
        echo "Record not found"
        read -rp "Enter the table name: " tablename
    fi
    sleep 2.5
}

tableOptions() {
    echo -e "Avilable databases: \n "
    ls $baseDir
    echo -e "choose a DB: "
    read -r DB
    if [ ! -d "$baseDir/$DB" ] || [ -z "$DB" ]; then
        echo "Invalid DB"
        exit
    fi
}

tableOptions2() {
    echo -e "choose a number: \n[1]Create a table \n[2]List tables \n[3]Drop table \n[4]Insert into table \n[5]Select from table \n[6]Delete from table \n[7]Update table \n[8]Change DB \n[9]Exit:\n"
    read -r choiceTable
}

createDB() {
    read -rp "Enter the name of the database to be created: " dbname
    if [ -d "$baseDir/$dbname" ]; then
        echo "Database already exists"
    else
        mkdir "$baseDir/$dbname"
    fi
}
dropDB() {
    echo -e "These are the avilable databases: "
    ls "$baseDir"
    read -rp "Enter the name of the database to be dropped: " dbname
    while [ -z "$dbname" ] || [ ! -d "$baseDir/$dbname" ]; do
        echo "enter a valid database name"
        read -rp "Enter the name of the database to be dropped: " dbname
    done
    rm -rf "$baseDir/$dbname/"
    echo "Database dropped"
}
listDBs() {
    if [ -z "$(ls -A "$baseDir")" ]; then
        echo "No databases exist"
    else
        echo "These are the avilable databases: "
        ls "$baseDir"
    fi
}
updateTable() {
    echo -e "These are the avilable tables: "
    ls "$baseDir/$DB"
    read -rp "Enter the table name: " tablename
    if [ -z "$tablename" ] || [ ! -f "$baseDir/$DB/$tablename" ]; then
        echo "Invalid table name"
        read -rp "Enter the table name: " tablename
    fi
    echo -e "These are the table content: "
    sed -n '2,$p' "$baseDir/$DB/$tablename"
    sleep 2.5
    read -rp "Enter the ID and field to be updated: " id
    if [ -z "$id" ]; then
        echo "No ID entered"
        read -rp "Enter the ID: " id
    fi
    echo -e "These are the avilable fields: "
    grep -E "^$id" "$baseDir/$DB/$tablename"
    read -rp "Enter the field to be updated: " field
    if [ -z "$field" ]; then
        echo "No field entered"
        read -rp "Enter the field name: " field
    fi
    read -rp "Enter the the new field value: " newField
    if [ -z "$newField" ]; then
        echo "no new field value entered"
        read -rp "Enter the new field value: " newField
    fi
    old=$(grep -E "^$id" "$baseDir/$DB/$tablename" | grep -o "$field")
    lineNum=$(grep -no "^$id" "$baseDir/$DB/$tablename" | cut -d: -f1)
    sed -i "${lineNum}s/$old/$newField/" "$baseDir/$DB/$tablename"
}

selectFromTable() {
    echo -e "These are the avilable tables: "
    ls "$baseDir/$DB"
    read -rp "Enter the table name: " tablename
    if [ -z "$tablename" ] || [ ! -f "$baseDir/$DB/$tablename" ]; then
        echo "Invalid table name"
        read -rp "Enter the table name: " tablename
    fi
    read -rp "Enter the ID: " id
    if [ -z "$id" ]; then
        echo "No ID entered"
        read -rp "Enter the ID: " id
    fi
    grep -E "^$id" "$baseDir/$DB/$tablename" && echo "Record found" || echo "Record not found"
    sleep 2.5
}

insertIntoTable() {
    echo -e "These are the avilable tables: "
    ls "$baseDir/$DB"
    read -rp "Enter the table name: " tablename
    if [ -z "$tablename" ] || [ ! -f "$baseDir/$DB/$tablename" ]; then
        echo "Invalid table name"
        read -rp "Enter the table name: " tablename
    fi
    count=$(cat "$baseDir/$DB/$tablename" 2>/dev/null | wc -l)
    if [[ "$count" -lt 2 ]]; then
        insertTableStructure
    fi
    while true; do
        read -rp "Enter field values: (press q to exit) " rows
        if [[ -z "$rows" ]]; then
            echo "No fields entered"
            read -rp "Enter field names: " rows
        fi
        if [ "$rows" == "q" ]; then
            break
        fi
        existingPKs=$(sed -n '3,$p' "$baseDir/$DB/$tablename" | cut -d',' -f1)
        newPK=$(echo "$rows" | cut -d',' -f1)
        testPK=$(echo "$existingPKs" | grep -qx "$newPK")
        if echo "$existingPKs" | grep -qx "$newPK"; then
            echo "Primary key is duplicated"
            read -rp "Enter field names: (press q to exit) " rows
        fi

        if [[ -z "$testPK" ]]; then
            echo "Primary key not inserted"
            read -rp "Enter field names: (press q to exit) " rows
        fi

        echo "$rows" >>"$baseDir/$DB/$tablename"
    done
}

insertTableStructure() {
    while [ -z "$tablename" ] || [ ! -f "$baseDir/$DB/$tablename" ]; do
        echo -e "These are the avillable tables: "
        listTables
        read -rp "Enter the name of the table: " tablename
    done
    read -rp "Enter data types seperated by a comma: " data
    while [ -z "$data" ]; do
        echo "No data entered"
        read -rp "Enter data types seperated by a comma: " data
    done
    echo "$data" >>"$baseDir/$DB/$tablename"
    read -rp "Starting by primary key enter the values: " columns
    while [ -z "$columns" ]; do
        echo "No columns entered"
        read -rp "Starting by primary key enter the columns" columns
    done
    echo "$columns" >>"$baseDir/$DB/$tablename"
}

createTable() {
    read -rp "Enter the table name: " tablename
    if [ -f "$baseDir/$DB/$tablename" ] || [ -z "$tablename" ]; then
        echo "Table already exists"
        read -rp "Enter the table name: " tablename
    else
        touch "$baseDir/$DB/$tablename"
    fi
}

listTables() {
    ls "$baseDir/$DB"
}

dropTable() {
    echo -e "These are the avilable tables: "
    ls "$baseDir/$DB"
    read -rp "Enter the name of the table to be dropped: " tablename
    while [ -z "$tablename" ] || [ ! -f "$baseDir/$DB/$tablename" ]; do
        echo "enter a valid table name"
        read -rp "Enter the name of the table to be dropped: " tablename
    done
    rm "$baseDir/$DB/$tablename"
}
