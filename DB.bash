#!/usr/bin/env bash

source "./function.bash"

if [ ! -d "$baseDir" ]; then
    mkdir "$baseDir"
fi

while true; do
    echo -e "choose a number: \n[1]Create a database \n[2]Drop a database \n[3]List databases \n[4]Connect to a database \n[5]Exit:\n"
    read -r choice

    case $choice in
    1)
        createDB
        ;;
    2)
        dropDB
        ;;
    3)
        listDBs
        sleep 4
        ;;
    4)
        tableOptions
        while true; do
            tableOptions2
            connectDB
        done
        ;;
    5)
        exit
        ;;
    *)
        exit
        ;;
    esac
done
