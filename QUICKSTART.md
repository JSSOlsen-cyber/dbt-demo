# Quick Start Guide

## Prosjektstruktur

```
dbt_demo/
├── README.md                          # Oversikt over prosjektet
├── PRESENTATION_GUIDE.md              # Guide for å holde presentasjon
├── CODE_REVIEW.md                     # Checklist for code review
├── dbt_project.yml                    # dbt konfigurasjon
├── profiles.yml                       # Environment-konfigurasjon
├── packages.yml                       # dbt pakker (dbt-utils)
├── .gitignore                         # Git ignore rules
│
├── models/
│   ├── staging/
│   │   └── ecommerce/
│   │       ├── _sources.yml           # Source definisjon + freshness
│   │       ├── stg_ecommerce__orders.sql
│   │       ├── stg_ecommerce__customers.sql
│   │       └── stg_ecommerce__order_items.sql
│   │
│   ├── intermediate/
│   │   └── int_orders__enriched.sql   # Business logic
│   │
│   └── marts/
│       ├── fct_customer_metrics.sql   # Final business model
│       └── _marts__models.yml         # Comprehensive testing
│
├── tests/
│   └── assert_order_amounts_match.sql # Custom singular test
│
├── macros/
│   ├── generate_schema_name.sql       # Schema naming logic
│   └── surrogate_key.sql              # Utility macro
│
└── .github/
    └── workflows/
        ├── dbt_ci.yml                 # Slim CI workflow
        └── dbt_prod.yml               # Production deployment
```

## Hva viser demoen?

### 1. Versjonskontroll
- ✅ Environment separation (dev/prod)
- ✅ Git workflow med feature branches
- ✅ Code review process
- ✅ CI/CD automation

### 2. Testing
- ✅ Source freshness monitoring
- ✅ Schema tests (not_null, unique, relationships)
- ✅ Data tests (custom business rules)
- ✅ Test severity (warn vs error)
- ✅ Store failures for debugging

### 3. Slim CI
- ✅ State-based builds (kun endrede modeller)
- ✅ Defer til production state
- ✅ Rask feedback i PRs

### 4. Best Practices
- ✅ Layered architecture (staging → intermediate → marts)
- ✅ Materialization strategies
- ✅ Documentation
- ✅ Reusable macros

## Kjøre demoen lokalt

### 1. Setup (første gang)
```bash
# Installer dbt (Snowflake eksempel)
pip install dbt-snowflake

# Installer packages
dbt deps

# Test connection
dbt debug
```

### 2. Utvikling
```bash
# Parse prosjektet
dbt parse

# Kjør spesifikk modell
dbt run --select fct_customer_metrics

# Test modell
dbt test --select fct_customer_metrics

# Kjør alt
dbt build

# Slim CI (sammenlign med main)
dbt build --select state:modified+ --defer --state ./target
```

### 3. Testing
```bash
# Kjør alle tester
dbt test

# Kun source freshness
dbt source freshness

# Kjør custom tests
dbt test --select test_type:singular

# Kjør schema tests
dbt test --select test_type:generic
```

## Viktige poeng å demonstrere

### 1. Environment isolation
**Problem:** Utviklere tråkker på hverandres data
**Løsning:** 
- Dev: `dbt_jonas.staging.stg_orders`
- Prod: `analytics.staging.stg_orders`

### 2. Slim CI
**Problem:** Full dbt run tar 30+ min i CI
**Løsning:**
```bash
dbt build --select state:modified+
```
- Kun endrede modeller + downstream
- 3-5 min heller enn 30 min

### 3. Test severity
**Problem:** Alt feiler, selv minor warnings
**Løsning:**
```yaml
tests:
  - dbt_utils.expression_is_true:
      expression: "value > 0"
      config:
        severity: warn  # Logger, men stopper ikke build
```

### 4. Store failures
**Problem:** Vanskelig å debugge test failures
**Løsning:**
```yaml
tests:
  +store_failures: true
  +schema: test_results
```
- Failed rows lagres i tabell
- Kan analysere patterns

## Tilpass til deres miljø

### Snowflake
```yaml
type: snowflake
database: ANALYTICS
warehouse: TRANSFORMING
```

### Databricks
```yaml
type: databricks
catalog: main
schema: analytics
```

### BigQuery
```yaml
type: bigquery
project: my-project
dataset: analytics
```

## Vanlige spørsmål

**Q: Må vi bruke dbt Cloud for Slim CI?**
A: Nei, virker med dbt Core + GitHub Actions (som vist her)

**Q: Hvor mye tid tar det å sette opp?**
A: 
- Basic setup: 1-2 dager
- Slim CI: 1 uke
- Full test coverage: Løpende

**Q: Hva koster det?**
A: 
- dbt Core: Gratis
- Compute: Kun hva du bruker (mindre med Slim CI)
- dbt Cloud: Optional, fra $100/mnd

**Q: Fungerer dette med våre eksisterende pipelines?**
A: Ja, dbt er agnostisk til orkestreringsverktøy

## Tips for presentasjonen

### Start med smertepunkter
- "Har production brekket pga ukontrollerte endringer?"
- "Tar CI for lang tid?"
- "Vet dere ikke hvilke data som er testet?"

### Vis konkrete eksempler
- Live demo av slim CI
- Eksempel på en failing test
- Code review workflow

### Fokuser på deres behov
- Tilpass til deres stack
- Diskuter deres challenges
- Gi concrete next steps

### Ikke
- Oversell (vær ærlig om tradeoffs)
- Anta kunnskap (forklar basics)
- Drukne dem i detaljer

## Neste steg etter presentasjonen

### Quick wins (1-2 uker)
1. ✅ Sett opp dev/prod separation
2. ✅ Add source freshness checks
3. ✅ Basic testing på critical tables

### Medium term (1 måned)
4. ✅ Feature branch workflow
5. ✅ Slim CI
6. ✅ Code review process

### Long term (3+ måneder)
7. ✅ Comprehensive test coverage
8. ✅ Custom tests for business rules
9. ✅ Full CI/CD automation

## Ressurser

- [dbt Docs](https://docs.getdbt.com/)
- [dbt Discourse](https://discourse.getdbt.com/)
- [dbt Slack](https://www.getdbt.com/community/join-the-community/)
- [dbt Utils GitHub](https://github.com/dbt-labs/dbt-utils)

## Support

Spørsmål? Diskuter med teamet eller i dbt community!
