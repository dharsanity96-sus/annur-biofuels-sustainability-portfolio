# Annur Biofuels Analytics & Carbon Accounting Platform

## Project Overview

Annur Biofuels is a fictional medium-sized biomass briquette
manufacturing company used for this end-to-end analytics
engineering and carbon accounting project.

The project demonstrates how operational, manufacturing,
commercial and sustainability data can be transformed using
Snowflake and dbt into tested, auditable and reporting-ready
data models.

The platform combines:

- Manufacturing analytics
- Procurement analytics
- Inventory analytics
- Sales analytics
- Receivables analytics
- Energy analytics
- Carbon accounting
- Data quality and reconciliation
- Management reporting

All data used in this project is synthetic and created only for
learning and portfolio purposes.

---

## Business Context

Annur Biofuels operates biomass briquette manufacturing plants
producing:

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
- Carbon accounting

---

## Project Objective

The objective of this project is to build a reliable analytics
platform that converts raw manufacturing and commercial data into
business-ready and carbon-accounting-ready models.

The project supports analysis of:

- Production performance
- Production target achievement
- Yield and rejection
- Machine downtime
- Machine utilization
- Quality compliance
- Raw-material procurement
- Supplier performance
- Inventory balances
- Sales performance
- Product performance
- Customer performance
- Receivables
- Energy consumption
- Scope 1 emissions
- Scope 2 emissions
- Scope 3 emissions
- Total GHG emissions
- Carbon intensity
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
- GitHub
- Power BI

---

## Overall Architecture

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
        +----------------------+
        |                      |
        v                      v
Manufacturing Logic       Carbon Logic
        |                      |
        +----------+-----------+
                   |
                   v
              dbt Marts
                   |
                   v
             Audit Layer
                   |
                   v
            Power BI / BI


Snowflake Architecture

Database:

ANNUR_BIOFUELS

Schemas:

RAW_MASTER
RAW_REFERENCE
RAW_OPERATIONS
RAW_SALES
STAGING
INTERMEDIATE
MARTS
AUDIT

Purpose:

RAW_* → source data
STAGING → cleaned and standardized data
INTERMEDIATE → business logic and reusable calculations
MARTS → reporting-ready models
AUDIT → reconciliation and exception checks
Source Data
Master Data
Company
Plants
Machines
Shifts
Products
Raw materials
Suppliers
Customers
Reference Data
Quality specifications
Downtime reason codes
Unit conversions
Energy emission factors
Scope 3 emission factors
Operations Data
Raw-material receipts
Production batches
Batch material consumption
Quality checks
Machine downtime
Energy consumption
Inventory movements
Opening inventory
Monthly targets
Scope 3 inbound transport
Scope 3 waste generated
Sales Data
Sales orders
Sales order lines
Dispatches
Sales invoices
dbt Layer Design
Staging Layer

The staging layer performs:

Cleaning
Standardization
Type casting
Basic normalization
Source preparation

Examples:

stg_master__plants
stg_master__machines
stg_master__products
stg_master__raw_materials

stg_operations__production_batches
stg_operations__quality_checks
stg_operations__inventory_movements
stg_operations__energy_consumption
stg_operations__scope3_inbound_transport
stg_operations__scope3_waste_generated

stg_sales__sales_orders
stg_sales__dispatches
stg_sales__sales_invoices

stg_reference__energy_emission_factors
stg_reference__scope3_emission_factors
Intermediate Business Logic

The intermediate layer contains reusable business rules and
calculations.

