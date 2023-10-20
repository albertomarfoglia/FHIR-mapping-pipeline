#!/usr/bin/env python3

import os
import requests
import pandas as pd
import json

def send_row_to_matchbox(host, map, payload):
    url = f"{host}/matchboxv3/fhir/StructureMap/$transform?source=http://ahdbservices.it/fhir/StructureMap/{map}"
    headers = {
        "Accept": "application/fhir+json;fhirVersion=4.0",
        "Content-Type": "application/fhir+json;fhirVersion=4.0"
    }

    # Send the POST request
    response = requests.post(url,  headers=headers, json=payload)

    # Check the response
    if response.status_code == 200:
        print(f"[{map}] Request was successful.")
        return response.text
    else:
        print(f"Request failed with status code {response.status_code}.")

def main():
    index = [
      { 'filename': 'hospital_stay.json', 'map': 'MotuHospitalStayToBundle' },
      { 'filename': 'knee.json', 'map': 'MotuKneeToBundle' },
      { 'filename': 'fall.json', 'map': 'MotuFallToBundle' },
      { 'filename': 'patient.json', 'map': 'MotuPatientToBundle' },
      { 'filename': 'drug.json', 'map': 'MotuDrugToBundle' },
    ]

    output_directory = "bundles"
    if not os.path.exists(output_directory):
        os.mkdir(output_directory)

    c = 0
    for entry in index:
      with open(os.path.join("output", entry['filename']), "r") as file:
        data = json.load(file)

        for item in data[:1]:
          bundle = send_row_to_matchbox(host="http://localhost:8080", map=entry["map"], payload=item)
          with open(os.path.join(output_directory, f"Bundle_{c}.json"), 'w') as json_file:
            json_file.write(bundle)
            # json.dump(bundle, json_file, indent=2)  
          c += 1


    

if __name__ == '__main__':
    main()
