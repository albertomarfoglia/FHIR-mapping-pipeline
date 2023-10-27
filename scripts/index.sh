#!/usr/env/bin sh

find resources/fhir/StructureDefinition -type f | ./resource_loader \
    --fhir-server http://localhost:8080/matchboxv3/fhir \
    --resource-type StructureDefinition

find resources/mappings -type f | ./mappings_loader \
    --fhir-server http://localhost:8080/matchboxv3/fhir

./preprocessing \
    --output-directory output \
    --index-value '''
[
    { "name": "hospital_stay", "file_path": "dataset/HospitalStay.csv", "resourceType": "MotuHospitalStay" },
    { "name": "knee", "file_path": "dataset/Knee.csv", "resourceType": "MotuKnee" },
    { "name": "patient", "file_path": "dataset/Patient.csv", "resourceType": "MotuPatient" },
    { "name": "fall", "file_path": "dataset/Fall.csv", "resourceType": "MotuFall" },
    { "name": "drug", "file_path": "dataset/DrugHospitalStay.csv", "resourceType": "MotuDrug" }
]''' \
    --types-file preprocessing.types.json \
    --rename-file preprocessing.rename.json

./conversion \
    --matchbox-server http://localhost:8080/matchboxv3/fhir \
    --index-value '''
[ 
    { "filename": "output/hospital_stay.json", "map": "MotuHospitalStayToBundle" },
    { "filename": "output/knee.json", "map": "MotuKneeToBundle" },
    { "filename": "output/fall.json", "map": "MotuFallToBundle" }, 
    { "filename": "output/patient.json", "map": "MotuPatientToBundle" },
    { "filename": "output/drug.json", "map": "MotuDrugToBundle" }
]''' \
    --output-directory bundles \
    --executor-threads 10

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

find bundles -type f | ./upload \
    --fhir-server-url https://localhost:9443/fhir-server/api/v4/ \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 10

./upload \
    --fhir-server-url https://localhost:9443/fhir-server/api/v4/ \
    --fhir-server-username fhiruser \
    --fhir-server-password password \
    --executor-threads 10 \
    --files bundles/Bundle{0,1,2,3}.json