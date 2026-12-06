WITH routes AS (
    SELECT *
    FROM {{ ref('tomato_market_rerouting') }}
),

validation AS (
    SELECT
        CONTAINER_ID
    FROM routes
    GROUP BY CONTAINER_ID
    HAVING
        COUNT_IF(DEMO_RECOMMENDATION = 'RECOMMENDED')
        <> CASE
            WHEN COUNT_IF(DEMO_ROUTE_STATUS = 'FEASIBLE') > 0
            THEN 1
            ELSE 0
        END
)

SELECT CONTAINER_ID
FROM validation

UNION ALL

SELECT CONTAINER_ID
FROM routes
WHERE
    DEMO_DISTANCE_KM < 0
    OR DEMO_TRAVEL_HOURS < 0
    OR (
        DEMO_RECOMMENDATION = 'RECOMMENDED'
        AND (
            DEMO_ROUTE_STATUS IS DISTINCT FROM 'FEASIBLE'
            OR DEMO_SAFETY_MARGIN_HOURS IS NULL
            OR DEMO_SAFETY_MARGIN_HOURS <= 0
            OR MARKET_RANK IS DISTINCT FROM 1
        )
    )