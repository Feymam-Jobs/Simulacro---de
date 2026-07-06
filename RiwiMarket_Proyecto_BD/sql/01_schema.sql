-- ============================================================
-- RiwiMarket S.A.S. - Database Schema (MySQL)
-- Database name follows required format: bd_primernombre_primerapellido_clan
-- Replace <NOMBRE>_<APELLIDO>_<CLAN> below with your own data before running.
-- ============================================================

CREATE DATABASE IF NOT EXISTS bd_nombre_apellido_clan
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE bd_nombre_apellido_clan;

-- ------------------------------------------------------------
-- rm_cities
-- ------------------------------------------------------------
CREATE TABLE rm_cities (
    city_id     INT AUTO_INCREMENT PRIMARY KEY,
    city_name   VARCHAR(100) NOT NULL UNIQUE
);

-- ------------------------------------------------------------
-- rm_categories
-- ------------------------------------------------------------
CREATE TABLE rm_categories (
    category_id     INT AUTO_INCREMENT PRIMARY KEY,
    category_name   VARCHAR(100) NOT NULL UNIQUE
);

-- ------------------------------------------------------------
-- rm_brands
-- ------------------------------------------------------------
CREATE TABLE rm_brands (
    brand_id    INT AUTO_INCREMENT PRIMARY KEY,
    brand_name  VARCHAR(100) NOT NULL UNIQUE
);

-- ------------------------------------------------------------
-- rm_suppliers
-- ------------------------------------------------------------
CREATE TABLE rm_suppliers (
    supplier_id     INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name   VARCHAR(150) NOT NULL,
    phone           VARCHAR(20)  NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    city_id         INT NOT NULL,
    CONSTRAINT fk_supplier_city
        FOREIGN KEY (city_id) REFERENCES rm_cities(city_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ------------------------------------------------------------
-- rm_warehouses
-- ------------------------------------------------------------
CREATE TABLE rm_warehouses (
    warehouse_id    INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name  VARCHAR(100) NOT NULL,
    city_id         INT NOT NULL,
    CONSTRAINT fk_warehouse_city
        FOREIGN KEY (city_id) REFERENCES rm_cities(city_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_warehouse_city UNIQUE (warehouse_name, city_id)
);

-- ------------------------------------------------------------
-- rm_employees
-- ------------------------------------------------------------
CREATE TABLE rm_employees (
    employee_id     INT AUTO_INCREMENT PRIMARY KEY,
    first_name      VARCHAR(80) NOT NULL,
    last_name       VARCHAR(80) NOT NULL,
    warehouse_id    INT NOT NULL,
    CONSTRAINT fk_employee_warehouse
        FOREIGN KEY (warehouse_id) REFERENCES rm_warehouses(warehouse_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ------------------------------------------------------------
-- rm_products
-- ------------------------------------------------------------
CREATE TABLE rm_products (
    product_id      INT AUTO_INCREMENT PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category_id     INT NOT NULL,
    brand_id        INT NOT NULL,
    supplier_id     INT NOT NULL,
    unit_price      DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id) REFERENCES rm_categories(category_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_product_brand
        FOREIGN KEY (brand_id) REFERENCES rm_brands(brand_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_product_supplier
        FOREIGN KEY (supplier_id) REFERENCES rm_suppliers(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_product_price CHECK (unit_price > 0)
);

-- ------------------------------------------------------------
-- rm_purchases (purchase header)
-- ------------------------------------------------------------
CREATE TABLE rm_purchases (
    purchase_id     INT AUTO_INCREMENT PRIMARY KEY,
    purchase_date   DATE NOT NULL,
    supplier_id     INT NOT NULL,
    employee_id     INT NOT NULL,
    CONSTRAINT fk_purchase_supplier
        FOREIGN KEY (supplier_id) REFERENCES rm_suppliers(supplier_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_purchase_employee
        FOREIGN KEY (employee_id) REFERENCES rm_employees(employee_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ------------------------------------------------------------
-- rm_purchase_details (purchase line items - removes transitive
-- dependency of total_amount on quantity * unit_price from header)
-- ------------------------------------------------------------
CREATE TABLE rm_purchase_details (
    purchase_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    purchase_id        INT NOT NULL,
    product_id         INT NOT NULL,
    quantity            INT NOT NULL,
    unit_price          DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_detail_purchase
        FOREIGN KEY (purchase_id) REFERENCES rm_purchases(purchase_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_product
        FOREIGN KEY (product_id) REFERENCES rm_products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_detail_qty CHECK (quantity > 0),
    CONSTRAINT chk_detail_price CHECK (unit_price > 0)
);

-- ------------------------------------------------------------
-- rm_inventory (current stock snapshot per product/warehouse)
-- ------------------------------------------------------------
CREATE TABLE rm_inventory (
    inventory_id    INT AUTO_INCREMENT PRIMARY KEY,
    product_id      INT NOT NULL,
    warehouse_id    INT NOT NULL,
    quantity        INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id) REFERENCES rm_products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_inventory_warehouse
        FOREIGN KEY (warehouse_id) REFERENCES rm_warehouses(warehouse_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_inventory_product_warehouse UNIQUE (product_id, warehouse_id),
    CONSTRAINT chk_inventory_qty CHECK (quantity >= 0)
);

-- ------------------------------------------------------------
-- rm_inventory_movements (audit trail of stock changes)
-- ------------------------------------------------------------
CREATE TABLE rm_inventory_movements (
    movement_id     INT AUTO_INCREMENT PRIMARY KEY,
    product_id      INT NOT NULL,
    warehouse_id    INT NOT NULL,
    employee_id     INT NOT NULL,
    movement_type   VARCHAR(3) NOT NULL,
    quantity        INT NOT NULL,
    movement_date   DATE NOT NULL,
    CONSTRAINT fk_movement_product
        FOREIGN KEY (product_id) REFERENCES rm_products(product_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_movement_warehouse
        FOREIGN KEY (warehouse_id) REFERENCES rm_warehouses(warehouse_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_movement_employee
        FOREIGN KEY (employee_id) REFERENCES rm_employees(employee_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_movement_type CHECK (movement_type IN ('IN','OUT')),
    CONSTRAINT chk_movement_qty CHECK (quantity > 0)
);
