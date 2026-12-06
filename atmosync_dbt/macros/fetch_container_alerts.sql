{% macro fetch_container_alerts() %}

    {% set query %}
        SELECT
            CONTAINER_ID,
            ALERT_STATUS,
            TELEMETRY_AGE_MINUTES
        FROM {{ ref('container_alerts') }}
        WHERE ALERT_STATUS <> 'NORMAL'
        ORDER BY CONTAINER_ID
    {% endset %}

    {% if execute %}
        {% set results = run_query(query) %}

        {% for row in results.rows %}
            {{ log("ATMOSYNC_ALERT|" ~ row[0] ~ "|" ~ row[1] ~ "|" ~ row[2], info=True) }}
        {% endfor %}

        {{ log("ATMOSYNC_ALERT_COUNT|" ~ (results.rows | length), info=True) }}
    {% endif %}

{% endmacro %}