{#- Maps a source / medium pair to a marketing channel group.
    '<Other>' and '(data deleted)' are obfuscation / privacy placeholders in the GA4
    sample; they fall through to 'Unknown'. The store's own domain is 'Internal'. -#}
{% macro ga4_channel_group(source_col, medium_col) -%}
case
    when {{ source_col }} like '%googlemerchandisestore.com%'      then 'Internal'
    when {{ source_col }} = '(direct)' or {{ medium_col }} = '(none)' then 'Direct'
    when {{ medium_col }} = 'organic'                              then 'Organic Search'
    when {{ medium_col }} in ('cpc', 'ppc', 'paidsearch')          then 'Paid Search'
    when {{ medium_col }} = 'referral'                             then 'Referral'
    when {{ medium_col }} = 'affiliate'                            then 'Affiliate'
    when {{ medium_col }} = 'email'                                then 'Email'
    else 'Unknown'
end
{%- endmacro %}
