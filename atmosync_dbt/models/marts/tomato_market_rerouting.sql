WITH latest_locations AS (
    SELECT
        CONTAINER_ID,
        LATITUDE,
        LONGITUDE
    FROM {{ ref('stg_container_telemetry') }}
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY CONTAINER_ID
        ORDER BY EVENT_TIMESTAMP DESC
    ) = 1
),

containers AS (
    SELECT
        S.*,
        L.LATITUDE AS CONTAINER_LATITUDE,
        L.LONGITUDE AS CONTAINER_LONGITUDE
    FROM {{ ref('tomato_time_to_spoilage') }} S
    LEFT JOIN latest_locations L
        ON S.CONTAINER_ID = L.CONTAINER_ID
),

markets AS (
    SELECT
        M.STATE,
        M.DISTRICT,
        M.MARKET,
        M.AVG_MODAL_PRICE,
        L.LATITUDE AS MARKET_LATITUDE,
        L.LONGITUDE AS MARKET_LONGITUDE,
        L.LOCATION_TYPE
    FROM {{ ref('market_locations') }} L
    JOIN {{ ref('market_arbitrage') }} M
        ON UPPER(TRIM(L.STATE)) = UPPER(TRIM(M.STATE))
        AND UPPER(TRIM(L.DISTRICT)) = UPPER(TRIM(M.DISTRICT))
        AND STARTSWITH(
            UPPER(TRIM(M.MARKET)),
            UPPER(TRIM(L.MARKET_PREFIX))
        )
    WHERE UPPER(TRIM(M.COMMODITY)) = 'TOMATO'
),

distances AS (
    SELECT
        C.*,
        M.*,
        HAVERSINE(
            C.CONTAINER_LATITUDE,
            C.CONTAINER_LONGITUDE,
            M.MARKET_LATITUDE,
            M.MARKET_LONGITUDE
        ) AS DEMO_DISTANCE_KM
    FROM containers C
    CROSS JOIN markets M
),

travel AS (
    SELECT
        *,
        50 AS DEMO_VEHICLE_SPEED_KMPH,
        2 AS DEMO_SAFETY_BUFFER_HOURS,
        DEMO_DISTANCE_KM / 50.0 AS DEMO_TRAVEL_HOURS
    FROM distances
),

feasibility AS (
    SELECT
        *,
        DEMO_TIME_TO_SPOILAGE_HOURS
            - DEMO_TRAVEL_HOURS
            - DEMO_SAFETY_BUFFER_HOURS
            AS DEMO_SAFETY_MARGIN_HOURS,

        CASE
            WHEN DEMO_TRAVEL_HOURS IS NULL
                OR DEMO_TIME_TO_SPOILAGE_HOURS IS NULL
                THEN 'UNKNOWN'
            WHEN DEMO_TRAVEL_HOURS + DEMO_SAFETY_BUFFER_HOURS
                < DEMO_TIME_TO_SPOILAGE_HOURS
                THEN 'FEASIBLE'
            ELSE 'INFEASIBLE'
        END AS DEMO_ROUTE_STATUS
    FROM travel
),

ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY CONTAINER_ID
            ORDER BY
                CASE
                    WHEN DEMO_ROUTE_STATUS = 'FEASIBLE'
                        THEN 0
                    ELSE 1
                END,
                AVG_MODAL_PRICE DESC NULLS LAST,
                DEMO_TRAVEL_HOURS ASC NULLS LAST,
                STATE,
                DISTRICT,
                MARKET
        ) AS MARKET_RANK
    FROM feasibility
)

SELECT
    *,
    CASE
        WHEN DEMO_ROUTE_STATUS = 'FEASIBLE'
            AND MARKET_RANK = 1
            THEN 'RECOMMENDED'
        WHEN DEMO_ROUTE_STATUS = 'FEASIBLE'
            THEN 'ALTERNATIVE'
        WHEN DEMO_ROUTE_STATUS = 'UNKNOWN'
            THEN 'INSUFFICIENT DATA'
        ELSE 'NOT RECOMMENDED'
    END AS DEMO_RECOMMENDATION
FROM ranked