{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}
    
    {# For seeds, never use prefix - just use target schema #}
    {%- if node.resource_type == 'seed' -%}
        {{ default_schema }}
    
    {%- elif custom_schema_name is none -%}
        {{ default_schema }}
    
    {%- elif target.name == 'prod' -%}
        {# In production, use just the custom schema name #}
        {{ custom_schema_name | trim }}
    
    {%- else -%}
        {# In dev, prefix with user schema for isolation #}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    
    {%- endif -%}

{%- endmacro %}
