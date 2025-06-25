#!/usr/bin/env sh

STUDY_NAME=${1:-"motu"}

echo "Cleaning generated files in $STUDY_NAME"

rm -f studies/$STUDY_NAME/01-clean-dataset/*
rm -f studies/$STUDY_NAME/02-json-dataset/*
rm -f studies/$STUDY_NAME/03-bundles/*
rm -f studies/$STUDY_NAME/data_cleaning.out.html