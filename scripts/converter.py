#!/usr/bin/env python3

import os
import pandas as pd
import json
from headers_mapping import headers_mapping
from columns_types import columns_types

def renameMotuCSV(input_path, columns_mapping, columns_types):
  try:
      df = pd.read_csv(filepath_or_buffer=input_path, sep=",", encoding='latin1', dtype=columns_types)
      df.rename(columns=columns_mapping, inplace=True)
      return df
  except FileNotFoundError:
      print(f"File '{input_path}' not found.")
  except Exception as e:
      print(f"An error occurred: {str(e)}")

def dfToJson(df):
  # Convert the subset DataFrame to a JSON object
  json_objects = []

  for _, row in df.iterrows():
    json_obj = {}
    for column, value in row.items():
      keys = column.split('.')
      current = json_obj
      for key in keys[:-1]:
          current = current.setdefault(key, {})
      current[keys[-1]] = value
    json_objects.append(json_obj)

  return json_objects

def convert_nan_to_null(obj):
  if isinstance(obj, list):
    return [convert_nan_to_null(item) for item in obj]
  elif isinstance(obj, dict):
    return {key: convert_nan_to_null(value) if not pd.isna(value) else None for key, value in obj.items()}
  else:
    return obj
  
def convert_dataset(entry, output_directory = ""):
  print(f"Converting {entry['name']}...")
  
  dataset = renameMotuCSV(
      input_path=os.path.join("dataset", entry['filename']),
      columns_mapping=headers_mapping[entry['name']], 
      columns_types=columns_types[entry['name']])
  dataset_json = dfToJson(dataset)

  for i in range(len(dataset_json)):
    dataset_json[i] = convert_nan_to_null(dataset_json[i])
    dataset_json[i]['resourceType'] = entry['resourceType']

  output_filename = f'{entry["name"]}.json'
  print(f"Writing {output_filename}... ", end="")
  if not os.path.exists(output_directory):
     os.mkdir(output_directory)
  with open(os.path.join(output_directory, output_filename), 'w') as json_file:
    json.dump(dataset_json, json_file, indent=2)
  print(f"Done")


def main():
  index = [
    { 'name': 'hospital_stay', 'filename': 'HospitalStay.csv', 'resourceType': 'MotuHospitalStay' },
    { 'name': 'knee', 'filename': 'Knee.csv', 'resourceType': 'MotuKnee' },
    { 'name': 'patient', 'filename': 'Patient.csv', 'resourceType': 'MotuPatient' },
    { 'name': 'fall', 'filename': 'Fall.csv', 'resourceType': 'MotuFall' },
    { 'name': 'drug', 'filename': 'DrugHospitalStay.csv', 'resourceType': 'MotuDrug' },
  ]
  for entry in index:
    convert_dataset(entry, output_directory="output")

if __name__ == '__main__':
    main()
