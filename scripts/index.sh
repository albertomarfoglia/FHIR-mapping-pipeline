#!/usr/env/bin sh

find ../resources/fhir/StructureDefinition -type f | ./resource_loader \
    --fhir-server http://localhost:8080/matchboxv3/fhir \
    --resource-type StructureDefinition

find ../resources/fhir/Questionnaire -type f | ./resource_loader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type Questionnaire

find ../resources/fhir/CodeSystem -type f | ./resource_loader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type CodeSystem

find ../resources/fhir/ValueSet -type f | ./resource_loader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type ValueSet

find ../resources/fhir/Organization -type f | ./resource_loader \
    --fhir-server http://localhost:8081/fhir \
    --resource-type Organization

find ../resources/mappings -type f | ./mappings_loader \
    --fhir-server http://localhost:8080/matchboxv3/fhir

./preprocessing \
    --output-directory output \
    --index-value '''
[
    { "name": "knee", "file_path": "dataset/knee.clean.csv", "resourceType": "MotuKnee" },
    { "name": "patient", "file_path": "dataset/patient.clean.csv", "resourceType": "MotuPatient" },
    { "name": "hospital_stay", "file_path": "dataset/hospital_stay.clean.csv", "resourceType": "MotuHospitalStay" },
    { "name": "fall", "file_path": "dataset/fall.clean.csv", "resourceType": "MotuFall" },
    { "name": "drug", "file_path": "dataset/drug.clean.csv", "resourceType": "MotuDrug" }
]''' \
    --types-file data_cleaning.types.json

./conversion \
    --matchbox-server http://localhost:8080/matchboxv3/fhir \
    --index-value '''
[ 
    { "filename": "output/patient.json", "map": "MotuPatientToBundle" },
    { "filename": "output/knee.json", "map": "MotuKneeToBundle" },
    { "filename": "output/hospital_stay.json", "map": "MotuHospitalStayToBundle" },
    { "filename": "output/fall.json", "map": "MotuFallToBundle" }, 
    { "filename": "output/drug.json", "map": "MotuDrugToBundle" }
]''' \
    --output-directory bundles \
    --executor-threads 20

# Standard input can be used to pass file list, so that it can be further
# manipulated like:
#
#   find bundles -type f -regextype egrep -regex 'bundles/Bundle[0-9]?[0-9]\.json' | ./upload
#
# to select only the bundles from 0 to 99.
# We could go even further:
#
#   for i in $(seq 20 50); do
#       echo "Bundle$i.json"
#   done | ./upload
#
# Or you can pass the `--files` argument followed by the files.

# find bundles -type f | ./upload \
#     --fhir-server-url http://localhost:8081/fhir \
#     --fhir-server-username fhiruser \
#     --fhir-server-password password \
#     --executor-threads 16

./upload \
    --fhir-server-url http://localhost:8081/fhir \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 20 \
    --files bundles/MotuPatientToBundle_*.json

./upload \
    --fhir-server-url http://localhost:8081/fhir \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 20 \
    --files bundles/MotuKneeToBundle_*.json

./upload \
    --fhir-server-url http://localhost:8081/fhir \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 20 \
    --files bundles/MotuHospitalStayToBundle_*.json

./upload \
    --fhir-server-url http://localhost:8081/fhir \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 20 \
    --files bundles/MotuFallToBundle_*.json

./upload \
    --fhir-server-url http://localhost:8081/fhir \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 20 \
    --files bundles/MotuDrugToBundle_*.json
