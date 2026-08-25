# Annur Biofuels Analytics Platform

## Project Overview

Annur Biofuels is a fictional medium-sized biomass briquette
manufacturing company used for this end-to-end analytics project.

The project demonstrates how operational, production, quality,
inventory, procurement, sales, energy and receivables data can be
modeled using Snowflake and dbt for management reporting.

The data used in this project is entirely synthetic and created
only for learning and portfolio purposes.

---

## Business Context

Annur Biofuels operates biomass briquette manufacturing plants
producing different briquette products such as:

- 70 mm biomass briquettes
- 90 mm biomass briquettes

The business handles:

- Raw-material procurement
- Supplier management
- Production batches
- Machine operations
- Quality control
- Energy consumption
- Inventory management
- Customer sales
- Dispatches
- Invoicing
- Receivables

---

## Project Objective

The objective of this project is to build a reliable analytics
platform that converts raw manufacturing and commercial data into
business-ready reporting models.

The platform supports analysis of:

- Production performance
- Production target achievement
- Yield and rejection
- Machine downtime
- Quality compliance
- Raw-material procurement
- Supplier performance
- Inventory balances
- Sales performance
- Product performance
- Customer performance
- Receivables
- Energy consumption
- Carbon emissions
- Executive KPIs

---

## Technology Stack

The project uses:

- Snowflake
- dbt Core
- dbt-snowflake
- SQL
- Visual Studio Code
- Git
- Power BI

---

## Architecture

The analytics architecture follows:

```text
Synthetic CSV Data
        |
        v
Snowflake RAW Schemas
        |
        v
dbt Staging Layer
        |
        v
dbt Intermediate Layer
        |
        v
dbt Marts Layer
        |
        v
Power BI