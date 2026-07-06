# RiwiMarket S.A.S. — Simulacro de la prueba de Desempeño Relational Database Project

## Project description
RiwiMarket S.A.S. is a distribution company for consumer products sold to supermarkets and neighborhood stores across several cities. All information about suppliers, products, inventories, purchases and stock movements used to be kept in a single shared Excel file, which caused duplicated suppliers, inconsistent categories, misspelled cities, duplicated emails and unreliable reports. This project designs and implements a normalized relational database to centralize and guarantee the integrity of that information.

## Technologies used
- MySQL 8.x
- SQL (DDL, DML, LOAD DATA)
- Graphviz (Entity-Relationship diagram)
- Python (openpyxl, pandas) for source data preparation
- Node.js `docx` package for the analysis/documentation report

## Database engine
MySQL.

## Normalization process
The original flat Excel file was brought to Third Normal Form (3NF) in three steps:
1. **1NF** — atomic columns were defined, a primary key was added to every entity, and repeating groups (purchase header mixed with line items) were split.
2. **2NF** — attributes that depended only on part of the implicit composite key (supplier data, product data, warehouse data) were extracted into their own tables: `rm_suppliers`, `rm_products`, `rm_categories`, `rm_brands`, `rm_warehouses`, `rm_cities`, `rm_employees`, and the purchase was split into `rm_purchases` (header) and `rm_purchase_details` (line items).
3. **3NF** — transitive dependencies were removed: `rm_cities` was created so that city data does not depend transitively on supplier/warehouse text fields, and purchase totals are computed from `rm_purchase_details` instead of being stored as a derived column.

Full explanation with causes, impact and before/after justification is in `docs/Analisis_Normalizacion_RiwiMarket.docx`.

## Database structure
11 tables, all prefixed with `rm_`, all attributes in English:

| Table | Purpose |
|---|---|
| rm_cities | Cities where the company operates |
| rm_categories | Product categories |
| rm_brands | Product brands |
| rm_suppliers | Suppliers |
| rm_warehouses | Warehouses |
| rm_employees | Employees responsible for warehouses |
| rm_products | Products |
| rm_purchases | Purchase headers |
| rm_purchase_details | Purchase line items |
| rm_inventory | Current stock per product/warehouse |
| rm_inventory_movements | Inventory movement audit trail (IN/OUT) |

Full DDL with PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL and CHECK constraints: `sql/01_schema.sql`.

## Entity Relationship Model
See `diagram/MER_RiwiMarket.pdf` for the full ER diagram with entities, attributes, primary/foreign keys and cardinalities (all relationships are N:1 from the dependent table to its reference table).

## Installation instructions
1. Install MySQL 8.x and make sure the `mysql` client is available.
2. Clone/copy this project folder to your machine.
3. Connect to your MySQL server: `mysql -u <user> -p`.

## Database creation
```sql
SOURCE sql/01_schema.sql;
```
This creates the database `bd_<firstname>_<lastname>_<clan>` (rename it in the script header with your own data before running) and all 11 tables with their constraints.

## Data loading process
1. Copy every file from `csv/` into MySQL's secure file directory (check the path with `SHOW VARIABLES LIKE 'secure_file_priv';`), or adjust the paths in `sql/02_load_data.sql`.
2. Run:
```sql
SOURCE sql/02_load_data.sql;
```
Tables are loaded in dependency order (parent tables first) with `FOREIGN_KEY_CHECKS` temporarily disabled, then re-enabled. The script ends with a row-count sanity check per table.

## SQL queries explanation
`sql/04_queries.sql` contains the six queries requested by the business:
1. Available inventory per product (warehouse manager — purchase planning).
2. Products stored per warehouse (logistics coordinator).
3. Total amount purchased per supplier (finance department).
4. Products with the lowest stock (supply department — restock alerts).
5. Top 5 most purchased products (management — inventory optimization).
6. Economic value of inventory per city (management — investment overview).

DML examples (insert/update/delete respecting referential integrity) are in `sql/03_dml.sql`.

## Developer information
- **Full name:** [Your first name and last name]
- **Clan:** [Your clan name]

> Replace the placeholders above and the database name in `sql/01_schema.sql` with your real information before submitting the project.


Autor : ISAIAS CAÑATE
