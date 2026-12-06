WITH scenarios AS (
    SELECT
        COLUMN1 AS SCENARIO,
        COLUMN2 AS TRAVEL_HOURS,
        COLUMN3 AS SHELF_HOURS,
        COLUMN4 AS BUFFER_HOURS,
        COLUMN5 AS EXPECTED_STATUS
    FROM VALUES
        ('SAFE ROUTE', 5, 24, 2, 'FEASIBLE'),
        ('LONG ROUTE', 30, 24, 2, 'INFEASIBLE'),
        ('EXACT BOUNDARY', 10, 12, 2, 'INFEASIBLE'),
        ('CRITICAL SHELF LIFE', 5, 4, 2, 'INFEASIBLE'),
        ('MISSING DISTANCE', NULL, 24, 2, 'UNKNOWN'),
        ('MISSING SHELF LIFE', 5, NULL, 2, 'UNKNOWN')
),

validated AS (
    SELECT *,
        {{ demo_route_status(
            'TRAVEL_HOURS',
            'SHELF_HOURS',
            'BUFFER_HOURS'
        ) }} AS ACTUAL_STATUS
    FROM scenarios
)

SELECT *
FROM validated
WHERE ACTUAL_STATUS IS DISTINCT FROM EXPECTED_STATUS