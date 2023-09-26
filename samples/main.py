import pandas as pd
import json
from header_mapping import header_mapping
from columns_types import columns_types

def renameMotuCSV(input_path):
  try:
      df = pd.read_csv(filepath_or_buffer=input_path, sep=",", encoding='latin1', dtype=columns_types)
      df.rename(columns=header_mapping, inplace=True)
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

def main():
  motu = renameMotuCSV(input_path='HospitalStay-old.csv')
  motu.to_csv('HospitalStay.csv', index=False)

  motu_json = dfToJson(motu)

  first = convert_nan_to_null(obj=motu_json[3])
  first["resourceType"] = "MotuHospitalStay"

  with open("motu.json", 'w') as json_file:
    json.dump(first, json_file, indent=2)

if __name__ == '__main__':
    main()