Production Logic
Production output reconciliation
Production yield
Reject quantity
Rework quantity
Production target vs actual
Production achievement %
Machine Logic
Operating hours
Planned downtime
Unplanned downtime
Machine utilization
Rated capacity utilization
Production loss due to downtime
Maintenance cost
Quality Logic
Product specification checks
Compliant vs non-compliant batches
Critical failures
Non-critical failures
Operational PASS / CONDITIONAL / FAIL tracking
Inventory Logic
Opening Inventory
+ Stock In
- Stock Out
=
Closing Inventory
Procurement Logic
Supplier receipt quantity
Accepted quantity
Rejected quantity
Supplier rejection %
Weighted procurement rate
Procurement cost per tonne
Sales Logic
Order-line value
Discount calculation
Dispatch status
Over-dispatch detection
Sales target vs actual
Weighted realized selling price
Receivables Logic
Paid
Outstanding
Overdue
Overdue days
Aging buckets
Energy Logic
Diesel consumption
Electricity consumption
Energy cost
Energy cost per tonne
Carbon Accounting Module
Carbon Accounting Objective

The project includes a dedicated GHG accounting layer appropriate
for a medium-sized biomass briquette manufacturer.

The carbon model follows:

Activity Data
        |
        v
Emission Factor Mapping
        |
        v
Scope-specific Calculations
        |
        +-- Scope 1
        +-- Scope 2
        +-- Scope 3
        |
        v
Scope Fact Models
        |
        v
Unified Carbon Mart
Scope 1

Scope 1 covers direct emissions from company-controlled fuel use.

For Annur Biofuels:

Diesel Litres
×
Diesel Emission Factor
=
Scope 1 kgCO2e

Then:

Scope 1 kgCO2e
÷ 1000
=
Scope 1 tCO2e

Source reused:

ENERGY_CONSUMPTION

Intermediate model:

int_carbon__scope1_diesel

Fact model:

fct_scope1_emissions
Scope 2

Scope 2 covers indirect emissions from purchased electricity.

Calculation:

Electricity kWh
×
Grid Emission Factor
=
Scope 2 kgCO2e

Then:

Scope 2 kgCO2e
÷ 1000
=
Scope 2 tCO2e

Source reused:

ENERGY_CONSUMPTION

Intermediate model:

int_carbon__scope2_electricity

Fact model:

fct_scope2_emissions
Scope 3

The project includes selected Scope 3 categories relevant to a
medium-sized biomass briquette manufacturer.

Scope 3 Category 1
Purchased Goods and Services

Covers purchased biomass raw materials.

Examples:

Sawdust
Rice husk
Groundnut shell
Bagasse
Wood chips
Coconut shell powder
Coffee husk
Tea waste

Existing source reused:

RAW_MATERIAL_RECEIPTS

Calculation:

Purchased Material Tonnes
×
Material Emission Factor
=
Scope 3 Category 1 kgCO2e

Intermediate model:

int_carbon__scope3_purchased_materials
Scope 3 Category 4
Upstream Transportation and Distribution

Covers supplier-to-plant transportation of raw materials.

New activity source:

SCOPE3_INBOUND_TRANSPORT

Calculation:

Transported Tonnes
×
Distance km
=
Tonne-km

Then:

Tonne-km
×
Road Freight Emission Factor
=
Scope 3 Category 4 kgCO2e

Intermediate model:

int_carbon__scope3_inbound_transport
Scope 3 Category 5
Waste Generated in Operations

Covers waste generated from manufacturing operations.

Examples:

Biomass dust and fines
Rejected biomass residue
Packaging waste
Used oil and oily waste

New activity source:

SCOPE3_WASTE_GENERATED

Calculation:

Waste Quantity
×
Waste Treatment Emission Factor
=
Scope 3 Category 5 kgCO2e

Intermediate model:

int_carbon__scope3_waste_generated
Scope 3 Category 9
Downstream Transportation and Distribution

Covers transport of finished briquettes from plant to customer.

Existing source reused:

DISPATCHES

Calculation:

Dispatched Tonnes
×
Destination Distance
=
Tonne-km

Then:

Tonne-km
×
Road Freight Emission Factor
=
Scope 3 Category 9 kgCO2e

Intermediate model:

int_carbon__scope3_outbound_transport
Emission Factor Framework

Scope 1 and Scope 2 use:

ENERGY_EMISSION_FACTORS

Scope 3 uses:

SCOPE3_EMISSION_FACTORS

Emission factor records include:

