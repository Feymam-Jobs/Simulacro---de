-- ============================================================
-- RiwiMarket S.A.S. - DML operations (MySQL)
-- ============================================================
USE bd_nombre_apellido_clan;

-- ------------------------------------------------------------
-- 1. INSERTION
-- ------------------------------------------------------------

-- 1.1 Register a new supplier
INSERT INTO rm_suppliers (supplier_name, phone, email, city_id)
VALUES ('Comercializadora del Norte S.A.S', '3145558899', 'ventas@comnorte.com', 1);

-- 1.2 Register a new brand
INSERT INTO rm_brands (brand_name)
VALUES ('NortePlus');

-- 1.3 Register a new product associated with the supplier above
INSERT INTO rm_products (product_name, category_id, brand_id, supplier_id, unit_price)
VALUES (
    'Cafe Molido 500g',
    5, -- Granos
    (SELECT brand_id FROM rm_brands WHERE brand_name = 'NortePlus'),
    (SELECT supplier_id FROM rm_suppliers WHERE supplier_name = 'Comercializadora del Norte S.A.S'),
    8900.00
);

-- ------------------------------------------------------------
-- 2. UPDATE
-- ------------------------------------------------------------

-- 2.1 Update a supplier's phone number
UPDATE rm_suppliers
SET phone = '3011119999'
WHERE supplier_name = 'Distribuidora ABC S.A.S';

-- 2.2 Update a warehouse's city
UPDATE rm_warehouses
SET city_id = (SELECT city_id FROM rm_cities WHERE city_name = 'Medellin')
WHERE warehouse_name = 'Bodega Oriente';

-- 2.3 Update a product's unit price
UPDATE rm_products
SET unit_price = 3350.00
WHERE product_name = 'Leche Entera 1L';

-- ------------------------------------------------------------
-- 3. DELETION
-- ------------------------------------------------------------
-- A product can only be deleted when it has NO purchases and NO
-- inventory movements registered. The foreign keys on
-- rm_purchase_details and rm_inventory_movements use
-- ON DELETE RESTRICT, so MySQL itself will block the deletion of
-- any product that still has related records - this statement
-- will only succeed for products that are truly free of history.

DELETE FROM rm_inventory WHERE product_id = (
    SELECT product_id FROM rm_products WHERE product_name = 'Cafe Molido 500g'
); -- clear the (empty) stock row first, if any was created

DELETE FROM rm_products
WHERE product_name = 'Cafe Molido 500g'
  AND NOT EXISTS (
      SELECT 1 FROM rm_purchase_details pd WHERE pd.product_id = rm_products.product_id
  )
  AND NOT EXISTS (
      SELECT 1 FROM rm_inventory_movements im WHERE im.product_id = rm_products.product_id
  );

-- Example of a blocked deletion (will raise error 1451 - foreign key
-- constraint fails) because this product DOES have purchases/movements:
-- DELETE FROM rm_products WHERE product_name = 'Leche Entera 1L';
