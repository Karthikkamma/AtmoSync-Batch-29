WITH scenarios AS (
    SELECT
        COLUMN1 AS SCENARIO,
        COLUMN2 AS RISK_SCORE,
        COLUMN3 AS EXPECTED_HOURS,
        COLUMN4 AS EXPECTED_URGENCY
    FROM VALUES
        ('NORMAL', 0, 72, 'LOW'),
        ('MODERATE', 50, 36, 'MEDIUM'),
        ('HIGH', 75, 18, 'HIGH'),
        ('CRITICAL', 90, 7.2, 'CRITICAL'),
        ('COMPLETE SPOILAGE', 100, 0, 'CRITICAL'),
        ('MISSING DATA', NULL, NULL, 'UNKNOWN')
),

calculated AS (
    SELECT *,
        {{ demo_shelf_life('RISK_SCORE') }} AS ACTUAL_HOURS
    FROM scenarios
),

validated AS (
    SELECT *,
        {{ demo_urgency('ACTUAL_HOURS') }} AS ACTUAL_URGENCY
    FROM calculated
)

SELECT *
FROM validated
WHERE ACTUAL_HOURS IS DISTINCT FROM EXPECTED_HOURS
   OR ACTUAL_URGENCY IS DISTINCT FROM EXPECTED_URGENCY