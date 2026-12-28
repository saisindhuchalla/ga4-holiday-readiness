{#- Helpers for reading values out of the GA4 repeated event_params record. -#}

{% macro ga4_param(key, value_type='string', params_column='event_params') -%}
(select value.{{ value_type }}_value from unnest({{ params_column }}) where key = '{{ key }}')
{%- endmacro %}

{#- For params stored as a string on some rows and an integer on others. -#}
{% macro ga4_param_str_or_int(key, params_column='event_params') -%}
(select coalesce(value.string_value, cast(value.int_value as string)) from unnest({{ params_column }}) where key = '{{ key }}')
{%- endmacro %}

{#- For numeric params stored as a double on some rows and an integer on others. -#}
{% macro ga4_param_number(key, params_column='event_params') -%}
(select coalesce(value.double_value, cast(value.int_value as float64)) from unnest({{ params_column }}) where key = '{{ key }}')
{%- endmacro %}

{% macro ga4_param_exists(key, params_column='event_params') -%}
exists(select 1 from unnest({{ params_column }}) where key = '{{ key }}')
{%- endmacro %}
