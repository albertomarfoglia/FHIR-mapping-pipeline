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

def main():
  motu = renameMotuCSV(
    input_path='./input/motu_hospital_stay.csv',
    columns_mapping=headers_mapping[0],
    columns_types=columns_types[0]
  )
  motu.to_csv('./cleaned_input/motu_hospital_stay.csv', index=False)

  motu_json = dfToJson(motu)

  first = convert_nan_to_null(obj=motu_json[1])
  first["resourceType"] = "MotuHospitalStay"

  with open("motu.json", 'w') as json_file:
    json.dump(first, json_file, indent=2)

if __name__ == '__main__':
    main()
