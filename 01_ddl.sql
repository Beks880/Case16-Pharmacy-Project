-- ============================================================
-- Case 16. Pharmacy Management System (дәріхана желісі)
-- ДҚБЖ: PostgreSQL 14+
-- Файл: 01_ddl.sql  (құрылым: CREATE DATABASE / CREATE TABLE / INDEX)
-- ============================================================

-- CREATE DATABASE pharmacy_db ENCODING 'UTF8';
-- \c pharmacy_db

DROP TABLE IF EXISTS return_items, returns, payments, sale_items, sales, prescriptions,
    purchase_items, purchases, inventory, medicine_batches, medicine_substances,
    active_substances, medicines, employees, customers, warehouses, branches,
    suppliers, manufacturers, categories CASCADE;

-- 1. Дәрі санаттары (ATC бірінші деңгейі бойынша)
CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(80)  NOT NULL UNIQUE,
    atc_group     CHAR(1)      NOT NULL UNIQUE CHECK (atc_group BETWEEN 'A' AND 'Z'),
    description   VARCHAR(200),
    typical_storage VARCHAR(40) NOT NULL DEFAULT 'до 25 °C'
);

-- 2. Өндірушілер
CREATE TABLE manufacturers (
    manufacturer_id   SERIAL PRIMARY KEY,
    manufacturer_name VARCHAR(100) NOT NULL UNIQUE,
    country           VARCHAR(60)  NOT NULL,
    gmp_certified     BOOLEAN      NOT NULL DEFAULT TRUE,
    is_local          BOOLEAN      NOT NULL DEFAULT FALSE
);

-- 3. Жеткізушілер (көтерме дистрибьюторлар)
CREATE TABLE suppliers (
    supplier_id    SERIAL PRIMARY KEY,
    supplier_name  VARCHAR(100) NOT NULL UNIQUE,
    bin_number     CHAR(12)     NOT NULL UNIQUE,
    contact_phone  VARCHAR(20)  NOT NULL,
    city           VARCHAR(50)  NOT NULL,
    payment_terms_days SMALLINT NOT NULL DEFAULT 14 CHECK (payment_terms_days BETWEEN 0 AND 90),
    is_active      BOOLEAN      NOT NULL DEFAULT TRUE
);

-- 4. Дәріхана филиалдары
CREATE TABLE branches (
    branch_id    SERIAL PRIMARY KEY,
    branch_name  VARCHAR(80)  NOT NULL UNIQUE,
    city         VARCHAR(50)  NOT NULL,
    address      VARCHAR(150) NOT NULL,
    phone        VARCHAR(20)  NOT NULL,
    opened_date  DATE         NOT NULL,
    is_24h       BOOLEAN      NOT NULL DEFAULT FALSE
);

-- 5. Қоймалар (аймақтық қойма + филиал ішіндегі қойма)
CREATE TABLE warehouses (
    warehouse_id   SERIAL PRIMARY KEY,
    branch_id      INT          NOT NULL REFERENCES branches(branch_id),
    warehouse_name VARCHAR(80)  NOT NULL UNIQUE,
    warehouse_type VARCHAR(15)  NOT NULL DEFAULT 'sales_floor'
                   CHECK (warehouse_type IN ('central','sales_floor','cold_storage')),
    capacity_units INT          NOT NULL CHECK (capacity_units > 0),
    max_temp_c     SMALLINT     NOT NULL DEFAULT 25
);

-- 6. Қызметкерлер (фармацевтер, кассир, менеджер)
CREATE TABLE employees (
    employee_id  SERIAL PRIMARY KEY,
    branch_id    INT          NOT NULL REFERENCES branches(branch_id),
    full_name    VARCHAR(100) NOT NULL,
    role         VARCHAR(20)  NOT NULL CHECK (role IN ('pharmacist','senior_pharmacist','cashier','manager')),
    hire_date    DATE         NOT NULL,
    salary       NUMERIC(10,2) NOT NULL CHECK (salary > 0),
    is_active    BOOLEAN      NOT NULL DEFAULT TRUE
);

