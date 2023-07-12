from flask import Flask, request, jsonify

app = Flask(__name__)

def convert_flat_to_nested(json_data):
    nested_data = {}
    for key, value in json_data.items():
        parts = key.split('.')
        current = nested_data
        for part in parts[:-1]:
            if part not in current:
                current[part] = {}
            current = current[part]
        current[parts[-1]] = value
    return nested_data

@app.route('/convert', methods=['POST'])
def convert():
    try:
        json_data = request.get_json()
        nested_data = convert_flat_to_nested(json_data)
        return jsonify(nested_data), 200
    except Exception as e:
        return jsonify({'error': str(e)}), 400

if __name__ == '__main__':
    app.run()
