# dbt Demo Project - Versjonskontroll og Testing

Demo-prosjekt for å vise beste praksis rundt Git-workflow og testing i dbt.

## 🎯 Live Demo Ready!

Dette prosjektet bruker **DuckDB** så du kan kjøre en fullstendig live demo uten å trenge en cloud database.

## Quick Start

### Setup (5 minutter)
```bash
# Install dbt-duckdb
pip install dbt-duckdb

# Kjør setup script
chmod +x setup_demo.sh
./setup_demo.sh
```

Dette vil:
- ✅ Installere avhengigheter
- ✅ Laste inn dummy data (seeds)
- ✅ Bygge alle modeller
- ✅ Kjøre tester
- ✅ Generere dokumentasjon

### Under presentasjonen

Se **LIVE_DEMO_COMMANDS.md** for komplette kommandoer.

Quick commands:
```bash
# Vis resultater
dbt show --select fct_customer_metrics --limit 10

# Kjør tester
dbt test --select fct_customer_metrics

# Vis docs
dbt docs generate && dbt docs serve
```

## Scenario
Enkel e-commerce datamodell med:
- Rådata fra order system
- Transformasjoner for business logic
- Datakvalitet og testing

## Hva demonstreres
1. **Versjonskontroll**
   - Environment-basert deployment (dev/prod)
   - Slim CI for effektiv testing
   - Code review checklist

2. **Testing**
   - Schema tests (not_null, unique, relationships)
   - Data tests (custom tests)
   - Freshness monitoring
   - Test severity (warn vs error)

3. **Advanced Features**
   - Source macro override for automatic schema resolution
   - Reusable macros
   - Store failures for debugging

## Struktur
```
dbt_demo/
├── models/
│   ├── staging/          # Raw data, light transformations
│   ├── intermediate/     # Business logic
│   └── marts/           # Final business models
├── tests/               # Custom data tests
├── macros/             # Reusable SQL
└── .github/
    └── workflows/      # CI/CD examples
```
# dbt-demo
