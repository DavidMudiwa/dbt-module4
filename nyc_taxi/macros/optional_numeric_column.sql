{% macro column_exists(relation, column_name) -%}
  {%- set columns = adapter.get_columns_in_relation(relation) -%}
  {%- if columns is none -%}
    {{ return(false) }}
  {%- endif -%}

  {%- for column in columns -%}
    {%- if column.name | lower == column_name | lower -%}
      {{ return(true) }}
    {%- endif -%}
  {%- endfor -%}

  {{ return(false) }}
{%- endmacro %}

{% macro optional_numeric_column(relation, column_name, alias=None) -%}
  {%- if alias is none -%}
    {%- set alias = column_name -%}
  {%- endif -%}

  {%- if column_exists(relation, column_name) -%}
    cast({{ column_name }} as numeric) as {{ alias }}
  {%- else -%}
    null as {{ alias }}
  {%- endif -%}
{%- endmacro %}
