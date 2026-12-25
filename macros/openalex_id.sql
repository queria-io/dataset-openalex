{# OpenAlex の ID の URL（https://openalex.org/T10017 など）から、末尾の ID だけを取り出す #}
{% macro openalex_id(column) -%}
    regexp_extract({{ column }}, '[^/]+$')
{%- endmacro %}
