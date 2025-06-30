#!/usr/bin/env sh

STUDY_NAME=${1:-"motu"}
DATA_DIR="studies/$STUDY_NAME/data"

echo "Cleaning generated files in $STUDY_NAME"

rm -f $DATA_DIR/01-clean/*
rm -f $DATA_DIR/02-json/*
rm -f $DATA_DIR/03-bundles/*
rm -f $DATA_DIR/data_cleaning.out.html