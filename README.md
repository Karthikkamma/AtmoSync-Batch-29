# AtmoSync - Micro-Climate Arbitrage Analytics

## About the Project

AtmoSync is a data engineering and analytics platform for monitoring refrigerated container conditions, identifying spoilage risks and evaluating agricultural market opportunities.

## Technology Stack

- Python - Data processing and IoT simulation
- Apache Kafka - Streaming data ingestion
- Snowflake - Cloud data warehouse
- dbt - Data transformation and validation
- Apache Superset - Interactive analytics dashboard
- Docker - Local service deployment
- Windows Task Scheduler - Scheduled analytics execution
- Slack Webhook - Optional alert delivery

## System Architecture

IoT Simulator -> Apache Kafka -> Snowflake -> dbt -> Superset

Historical agricultural prices are integrated with simulated container telemetry to evaluate market opportunities and spoilage-aware rerouting.

## Implemented Features

- Agricultural price data ingestion and preprocessing
- Simulated temperature, humidity and GPS telemetry
- Container climate and exposure analytics
- Demonstration spoilage risk estimation
- Estimated time-to-spoilage calculation
- Historical tomato market price analysis
- State-level market price spread analysis
- Distance-based market rerouting recommendations
- Container health and telemetry freshness monitoring
- Automated dbt builds and local alert reporting
- Optional Slack notification integration
- Snowflake query optimization using dbt table materialization
- Interactive dashboard filters

## Verified Results - December 6, 2026

| Component | Result |
|---|---|
| Agricultural price records | 12,672 |
| Container telemetry records | 90 |
| Simulated containers | 3 |
| dbt models | 11 |
| dbt validation tests | 17 |
| Market location seeds | 1 |
| Total successful dbt operations | 29 |
| Superset charts | 13 |
| Superset datasets | 7 |
| Dashboard sections | 8 |
| Dashboard filters | 4 |
| Latest verified dbt build duration | 15.32 seconds |

## Automation

The automation/run_dbt.ps1 script executes the dbt build and subsequently runs automation/send_alerts.py.

Windows Task Scheduler has been configured for execution every 30 minutes. Manual scheduled-task execution was successfully verified.

Local execution logs are stored under LOCALAPPDATA/AtmoSync/logs.

Slack notifications require the ATMOSYNC_SLACK_WEBHOOK environment variable. Credentials must never be committed to GitHub.

## Limitations

- Container telemetry is simulated.
- Spoilage estimates use demonstration thresholds and are not scientifically validated.
- Market distances use approximate locations and straight-line calculations.
- Historical market prices are not live selling prices.
- Transportation costs and net profitability are not included.
- Continuous unattended Kafka ingestion is not yet implemented.
- Actual Slack delivery has not been tested.
- Recurring unattended execution requires further verification.
- Query optimization uses regular materialized dbt tables, not native Snowflake materialized views or clustering.

## Project Status

The local end-to-end analytics pipeline has been successfully tested with fresh simulated telemetry. Final deployment and production-level validation remain future work.

## Team Members
1. Venkata Karthik
2. Aditya Singh
3. Abhishek
4. Fourth team member

## Automation Portability and Scenario Testing

The automation scripts support configurable dbt executable discovery.

Activate the dbt Python environment or configure ATMOSYNC_DBT_EXE
with the absolute path to the dbt executable.

Run the complete workflow from the project root:

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\automation\run_dbt.ps1"

The project includes four reusable business logic macros and
23 controlled scenarios covering spoilage estimation, market
rerouting feasibility, missing data and container alert priorities.

Latest validation on December 6, 2026:
- 11 dbt models
- 17 passing data tests
- 1 seed file
- 29 successful build operations
- Zero Kafka consumer lag at the time of verification

Unattended scheduled execution requires a persistent executable
configuration and appropriate Snowflake credentials.
The local scheduled task is currently disabled.

## Final Integration Validation - December 6, 2026

- Generated and ingested 15 fresh simulated IoT telemetry records.
- Verified 90 telemetry records across three containers.
- Confirmed zero Kafka consumer lag after ingestion.
- Successfully completed all 29 dbt build operations.
- Passed all 17 data validation tests.
- Evaluated 18 candidate market routes.
- Identified three recommended routes and 15 alternatives.
- Verified fresh telemetry and container alert classification.
- Added an explicit DbtExecutable parameter for scheduled execution.
- Updated Windows Task Scheduler action and working directory.
- Verified manual automation execution with exit code 0.

The scheduled task is intended to remain disabled when not needed
to avoid unnecessary Snowflake credit consumption.

See docs/deployment_guide.md for setup, execution, validation
and operational limitations.
