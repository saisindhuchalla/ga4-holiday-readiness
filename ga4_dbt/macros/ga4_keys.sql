{#- Surrogate key: md5 of the listed columns joined with '|'. Nulls become '~'. -#}
{% macro ga4_key(columns) -%}
to_hex(md5(concat(
    {%- for c in columns %}
    coalesce(cast({{ c }} as string), '~'){% if not loop.last %}, '|',{% endif %}
    {%- endfor %}
)))
{%- endmacro %}
