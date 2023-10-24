#!/usr/env/bin sh

./resource_loader \                                                                                                    
    --source-directory ../resources/fhir \    
    --fhir-server http://localhost:8080

./mappings_loader \
    --source-directory ../resources/fhir \
    --fhir-server http://localhost:8080    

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
    --matchbox-server http://localhost:8080 \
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