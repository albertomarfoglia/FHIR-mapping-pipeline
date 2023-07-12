# Preprocessing Service

The Preprocessing Service is a Flask application that provides functionality to convert flat JSON files to a nested structure. It exposes an HTTP endpoint to accept JSON data and convert it to the desired nested format.

## Functionality

The service accepts a flat JSON file and converts it to a nested structure. It takes JSON data with keys following the format `parent.child`, where `parent` represents the parent object and `child` represents a property of the parent object.

## How to Run

To run the Preprocessing Service locally, follow these steps:

1. Clone the repository:

   ```bash
   git clone <root-repository>
   ```
2. Navigate to the project directory:

   ```bash
   cd <root-repository>/preprocessing
   ```

3. Install the required dependencies using poetry:

   ```bash
   poetry install
   ```
4. Start the Flask development application:
   
   ```bash
   poetry run python src/main.py
   ```

The application will start running on `http://localhost:5000`.

## Example Conversion

You can use the following example to test the Preprocessing Service and observe its functionality (as shown in `example.http`):

**Request**

```http
POST http://localhost:5000/convert HTTP/1.1
Content-Type: application/json

{
  "barthelAdmission.date": "01-01-1990",
  "barthelAdmission.x": 1,
  "barthelAdmission.y": 2,
  "barthelRelease.date": "01-01-2000",
  "barthelRelease.x": 3,
  "barthelRelease.y": 5,
  "some.other.deeper.nested.structure": 5
}
```

**Response**
```json
{
  "barthelAdmission": {
    "date": "01-01-1990",
    "x": 1,
    "y": 2
  },
  "barthelRelease": {
    "date": "01-01-2000",
    "x": 3,
    "y": 5
  },
  "some": {
    "other": {
      "deeper": {
        "nested": {
          "structure": 5
        }
      }
    }
  }
}
```
