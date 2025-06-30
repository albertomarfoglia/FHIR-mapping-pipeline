# #!/usr/bin/env sh
set -e

STUDY_NAME=${1:-"motu"}

BASE_DIR=$(dirname "$0")
STUDY_DIR="$BASE_DIR/studies/$STUDY_NAME"

RESOURCES_DIR="$STUDY_DIR/resources"
DATA_DIR="$STUDY_DIR/data"
INDEX_DIR="$STUDY_DIR/index-files"

FHIR_MATCHBOX_URL=http://localhost:8080/matchboxv3/fhir
FHIR_SERVER_URL=http://localhost:8081/fhir

find "$RESOURCES_DIR/fhir-structures" -type f | fpu-resource-uploader \
    --fhir-server "$FHIR_MATCHBOX_URL" \
    --resource-type StructureDefinition

# Upload FHIR resources
for TYPE in $(find "$RESOURCES_DIR/fhir-resources/" -mindepth 1 -maxdepth 1 -type d -exec basename {} \;); do
    find "$RESOURCES_DIR/fhir-resources/$TYPE" -type f | fpu-resource-uploader \
        --fhir-server "$FHIR_SERVER_URL" \
        --resource-type "$TYPE"
done

# Upload Mappings
find "$RESOURCES_DIR/fhir-mappings" -type f | fpu-mappings-uploader \
    --fhir-server "$FHIR_MATCHBOX_URL"

# Data cleaning
PYDEVD_DISABLE_FILE_VALIDATION=1 python -m jupyter nbconvert --to html \
    --execute "$STUDY_DIR/scripts/data_cleaning.ipynb" \
    --stdout > "$STUDY_DIR/data_cleaning.out.html"

# CSV to JSON
fpu-csv-to-json \
    --output-directory "$DATA_DIR/02-json" \
    --index-value "$(cat $INDEX_DIR/csv-to-json-index.json)" \
    --types-file "$STUDY_DIR/scripts/data_cleaning.types.json"

# FHIR conversion
fpu-conversion \
    --matchbox-server "$FHIR_MATCHBOX_URL" \
    --index-value "$(cat $INDEX_DIR/conversion-index.json)" \
    --output-directory "$DATA_DIR/03-bundles" \
    --executor-threads 20

# Send Bundles
for BUNDLE in $(ls $DATA_DIR/03-bundles/*ToBundle_*.json | sort -u); do
    fpu-bundle-sender \
        --fhir-server-url "$FHIR_SERVER_URL" \
        --executor-threads 4 \
        --files $BUNDLE
done