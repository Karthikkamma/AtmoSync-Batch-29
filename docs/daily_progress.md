# AtmoSync Daily Progress

## Day 1

### Completed
- Created GitHub repository
- Added team members
- Created project folder structure
- Updated README

### Next Tasks
- Obtain the official dataset
- Inspect dataset columns
- Begin data cleaning
## 10 November 2026 – Daily Progress

**Project:** AtmoSync – Micro-Climate Arbitrage Analytics

### Work Completed
- Collected and inspected agricultural commodity price data.
- Cleaned and processed 12,672 records.
- Performed preliminary market price-difference analysis.
- Generated a visualization of the top 10 price differences.
- Checked dataset coverage using Python.
- Downloaded and validated an additional dataset.

### Findings
Both datasets contain records for only 10 November 2026. Historical data covering multiple dates is needed for further analysis.

### Next Steps
- Collect historical agricultural market price data.
- Integrate matching historical weather data.
## 11 November 2026 – Day 2 Progress

**Project:** AtmoSync – Micro-Climate Arbitrage Analytics

### Work Completed
- Documented the agricultural price dataset source and proposed historical weather dataset.
- Created the proposed data ingestion architecture.
- Developed `dataset_loader.py` to load and validate agricultural commodity price data.
- Validated 12,672 records covering 208 commodities and 1,301 markets.
- Developed `prepare_ingestion.py` to convert CSV records into JSONL format.
- Verified that the generated JSONL file contains 12,672 records.

### Findings
- All 12,672 records have valid dates.
- The available dataset covers only one date.
- JSONL records are prepared for future Kafka ingestion.

### Pending Work
- Obtain historical datasets covering multiple dates.
- Configure Kafka and Snowflake.
- Set up Apache Superset.

### Status
Python dataset ingestion preparation and validation completed. Kafka, Snowflake and Superset integration remain pending.


## Day 3 — November 12, 2026

### Objective
Set up Apache Kafka and demonstrate agricultural price data ingestion.

### Work Completed
- Installed WSL2 with Ubuntu 24.04.
- Installed and configured Docker Desktop.
- Created a Docker Compose configuration for Apache Kafka 3.9.1.
- Started the Kafka broker in Docker.
- Created the `atmosync-prices` Kafka topic.
- Installed the `kafka-python` library.
- Developed `src/kafka_producer.py` to publish JSONL records.
- Published 12,672 agricultural market price records to Kafka.
- Verified Kafka topic offsets and successfully consumed three JSON messages.

### Files Created
- `docker-compose.yml`
- `src/kafka_producer.py`

### Result
Successfully demonstrated a local Kafka ingestion pipeline using public agricultural commodity price data.

### Limitations and Next Steps
- The current dataset contains prices from one date, not historical time-series data.
- Container IoT sensor simulation and Snowflake ingestion are not yet implemented.
- Next: build the simulated container telemetry producer and connect the Kafka pipeline to Snowflake.


## Day 4 - November 13, 2026

### Task: IoT Container Telemetry Simulation

- Started the Apache Kafka broker using Docker Compose.
- Created a new Kafka topic named `atmosync-telemetry`.
- Developed `src/iot_simulator.py` using Python.
- Simulated temperature, humidity, and GPS readings for three refrigerated containers.
- Added timestamps and a `simulated` flag to distinguish synthetic data from real sensor measurements.
- Published 15 simulated IoT readings to Apache Kafka.
- Verified Kafka ingestion by consuming 3 messages successfully.

### Result

Successfully implemented and tested the simulated IoT telemetry producer for AtmoSync.

### Next Steps

- Integrate Kafka telemetry streams with Snowflake.
- Create raw telemetry tables for downstream analytics.


## December 3, 2026 - Automation and Final Pipeline Validation

### Objective

Complete analytics automation, optimize Snowflake queries, implement container alerts and validate the end-to-end data pipeline.

### Work Completed

