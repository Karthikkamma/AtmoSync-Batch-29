{{ config(materialized='view') }}

WITH container_status AS (
    SELECT
        CONTAINER_ID,
        EVENT_TIMESTAMP,
        TEMPERATURE_C,
        HUMIDITY_PERCENT,
        DEMO_SPOILAGE_RISK_SCORE,
        DEMO_SPOILAGE_RISK,
        DEMO_TIME_TO_SPOILAGE_HOURS,
        DEMO_URGENCY_STATUS,
        DATEDIFF(
            'minute',
            EVENT_TIMESTAMP,
            CURRENT_TIMESTAMP()
        ) AS TELEMETRY_AGE_MINUTES
    FROM {{ ref('tomato_time_to_spoilage') }}
),

route_status AS (
    SELECT
        CONTAINER_ID,
        COUNT_IF(
            DEMO_ROUTE_STATUS = 'FEASIBLE'
        ) AS FEASIBLE_ROUTES
    FROM {{ ref('tomato_market_rerouting') }}
    GROUP BY CONTAINER_ID
)

SELECT
    C.*,
    COALESCE(R.FEASIBLE_ROUTES, 0) AS FEASIBLE_ROUTES,

    {{ demo_alert_status(
        'C.TELEMETRY_AGE_MINUTES',
        'C.DEMO_TIME_TO_SPOILAGE_HOURS',
        'C.DEMO_SPOILAGE_RISK',
        'R.FEASIBLE_ROUTES'
    ) }} AS ALERT_STATUS

FROM container_status C
LEFT JOIN route_status R
    ON C.CONTAINER_ID = R.CONTAINER_ID