# AtmoSync Deployment and Demonstration Guide

## 1. Prerequisites

- Windows PowerShell
- Python virtual environments
- Docker Desktop
- Apache Kafka container
- Apache Superset container
- Snowflake account and configured authentication
- dbt Snowflake adapter and local dbt profile

## 2. Start Local Services

    docker start atmosync-kafka atmosync-superset
    docker ps

Wait until Superset is healthy.

## 3. Generate and Ingest Telemetry

Activate the Python environment containing the ingestion dependencies.

    python .\src\iot_simulator.py
    python .\src\kafka_to_snowflake.py

Enter the Snowflake private-key passphrase securely when requested.

## 4. Verify Kafka Consumer Lag

    docker exec atmosync-kafka /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server localhost:9092 --describe --group atmosync-snowflake-ingestion

After successful ingestion, the expected consumer lag is zero.

## 5. Execute dbt Analytics

Activate the Python environment containing dbt.

    $dbtPath = (Get-Command dbt -CommandType Application).Source

    powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\automation\run_dbt.ps1" -DbtExecutable $dbtPath

    $LASTEXITCODE

Expected successful exit code: 0.

## 6. Open Analytics Dashboard

    Start-Process "http://localhost:8088"

Open AtmoSync Micro-Climate Analytics.

Refresh the dashboard and verify telemetry, climate trends,
spoilage estimates, market opportunities, rerouting and alerts.

The dashboard export contains 13 charts, seven datasets,
eight sections and four interactive filters.

## 7. Scheduled Automation

Windows Task Scheduler is configured for a 30-minute interval.

The task action uses an explicit dbt executable path and project
working directory.

The task is kept disabled when not required to control costs.
Manual execution of the updated script has been verified.
Unattended recurring execution still requires verification.

## 8. Alert Monitoring

Local reports and build logs are stored under:

    %LOCALAPPDATA%\AtmoSync\logs

Slack integration is optional and requires a securely configured
ATMOSYNC_SLACK_WEBHOOK environment variable.

Actual Slack delivery has not been verified.

## 9. Final Verified Results

Validation date: December 6, 2026.

| Metric | Result |
|---|---|
| Historical price records | 12672 |
| Telemetry records | 90 |
| Simulated containers | 3 |
| Newly ingested telemetry | 15 |
| Kafka consumer lag | 0 |
| dbt models | 11 |
| dbt table models | 2 |
| dbt view models | 9 |
| Data tests passed | 17 |
| Controlled test scenarios | 23 |
| Successful build operations | 29 |
| Build duration | 15.32 seconds |
| Candidate routes | 18 |
| Recommended routes | 3 |
| Alternative routes | 15 |

## 10. Market Rerouting Results

All three containers were recommended to Keonjhar APMC, Odisha,
under the current demonstration assumptions.

| Container | Distance km | Travel hours | Safety margin hours |
|---|---|---|---|
| CONT-001 | 503.35 | 10.07 | 45.44 |
| CONT-002 | 770.07 | 15.40 | 54.60 |
| CONT-003 | 880.41 | 17.61 | 43.75 |

## 11. Operational Limitations

- IoT telemetry is simulated.
- Spoilage estimates are demonstration calculations.
- Distances are approximate straight-line distances.
- Historical prices are not live selling prices.
- Net profitability and transportation costs are not calculated.
- Continuous unattended ingestion is not implemented.
- Actual Slack delivery remains unverified.
- Recurring unattended scheduling requires verification.
- Query optimization uses regular dbt tables rather than native
  Snowflake materialized views or clustering.
- Snowflake connector compatibility warnings remain present.
- Live dashboard validation must be completed during demonstration.

## 12. Security

Never commit authentication secrets, private keys, passphrases,
webhook URLs or database connection credentials to GitHub.

## Conclusion

AtmoSync demonstrates a locally validated end-to-end data
engineering and analytics workflow integrating Kafka, Snowflake,
dbt and Apache Superset for micro-climate monitoring and
spoilage-aware agricultural market recommendations.
