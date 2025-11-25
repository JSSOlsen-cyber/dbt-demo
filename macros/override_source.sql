{% macro source(source_name, table_name) %}
    {#
        Override dbt's default source() macro to handle environment-specific schema logic.
        
        For this demo, we simply return the default source resolution from dbt
        since the schema naming is handled by generate_schema_name macro.
    #}
    
    {# Get the default source resolution from dbt #}
    {%- set default_source = builtins.source(source_name, table_name) -%}
    
    {# Return it as-is - the schema is already correct from _sources.yml config #}
    {{ return(default_source) }}
{% endmacro %}
