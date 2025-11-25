{% macro generate_surrogate_key(field_list) %}
    {{ dbt_utils.generate_surrogate_key(field_list) }}
{% endmacro %}

{#
    Example usage in a model:
    
    select
        {{ generate_surrogate_key(['order_id', 'customer_id']) }} as order_key,
        order_id,
        customer_id,
        ...
    from source_table
#}
