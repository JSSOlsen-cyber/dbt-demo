{% macro source_schema() %}
    {#
        DEPRECATED: This macro is no longer needed.
        
        The source() macro (in macros/override_source.sql) now handles 
        environment-specific schema logic automatically.
        
        Kept for reference only.
    #}
    {%- if target.name == 'prod' -%}
        raw_data
    {%- else -%}
        {{ target.schema }}
    {%- endif -%}
{% endmacro %}
