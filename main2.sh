#!/usr/bin/env sh
set -e

STUDY_NAME=${1:-"motu"}

BASE_DIR=$(dirname "$0")

#ROOT_DIR=$(realpath "$BASE_DIR/../..")
#echo $ROOT_DIR

RESOURCES_DIR="$BASE_DIR/resources/$STUDY_NAME"
DATA_DIR="$BASE_DIR/studies/$STUDY_NAME"
INDEX_DIR="$DATA_DIR/index-files"

FHIR_MATCHBOX_URL=http://localhost:8080/matchboxv3/fhir
FHIR_SERVER_URL=http://localhost:8081/fhir

# Upload FHIR resources
for TYPE in StructureDefinition Questionnaire CodeSystem ValueSet Organization; do
    find "$RESOURCES_DIR/fhir/$TYPE" -type f | fpu-resource-uploader \
        --fhir-server "$FHIR_SERVER_URL" \
        --resource-type "$TYPE"
done

# Upload Mappings
find "$RESOURCES_DIR/mappings" -type f | fpu-mappings-uploader \
    --fhir-server "$FHIR_MATCHBOX_URL"

# Data cleaning
PYDEVD_DISABLE_FILE_VALIDATION=1 python -m jupyter nbconvert --to html \
    --execute "$DATA_DIR/scripts/data_cleaning.ipynb" \
    --stdout > "$DATA_DIR/data_cleaning.out.html"

# CSV to JSON
fpu-csv-to-json \
    --output-directory "$DATA_DIR/02-json-dataset" \
    --index-value "$(cat $INDEX_DIR/csv-to-json-index.json)" \
    --types-file "$DATA_DIR/scripts/data_cleaning.types.json"

# FHIR conversion
fpu-conversion \
    --matchbox-server "$FHIR_MATCHBOX_URL" \
    --index-value "```$(cat $INDEX_DIR/conversion-index.json)```" \
    --output-directory "$DATA_DIR/03-bundles" \
    --executor-threads 20

# Send Bundles
for BUNDLE in $(ls $DATA_DIR/03-bundles/*ToBundle_*.json | sed -E 's|.*/(.*)_.*|\1|' | sort -u); do
    fpu-bundle-sender \
        --fhir-server-url "$FHIR_SERVER_URL" \
        --executor-threads 20 \
        --files "$DATA_DIR/03-bundles/${BUNDLE}_*.json"
done
