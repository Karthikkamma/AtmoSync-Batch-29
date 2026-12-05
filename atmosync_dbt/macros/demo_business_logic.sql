{% macro demo_shelf_life(score) %}
ROUND(GREATEST(0, 72 * (1 - {{ score }} / 100.0)), 2)
{% endmacro %}


{% macro demo_urgency(hours) %}
CASE
    WHEN {{ hours }} IS NULL THEN 'UNKNOWN'
    WHEN {{ hours }} <= 12 THEN 'CRITICAL'
    WHEN {{ hours }} <= 24 THEN 'HIGH'
    WHEN {{ hours }} <= 48 THEN 'MEDIUM'
    ELSE 'LOW'
END
{% endmacro %}


{% macro demo_route_status(travel, shelf, buffer) %}
CASE
    WHEN {{ travel }} IS NULL
        OR {{ shelf }} IS NULL
        OR {{ buffer }} IS NULL
        THEN 'UNKNOWN'
    WHEN {{ travel }} + {{ buffer }} < {{ shelf }}
        THEN 'FEASIBLE'
    ELSE 'INFEASIBLE'
END
{% endmacro %}


{% macro demo_alert_status(age, shelf, risk, routes) %}
CASE
    WHEN {{ age }} IS NULL
        THEN 'MISSING TELEMETRY TIMESTAMP'
    WHEN {{ age }} < 0
        THEN 'INVALID TELEMETRY TIMESTAMP'
    WHEN {{ age }} > 60
        THEN 'STALE TELEMETRY'
    WHEN {{ shelf }} IS NULL
        THEN 'INSUFFICIENT DATA'
    WHEN {{ shelf }} <= 12
        THEN 'CRITICAL SPOILAGE'
    WHEN {{ risk }} = 'HIGH'
        THEN 'HIGH SPOILAGE RISK'
    WHEN COALESCE({{ routes }}, 0) = 0
        THEN 'NO FEASIBLE ROUTE'
    ELSE 'NORMAL'
END
{% endmacro %}