Activity type
Activity unit
Emission factor
Emission unit
Valid-from date
Valid-to date
Source information

The emission factors in this project are illustrative synthetic
training factors.

They should not be used for real regulatory GHG reporting.

Carbon Fact Models

The project contains three main carbon fact models:

fct_scope1_emissions
fct_scope2_emissions
fct_scope3_emissions

Scope 3 is further broken down into:

Category 1  Purchased Materials
Category 4  Inbound Transport
Category 5  Waste Generated
Category 9  Outbound Transport
Unified Carbon Mart

The final carbon reporting model is:

mart_carbon_emissions

It provides:

Reporting month
Plant
Scope 1 tCO2e
Scope 2 tCO2e
Scope 3 tCO2e
Scope 3 Category 1 tCO2e
Scope 3 Category 4 tCO2e
Scope 3 Category 5 tCO2e
Scope 3 Category 9 tCO2e
Total tCO2e
Production tonnes
kgCO2e per tonne produced
Scope 1 share %
Scope 2 share %
Scope 3 share %
Carbon Reconciliation

The project validates:

Total Emissions
=
Scope 1
+ Scope 2
+ Scope 3

It also validates:

Scope 3
=
Category 1
+ Category 4
+ Category 5
+ Category 9
Carbon Data Quality Controls

Carbon-specific controls include:

Missing emission factor detection
Missing activity-to-factor mapping
Factor validity-date checks
Negative emission detection
Scope total reconciliation
Scope 3 category reconciliation
Missing transport factors
Missing waste factors

Audit models:

audit_carbon_reconciliation
audit_carbon_missing_factors
Business Marts
Sales Marts
mart_customer_sales
mart_monthly_sales_performance
mart_product_sales
mart_receivables

Used for:

Customer revenue
Sales quantity
Sales target achievement
Product performance
Average realized selling price
Payment behavior
Receivable aging
Production Marts
mart_monthly_production_performance
mart_quality_performance
mart_machine_performance

Used for:

Production target achievement
Production yield
Reject %
Machine utilization
Planned and unplanned downtime
Maintenance cost
Production loss
Quality compliance
Procurement and Inventory Marts
mart_supplier_performance
mart_raw_material_procurement
mart_inventory_status

Used for:

Supplier performance
Material procurement
Purchase cost
Rejection %
Raw-material inventory
Finished-goods inventory
Carbon Mart
mart_carbon_emissions

Used for:

Scope 1 reporting
Scope 2 reporting
Scope 3 reporting
Scope 3 category analysis
Total GHG emissions
Carbon intensity
Plant-level carbon comparison
Executive Mart
mart_executive_monthly_summary

Used for management reporting across:

Production
Sales
Revenue
Yield
Reject %
Downtime
Energy
Inventory
Receivables
Data Quality and Audit Layer

The project includes reconciliation and exception reporting.

Important audit models include:

audit_sales_revenue_reconciliation
audit_negative_inventory

audit_production_inventory_reconciliation
audit_dispatch_inventory_reconciliation

audit_raw_material_receipt_inventory_reconciliation
audit_raw_material_consumption_inventory_reconciliation

audit_missing_monthly_targets
audit_over_dispatch

audit_missing_emission_factors
audit_quality_decision_exceptions

audit_carbon_reconciliation
audit_carbon_missing_factors
Important Reconciliation Rules
Production
Production Batches
=
Finished Goods Production Movements
Dispatch
Dispatch Quantity
=
Finished Goods Dispatch Movements
Raw-Material Receipts
Accepted Raw Material
=
Raw Material Receipt Inventory Movement
Raw-Material Consumption
Batch Material Consumption
=
Raw Material Consumption Movement
Inventory
Opening
+ Inward
- Outward
=
Closing
Sales
Transaction Revenue
=
Sales Mart Revenue
Carbon
Scope 1
+ Scope 2
+ Scope 3
=
Total Emissions
dbt Testing

The project uses:

not_null
unique
relationship tests
accepted-value tests
range checks
custom singular tests
reconciliation checks
audit models