- Implemented automated dbt execution using PowerShell.
- Configured Windows Task Scheduler with a 30-minute interval.
- Verified scheduled-task execution and local logging.
- Converted market arbitrage and state price spread models into dbt tables.
- Verified analytical results remained consistent after materialization.
- Performed preliminary Snowflake query performance comparisons.
- Developed the container_alerts dbt model.
- Added validation tests for alert status.
- Implemented a dbt macro to retrieve active container alerts.
- Developed Python-based local alert reporting.
- Added optional Slack webhook delivery and duplicate notification suppression.
- Published 15 fresh simulated IoT readings through Kafka.
- Successfully ingested the new telemetry into Snowflake.
- Increased total telemetry records from 60 to 75.
- Verified all three containers contain 25 records each.
- Successfully completed all 26 dbt build operations.
- Verified that stale telemetry alerts cleared after fresh ingestion.
- Detected a high spoilage risk alert for CONT-003.
- Added the Container Health and Alert Monitoring chart in Superset.
- Verified the Container ID filter on the new chart.

### Preliminary Performance Results

- Market arbitrage query scanned bytes reduced from 317952 to 230400.
- State price spread query scanned bytes reduced from 317952 to 1536.
- These measurements are preliminary and may be influenced by caching and execution conditions.

### Final Validation Results

- dbt models: 11
- Data tests passed: 14
- Seed operations: 1
- Total successful operations: 26
- Latest verified build duration: 9.82 seconds
- Dashboard charts: 13
- Dashboard datasets: 7
- Telemetry records: 75

### Limitations

Actual Slack delivery, unattended recurring execution and continuous Kafka ingestion require further validation. Spoilage and rerouting calculations remain demonstration estimates.

### Result

Successfully demonstrated the local AtmoSync pipeline from simulated IoT telemetry through Kafka, Snowflake, dbt, Superset and automated local alert reporting.

## December 5, 2026 - Automation Reliability and Scenario Validation

### Completed Work
- Removed machine-specific dbt executable dependencies from automation scripts.
- Added configurable executable discovery using ATMOSYNC_DBT_EXE and PATH.
- Verified Kafka consumer offsets: current 75, latest 75, lag 0.
- Created four reusable dbt business logic macros.
- Added six spoilage estimation scenarios.
- Added six market rerouting scenarios.
- Added eleven container alert scenarios.
- Integrated reusable macros into three existing analytics models.
- Validated boundary conditions, missing data and alert priority.
- Successfully executed the complete dbt automation workflow.

### Validation Results
- dbt models: 11
- Data validation tests: 17
- Seed files: 1
- Controlled scenarios: 23
- Successful build operations: 29 out of 29
- Build execution time: 13.12 seconds
- Failed operations: 0
- Automation exit code: 0
- Kafka consumer lag: 0

### Limitations
- Spoilage estimates remain demonstration formulas.
- Synthetic scenarios do not modify original telemetry records.
- Kafka ingestion is not continuously running.
- Scheduled automation remains disabled.
- Slack delivery has not been verified.

## December 6, 2026 - Final Integration and Deployment Documentation

- Generated 15 fresh simulated IoT telemetry records.
- Successfully ingested all 15 records into Snowflake.
- Verified 90 total telemetry records, with 30 per container.
- Confirmed Kafka offsets of 90 and zero consumer lag.
- Validated fresh container health and alert classification.
- Identified one high-spoilage-risk container and two normal alerts.
- Verified 18 candidate routes and three recommended markets.
- Added explicit dbt executable parameter support.
- Updated the Windows Task Scheduler action.
- Completed all 29 dbt build operations with zero build errors.
- Passed all 17 data validation tests.
- Recorded a successful build duration of 15.32 seconds.
- Verified manual automation execution with exit code 0.
- Updated README statistics and created the deployment guide.

Live dashboard verification, unattended recurring execution
and actual Slack delivery remain unverified.
