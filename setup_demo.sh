#!/bin/bash
# Setup script for dbt DuckDB live demo

set -e

echo "🚀 Setting up dbt DuckDB Demo..."

# Check if dbt-duckdb is installed
if ! python -c "import dbt.adapters.duckdb" 2>/dev/null; then
    echo "📦 Installing dbt-duckdb..."
    pip install dbt-duckdb dbt-utils
else
    echo "✅ dbt-duckdb already installed"
fi

# Copy DuckDB profile
echo "📋 Setting up profiles..."
cp profiles_duckdb.yml profiles.yml

# Clean previous runs
echo "🧹 Cleaning previous runs..."
rm -f demo.duckdb demo.duckdb.wal
rm -rf target/ dbt_packages/ logs/

# Install dbt packages
echo "📦 Installing dbt packages..."
dbt deps

# Load seed data
echo "🌱 Loading seed data..."
dbt seed

# Build staging models
echo "🏗️  Building staging models..."
dbt run --select staging

# Build intermediate models
echo "🔧 Building intermediate models..."
dbt run --select intermediate

# Build marts
echo "📊 Building marts..."
dbt run --select marts

# Run all tests
echo "🧪 Running tests..."
dbt test || echo "⚠️  Some tests failed (expected for demo purposes)"

# Source freshness check
echo "⏰ Checking source freshness..."
dbt source freshness || echo "⚠️  Freshness checks failed (expected - we're using static seeds)"

echo ""
echo "✨ Demo setup complete!"
echo ""
echo "📌 Next steps:"
echo "  1. Explore models: dbt run --select fct_customer_metrics"
echo "  2. Run tests: dbt test --select fct_customer_metrics"
echo "  3. Show compiled SQL: dbt show --select fct_customer_metrics --limit 5"
echo "  4. Generate docs: dbt docs generate && dbt docs serve"
echo ""
echo "🎯 Demo ready for presentation!"
