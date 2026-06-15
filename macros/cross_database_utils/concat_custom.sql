{#
    Custom concat macro that casts all fields to varchar before concatenating
#}
{% macro concat_custom(fields) -%}
    {{ return(adapter.dispatch('concat_custom')(fields)) }}
{%- endmacro %}

{% macro default__concat_custom(fields) -%}

    {% if var('coalesce_before_concats', False) %}
        {% set my_columns = fields %}
        {% set coalesced_columns = [] %}

        {# Dynamically apply coalesce to each column #}
        {% for col in my_columns %}
            {% do coalesced_columns.append("coalesce(cast(" ~ col ~ " as string), '__NULL__')") %}
        {% endfor %}

        {{ return(dbt.concat(coalesced_columns)) }}
    {% else %}
        {{ return(dbt.concat(fields)) }}
    {% endif %}
{%- endmacro %}

{% macro athena__concat_custom(fields) %}
    {% for field in fields %}
        cast({{ field }} as varchar) {{ ' || ' if not loop.last }}
    {% endfor %}
{% endmacro %}