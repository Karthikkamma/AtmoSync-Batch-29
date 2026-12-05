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

        {{ demo_shelf_life(
            'DEMO_SPOILAGE_RISK_SCORE'
        ) }} AS DEMO_TIME_TO_SPOILAGE_HOURS

    FROM spoilage
)

SELECT
    *,
    {{ demo_urgency(
        'DEMO_TIME_TO_SPOILAGE_HOURS'
    ) }} AS DEMO_URGENCY_STATUS

FROM estimated