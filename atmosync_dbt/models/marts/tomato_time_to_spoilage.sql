WITH spoilage AS (
    SELECT *
    FROM {{ ref('tomato_spoilage_risk') }}
),

estimated AS (
    SELECT
        CONTAINER_ID,
        EVENT_TIMESTAMP,
        TEMPERATURE_C,
        HUMIDITY_PERCENT,
        IS_SIMULATED,
        DEMO_SPOILAGE_RISK_SCORE,
        DEMO_SPOILAGE_RISK,
        72 AS DEMO_BASELINE_SHELF_LIFE_HOURS,

        ROUND(
            GREATEST(
                0,
                72 * (1 - DEMO_SPOILAGE_RISK_SCORE / 100.0)
            ),
            2
        ) AS DEMO_TIME_TO_SPOILAGE_HOURS

    FROM spoilage
)

SELECT
    *,
    CASE
        WHEN DEMO_TIME_TO_SPOILAGE_HOURS IS NULL
            THEN 'UNKNOWN'
        WHEN DEMO_TIME_TO_SPOILAGE_HOURS <= 12
            THEN 'CRITICAL'
        WHEN DEMO_TIME_TO_SPOILAGE_HOURS <= 24
            THEN 'HIGH'
        WHEN DEMO_TIME_TO_SPOILAGE_HOURS <= 48
            THEN 'MEDIUM'
        ELSE 'LOW'
    END AS DEMO_URGENCY_STATUS

FROM estimated
