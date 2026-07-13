#!/bin/bash

db_file() {
    echo "$DBDIR/$1.db"
}

db_exists() {
    [ -f "$(db_file "$1")" ]
}

db_load() {
    source "$(db_file "$1")"
}

db_save() {

cat > "$(db_file "$NAME")" <<EOF
NAME=$NAME
IP=$IP
TYPE=$TYPE
STATUS=$STATUS
CREATED=$CREATED
EOF

}

db_delete() {
    rm -f "$(db_file "$1")"
}

db_list() {
    find "$DBDIR" -name "*.db" | sort
}