-- 7. Клиенттер
CREATE TABLE customers (
    customer_id   SERIAL PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20)  NOT NULL UNIQUE,
    birth_date    DATE,
    gender        CHAR(1) CHECK (gender IN ('M','F')),
    city          VARCHAR(50)  NOT NULL,
    registered_at DATE         NOT NULL DEFAULT CURRENT_DATE,
    has_loyalty_card BOOLEAN   NOT NULL DEFAULT FALSE
);

-- 8. Әсер етуші заттар (INN)
CREATE TABLE active_substances (
    substance_id   SERIAL PRIMARY KEY,
    inn_name       VARCHAR(80) NOT NULL UNIQUE,
    atc_code       VARCHAR(7),   -- кейбір компоненттердің жеке ATC коды болмайды
    is_controlled  BOOLEAN     NOT NULL DEFAULT FALSE
);

-- 9. Дәрілер (препараттар каталогы)
CREATE TABLE medicines (
    medicine_id      SERIAL PRIMARY KEY,
    category_id      INT          NOT NULL REFERENCES categories(category_id),
    manufacturer_id  INT          NOT NULL REFERENCES manufacturers(manufacturer_id),
    trade_name       VARCHAR(100) NOT NULL,
    dosage_form      VARCHAR(30)  NOT NULL,
    strength         VARCHAR(30)  NOT NULL,
    pack_size        SMALLINT     NOT NULL CHECK (pack_size > 0),
    requires_prescription BOOLEAN NOT NULL DEFAULT FALSE,
    retail_price     NUMERIC(10,2) NOT NULL CHECK (retail_price > 0),
    shelf_life_months SMALLINT    NOT NULL DEFAULT 36 CHECK (shelf_life_months BETWEEN 6 AND 120),
    UNIQUE (trade_name, strength, dosage_form, pack_size)
);

-- 10. Дәрі ↔ әсер етуші зат (M:M аралық кесте)
CREATE TABLE medicine_substances (
    medicine_id  INT NOT NULL REFERENCES medicines(medicine_id) ON DELETE CASCADE,
    substance_id INT NOT NULL REFERENCES active_substances(substance_id),
    PRIMARY KEY (medicine_id, substance_id)
);

-- 11. Жеткізушіден сатып алу (сатып алу құжаты)
CREATE TABLE purchases (
    purchase_id   SERIAL PRIMARY KEY,
    supplier_id   INT          NOT NULL REFERENCES suppliers(supplier_id),
    warehouse_id  INT          NOT NULL REFERENCES warehouses(warehouse_id),
    invoice_no    VARCHAR(20)  NOT NULL UNIQUE,
    purchase_date DATE         NOT NULL,
    status        VARCHAR(12)  NOT NULL DEFAULT 'received'
                  CHECK (status IN ('ordered','received','cancelled')),
    total_amount  NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0)
);

-- 12. Партиялар (сериялар): жарамдылық мерзімі партия деңгейінде жүргізіледі
CREATE TABLE medicine_batches (
    batch_id         SERIAL PRIMARY KEY,
    medicine_id      INT          NOT NULL REFERENCES medicines(medicine_id),
    batch_number     VARCHAR(20)  NOT NULL,
    manufacture_date DATE         NOT NULL,
    expiry_date      DATE         NOT NULL,
    purchase_price   NUMERIC(10,2) NOT NULL CHECK (purchase_price > 0),
    UNIQUE (medicine_id, batch_number),
    CHECK (expiry_date > manufacture_date)
);

-- 13. Сатып алу позициялары (партияға байланған)
CREATE TABLE purchase_items (
    purchase_item_id SERIAL PRIMARY KEY,
    purchase_id      INT NOT NULL REFERENCES purchases(purchase_id) ON DELETE CASCADE,
    batch_id         INT NOT NULL REFERENCES medicine_batches(batch_id),
    quantity         INT NOT NULL CHECK (quantity > 0),
    unit_cost        NUMERIC(10,2) NOT NULL CHECK (unit_cost > 0),
    UNIQUE (purchase_id, batch_id)
);

