-- ============================================================
-- RiwiMarket S.A.S. - Business SQL queries (MySQL)
-- ============================================================
USE bd_nombre_apellido_clan;

-- ------------------------------------------------------------
-- Query 1: Available inventory per product
-- Business need: the warehouse manager needs to know current
-- stock for every product to plan new purchases.
-- ------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    SUM(i.quantity) AS total_available_stock
FROM rm_products p
JOIN rm_inventory i ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY p.product_name;

-- ------------------------------------------------------------
-- Query 2: Products stored per warehouse
-- Business need: the logistics coordinator wants to know which
-- products are in each warehouse and their quantities.
-- ------------------------------------------------------------
SELECT
    w.warehouse_id,
    w.warehouse_name,
    p.product_name,
    i.quantity
FROM rm_warehouses w
JOIN rm_inventory i ON i.warehouse_id = w.warehouse_id
JOIN rm_products p ON p.product_id = i.product_id
ORDER BY w.warehouse_name, p.product_name;

-- ------------------------------------------------------------
-- Query 3: Total amount purchased per supplier
-- Business need: the finance area needs to know how much money
-- has been invested with each supplier.
-- ------------------------------------------------------------
SELECT
    s.supplier_id,
    s.supplier_name,
    SUM(pd.quantity * pd.unit_price) AS total_purchased
FROM rm_suppliers s
JOIN rm_purchases pu ON pu.supplier_id = s.supplier_id
JOIN rm_purchase_details pd ON pd.purchase_id = pu.purchase_id
GROUP BY s.supplier_id, s.supplier_name
ORDER BY total_purchased DESC;

-- ------------------------------------------------------------
-- Query 4: Products with the lowest stock
-- Business need: the supply area needs to identify products
-- that are close to running out (threshold example: < 50 units).
-- ------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    SUM(i.quantity) AS total_stock
FROM rm_products p
JOIN rm_inventory i ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(i.quantity) < 50
ORDER BY total_stock ASC;

-- ------------------------------------------------------------
-- Query 5: Top 5 most purchased products
-- Business need: management wants to know which products have
-- the highest turnover in order to optimize inventory.
-- ------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    SUM(pd.quantity) AS total_quantity_purchased
FROM rm_products p
JOIN rm_purchase_details pd ON pd.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_quantity_purchased DESC
LIMIT 5;

-- ------------------------------------------------------------
-- Query 6: Economic value of inventory per city
-- Business need: management needs to know the total value of
-- inventory stored in each city where the company operates.
-- ------------------------------------------------------------
SELECT
    c.city_id,
    c.city_name,
    SUM(i.quantity * p.unit_price) AS inventory_value
FROM rm_cities c
JOIN rm_warehouses w ON w.city_id = c.city_id
JOIN rm_inventory i ON i.warehouse_id = w.warehouse_id
JOIN rm_products p ON p.product_id = i.product_id
GROUP BY c.city_id, c.city_name
ORDER BY inventory_value DESC;
