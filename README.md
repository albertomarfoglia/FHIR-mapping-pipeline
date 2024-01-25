# MOTU-to-FHIR Mapping Pipeline

## Overview

This repository provides a pipeline for transforming the MOTU dataset into the HL7 FHIR standard. The pipeline includes data cleaning, processing, and validation steps for accurate and standardized output.

## Project Structure

- **dataset**: Source MOTU dataset should be extracted here.
- **scripts**: Contains the `data_cleaning` notebook for initial preprocessing, removing invalid data.
- **test**: Includes the `validation-queries` notebook with 5 Pandas queries for validating the results against SPARQL queries on the final dataset.
- **docker-compose**: Configuration files for Docker deployment.

## Software Requirements

- [Docker](https://www.docker.com/): Containerization and deployment.
- [FHIR Pipeline Utils](https://gitlab.com/almahealthdb/fhir-pipeline-utils): Utilities for FHIR-specific operations.

## Running the Pipeline

1. Clone the repository: `git clone https://github.com/your-username/MOTU-to-FHIR-mapping-pipeline.git`
2. Navigate to the project: `cd MOTU-to-FHIR-mapping-pipeline`
3. Extract MOTU dataset into `dataset`.
4. Deploy containers and run the pipeline: `docker-compose up -d && bash main.sh`