-- 14. Қойма қалдығы (қойма × партия)
CREATE TABLE inventory (
    inventory_id  SERIAL PRIMARY KEY,
    warehouse_id  INT NOT NULL REFERENCES warehouses(warehouse_id),
    batch_id      INT NOT NULL REFERENCES medicine_batches(batch_id),
    quantity      INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    min_quantity  INT NOT NULL DEFAULT 5 CHECK (min_quantity >= 0),
    last_updated  DATE NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (warehouse_id, batch_id)
);

-- 15. Рецепттер (рецептурлық сатылымды тіркеу)
CREATE TABLE prescriptions (
    prescription_id SERIAL PRIMARY KEY,
    customer_id     INT          NOT NULL REFERENCES customers(customer_id),
    rx_number       VARCHAR(20)  NOT NULL UNIQUE,
    doctor_name     VARCHAR(100) NOT NULL,
    medical_org     VARCHAR(120) NOT NULL,
    issue_date      DATE         NOT NULL,
    valid_until     DATE         NOT NULL,
    CHECK (valid_until >= issue_date)
);

-- 16. Сатылымдар (чек)
CREATE TABLE sales (
    sale_id         SERIAL PRIMARY KEY,
    branch_id       INT NOT NULL REFERENCES branches(branch_id),
    employee_id     INT NOT NULL REFERENCES employees(employee_id),
    customer_id     INT REFERENCES customers(customer_id),
    prescription_id INT REFERENCES prescriptions(prescription_id),
    sale_date       TIMESTAMP NOT NULL,
    discount_pct    NUMERIC(4,1) NOT NULL DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 30),
    total_amount    NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    status          VARCHAR(12) NOT NULL DEFAULT 'completed'
                    CHECK (status IN ('completed','cancelled','refunded'))
);

-- 17. Сатылым позициялары (қай партиядан берілгені көрсетіледі)
CREATE TABLE sale_items (
    sale_item_id SERIAL PRIMARY KEY,
    sale_id      INT NOT NULL REFERENCES sales(sale_id) ON DELETE CASCADE,
    batch_id     INT NOT NULL REFERENCES medicine_batches(batch_id),
    quantity     INT NOT NULL CHECK (quantity > 0),
    unit_price   NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    UNIQUE (sale_id, batch_id)
);

-- 18. Төлемдер
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    sale_id        INT NOT NULL REFERENCES sales(sale_id),
    payment_method VARCHAR(10) NOT NULL CHECK (payment_method IN ('cash','card','kaspi','transfer')),
    amount         NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    paid_at        TIMESTAMP NOT NULL,
    status         VARCHAR(10) NOT NULL DEFAULT 'paid' CHECK (status IN ('paid','pending','failed','refunded'))
);

-- 19. Қайтарулар (ҚР-да тек жарамдылық мерзімі өткен немесе ақаулы дәрі қайтарылады)
CREATE TABLE returns (
    return_id    SERIAL PRIMARY KEY,
    sale_id      INT NOT NULL REFERENCES sales(sale_id),
    employee_id  INT NOT NULL REFERENCES employees(employee_id),
    return_date  DATE NOT NULL,
    reason       VARCHAR(10) NOT NULL CHECK (reason IN ('defect','expired','recall')),
    refund_amount NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (refund_amount >= 0)
);

-- 20. Қайтару позициялары
CREATE TABLE return_items (
    return_item_id SERIAL PRIMARY KEY,
    return_id      INT NOT NULL REFERENCES returns(return_id) ON DELETE CASCADE,
    sale_item_id   INT NOT NULL REFERENCES sale_items(sale_item_id),
    quantity       INT NOT NULL CHECK (quantity > 0),
    UNIQUE (return_id, sale_item_id)
);

-- Жиі қолданылатын сұраныстарға арналған индекстер
CREATE INDEX idx_batches_expiry   ON medicine_batches(expiry_date);
CREATE INDEX idx_sales_date       ON sales(sale_date);
CREATE INDEX idx_sales_branch     ON sales(branch_id);
CREATE INDEX idx_sale_items_batch ON sale_items(batch_id);
CREATE INDEX idx_inventory_batch  ON inventory(batch_id);
