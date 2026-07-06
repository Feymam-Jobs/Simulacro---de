-- ============================================================
-- RiwiMarket S.A.S. - Data loading script (MySQL)
-- Loads the cleaned CSV files (already normalized to 3NF) into
-- their corresponding rm_ tables using LOAD DATA INFILE.
--
-- IMPORTANT:
--   1. Copy all CSV files into the MySQL server's secure_file_priv
--      directory, or adjust the paths below to match your setup.
--   2. Run `SHOW VARIABLES LIKE 'secure_file_priv';` to find that path.
--   3. Load order matters because of foreign keys: parent tables
--      first, then child tables.
-- ============================================================

USE bd_nombre_apellido_clan;

SET FOREIGN_KEY_CHECKS = 0;

LOAD DATA INFILE '/var/lib/mysql-files/rm_cities.csv'
INTO TABLE rm_cities
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(city_id, city_name);

LOAD DATA INFILE '/var/lib/mysql-files/rm_categories.csv'
INTO TABLE rm_categories
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(category_id, category_name);

LOAD DATA INFILE '/var/lib/mysql-files/rm_brands.csv'
INTO TABLE rm_brands
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(brand_id, brand_name);

LOAD DATA INFILE '/var/lib/mysql-files/rm_suppliers.csv'
INTO TABLE rm_suppliers
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(supplier_id, supplier_name, phone, email, city_id);

LOAD DATA INFILE '/var/lib/mysql-files/rm_warehouses.csv'
INTO TABLE rm_warehouses
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(warehouse_id, warehouse_name, city_id);

LOAD DATA INFILE '/var/lib/mysql-files/rm_employees.csv'
INTO TABLE rm_employees
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(employee_id, first_name, last_name, warehouse_id);

LOAD DATA INFILE '/var/lib/mysql-files/rm_products.csv'
INTO TABLE rm_products
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_name, category_id, brand_id, supplier_id, unit_price);

LOAD DATA INFILE '/var/lib/mysql-files/rm_purchases.csv'
INTO TABLE rm_purchases
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(purchase_id, purchase_date, supplier_id, employee_id);

LOAD DATA INFILE '/var/lib/mysql-files/rm_purchase_details.csv'
INTO TABLE rm_purchase_details
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(purchase_detail_id, purchase_id, product_id, quantity, unit_price);

LOAD DATA INFILE '/var/lib/mysql-files/rm_inventory.csv'
INTO TABLE rm_inventory
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(inventory_id, product_id, warehouse_id, quantity);

LOAD DATA INFILE '/var/lib/mysql-files/rm_inventory_movements.csv'
INTO TABLE rm_inventory_movements
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(movement_id, product_id, warehouse_id, employee_id, movement_type, quantity, movement_date);

SET FOREIGN_KEY_CHECKS = 1;

-- Quick sanity check after loading
SELECT 'rm_cities' AS table_name, COUNT(*) AS rows_loaded FROM rm_cities
UNION ALL SELECT 'rm_categories', COUNT(*) FROM rm_categories
UNION ALL SELECT 'rm_brands', COUNT(*) FROM rm_brands
UNION ALL SELECT 'rm_suppliers', COUNT(*) FROM rm_suppliers
UNION ALL SELECT 'rm_warehouses', COUNT(*) FROM rm_warehouses
UNION ALL SELECT 'rm_employees', COUNT(*) FROM rm_employees
UNION ALL SELECT 'rm_products', COUNT(*) FROM rm_products
UNION ALL SELECT 'rm_purchases', COUNT(*) FROM rm_purchases
UNION ALL SELECT 'rm_purchase_details', COUNT(*) FROM rm_purchase_details
UNION ALL SELECT 'rm_inventory', COUNT(*) FROM rm_inventory
UNION ALL SELECT 'rm_inventory_movements', COUNT(*) FROM rm_inventory_movements;
