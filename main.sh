#!/usr/bin/env sh

# Make the current script exit on first error
set -e

find resources/fhir/StructureDefinition -type f | fpu-resource-uploader \
    --fhir-server http://localhost:8080/matchboxv3/fhir \
    --resource-type StructureDefinition

find resources/fhir/Questionnaire -type f | fpu-resource-uploader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type Questionnaire

find resources/fhir/CodeSystem -type f | fpu-resource-uploader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type CodeSystem

find resources/fhir/ValueSet -type f | fpu-resource-uploader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type ValueSet

find resources/fhir/Organization -type f | fpu-resource-uploader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type Organization

find resources/mappings -type f | fpu-mappings-uploader \
    --fhir-server http://localhost:8080/matchboxv3/fhir

PYDEVD_DISABLE_FILE_VALIDATION=1 python -m jupyter nbconvert --to html \
    --execute ./scripts/data_cleaning.ipynb \
    --stdout > data_cleaning.out.html

fpu-csv-to-json \
    --output-directory 02-json-dataset \
    --index-value '''
[
    { "name": "knee", "file_path": "01-clean-dataset/knee.clean.csv", "resourceType": "MotuKnee" },
    { "name": "patient", "file_path": "01-clean-dataset/patient.clean.csv", "resourceType": "MotuPatient" },
    { "name": "hospital_stay", "file_path": "01-clean-dataset/hospital_stay.clean.csv", "resourceType": "MotuHospitalStay" },
    { "name": "fall", "file_path": "01-clean-dataset/fall.clean.csv", "resourceType": "MotuFall" },
    { "name": "drug", "file_path": "01-clean-dataset/drug.clean.csv", "resourceType": "MotuDrug" }
]''' \
    --types-file ./scripts/data_cleaning.types.json

fpu-conversion \
    --matchbox-server http://localhost:8080/matchboxv3/fhir \
    --index-value '''
[ 
    { "filename": "02-json-dataset/patient.json", "map": "MotuPatientToBundle" },
    { "filename": "02-json-dataset/knee.json", "map": "MotuKneeToBundle" },
    { "filename": "02-json-dataset/hospital_stay.json", "map": "MotuHospitalStayToBundle" },
    { "filename": "02-json-dataset/fall.json", "map": "MotuFallToBundle" }, 
    { "filename": "02-json-dataset/drug.json", "map": "MotuDrugToBundle" }
]''' \
    --output-directory 03-bundles \
    --executor-threads 20

# Standard input can be used to pass file list, so that it can be further
# manipulated like:
#
#   find 03-bundles -type f -regextype egrep -regex '03-bundles/Bundle[0-9]?[0-9]\.json' | fpu-bundle-sender
#
# to select only the bundles from 0 to 99.
# We could go even further:
#
#   for i in $(seq 20 50); do
#       echo "Bundle$i.json"
#   done | fpu-bundle-sender
#
# Or you can pass the `--files` argument followed by the files.

# find 03-bundles -type f | fpu-bundle-sender \
#     --fhir-server-url http://localhost:8081/fhir \
#     --executor-threads 16

fpu-bundle-sender \
    --fhir-server-url http://localhost:8081/fhir \
    --executor-threads 20 \
    --files 03-bundles/MotuPatientToBundle_*.json

fpu-bundle-sender \
    --fhir-server-url http://localhost:8081/fhir \
    --executor-threads 20 \
    --files 03-bundles/MotuKneeToBundle_*.json

fpu-bundle-sender \
    --fhir-server-url http://localhost:8081/fhir \
    --executor-threads 20 \
    --files 03-bundles/MotuHospitalStayToBundle_*.json

fpu-bundle-sender \
    --fhir-server-url http://localhost:8081/fhir \
    --executor-threads 20 \
    --files 03-bundles/MotuFallToBundle_*.json

fpu-bundle-sender \
    --fhir-server-url http://localhost:8081/fhir \
    --executor-threads 20 \
    --files 03-bundles/MotuDrugToBundle_*.json
