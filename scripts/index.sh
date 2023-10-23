#!/usr/env/bin sh

./resource_loader \
    --source-directory resources/fhir \
    --fhir-server https://localhost:9443/

./mappings_loader \
    --source-directory resources/fhir \
    --fhir-server https://localhost:9443/

./preprocessing \
    --output-directory output \
    # --index-file preprocessing.index.json \
    --index-value '''
[
    { "name": "hospital_stay", "file_path": "HospitalStay.csv", "resourceType": "MotuHospitalStay" },
    { "name": "knee", "file_path": "Knee.csv", "resourceType": "MotuKnee" },
    { "name": "patient", "file_path": "Patient.csv", "resourceType": "MotuPatient" },
    { "name": "fall", "file_path": "Fall.csv", "resourceType": "MotuFall" },
    { "name": "drug", "file_path": "DrugHospitalStay.csv", "resourceType": "MotuDrug" }
]''' \
    --types-file preprocessing.types.json \
    --rename-file preprocessing.rename.json

./conversion \
    --matchbox-server https://localhost:9443/ \
    # --index-file conversion.index.json \
    --index-value '''
[ 
    { "filename": "hospital_stay.json", "map": "MotuHospitalStayToBundle" },
    { "filename": "knee.json", "map": "MotuKneeToBundle" },
    { "filename": "fall.json", "map": "MotuFallToBundle" }, 
    { "filename": "patient.json", "map": "MotuPatientToBundle" },
    { "filename": "drug.json", "map": "MotuDrugToBundle" }
]""" \
    --output-directory bundles \
    --executor-threads 10