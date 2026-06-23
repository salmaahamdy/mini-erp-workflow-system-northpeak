-- =========================================================
-- Mini ERP Workflow System — PostgreSQL Schema
-- Target: PostgreSQL 14+
-- =========================================================

-- 1. ROLES
CREATE TABLE roles (
    role_id      SERIAL PRIMARY KEY,
    role_name    VARCHAR(50) NOT NULL UNIQUE,
    description  TEXT
);

-- 2. USERS
CREATE TABLE users (
    user_id        SERIAL PRIMARY KEY,
    full_name      VARCHAR(120) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    role_id        INTEGER NOT NULL REFERENCES roles(role_id),
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    created_at     TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_users_role_id ON users(role_id);

-- 3. CUSTOMERS
CREATE TABLE customers (
    customer_id      SERIAL PRIMARY KEY,
    customer_code    VARCHAR(20) NOT NULL UNIQUE,
    customer_name    VARCHAR(150) NOT NULL,
    contact_email    VARCHAR(150),
    contact_phone    VARCHAR(30),
    billing_address  TEXT,
    credit_limit     NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (credit_limit >= 0),
    price_tier       VARCHAR(20) NOT NULL DEFAULT 'Retail',
    created_at       TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_customers_name ON customers(customer_name);

-- 4. SUPPLIERS
CREATE TABLE suppliers (
    supplier_id          SERIAL PRIMARY KEY,
    supplier_code        VARCHAR(20) NOT NULL UNIQUE,
    supplier_name        VARCHAR(150) NOT NULL,
    contact_email        VARCHAR(150),
    contact_phone        VARCHAR(30),
    address              TEXT,
    payment_terms_days   INTEGER NOT NULL DEFAULT 30 CHECK (payment_terms_days >= 0),
    rating               NUMERIC(3,2) CHECK (rating BETWEEN 0 AND 5),
    created_at           TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_suppliers_name ON suppliers(supplier_name);

-- 5. PRODUCTS
CREATE TABLE products (
    product_id      SERIAL PRIMARY KEY,
    sku             VARCHAR(30) NOT NULL UNIQUE,
    product_name    VARCHAR(150) NOT NULL,
    category        VARCHAR(50),
    unit_of_measure VARCHAR(10) NOT NULL DEFAULT 'EA',
    reorder_level   INTEGER NOT NULL DEFAULT 0 CHECK (reorder_level >= 0),
    standard_cost   NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (standard_cost >= 0),
    created_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_products_category ON products(category);

-- 6. WAREHOUSES
CREATE TABLE warehouses (
    warehouse_id    SERIAL PRIMARY KEY,
    warehouse_code  VARCHAR(10) NOT NULL UNIQUE,
    warehouse_name  VARCHAR(100) NOT NULL,
    location        VARCHAR(150),
    created_at      TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 7. INVENTORY
CREATE TABLE inventory (
    inventory_id      SERIAL PRIMARY KEY,
    product_id        INTEGER NOT NULL REFERENCES products(product_id),
    warehouse_id      INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    quantity_on_hand  NUMERIC(12,2) NOT NULL DEFAULT 0,
    average_cost      NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (average_cost >= 0),
    last_updated      TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_inventory_product_warehouse UNIQUE (product_id, warehouse_id)
);
CREATE INDEX idx_inventory_warehouse ON inventory(warehouse_id);

-- 8. SALES ORDERS
CREATE TABLE sales_orders (
    sales_order_id   SERIAL PRIMARY KEY,
    so_number        VARCHAR(20) NOT NULL UNIQUE,
    customer_id      INTEGER NOT NULL REFERENCES customers(customer_id),
    warehouse_id     INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    order_date       DATE NOT NULL DEFAULT CURRENT_DATE,
    status           VARCHAR(20) NOT NULL DEFAULT 'Draft'
                       CHECK (status IN ('Draft','Pending Approval','Confirmed','Delivered','Invoiced','Cancelled')),
    discount_percent NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (discount_percent BETWEEN 0 AND 100),
    total_amount     NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    created_by       INTEGER NOT NULL REFERENCES users(user_id),
    approved_by      INTEGER REFERENCES users(user_id)
);
CREATE INDEX idx_so_customer ON sales_orders(customer_id);
CREATE INDEX idx_so_status ON sales_orders(status);

-- 9. SALES ORDER LINES
CREATE TABLE sales_order_lines (
    line_id              SERIAL PRIMARY KEY,
    sales_order_id       INTEGER NOT NULL REFERENCES sales_orders(sales_order_id) ON DELETE CASCADE,
    product_id           INTEGER NOT NULL REFERENCES products(product_id),
    quantity             NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
    unit_price           NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    delivered_quantity   NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (delivered_quantity >= 0)
);
CREATE INDEX idx_sol_sales_order ON sales_order_lines(sales_order_id);
CREATE INDEX idx_sol_product ON sales_order_lines(product_id);

-- 10. PURCHASE ORDERS
CREATE TABLE purchase_orders (
    purchase_order_id  SERIAL PRIMARY KEY,
    po_number          VARCHAR(20) NOT NULL UNIQUE,
    supplier_id        INTEGER NOT NULL REFERENCES suppliers(supplier_id),
    warehouse_id       INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    order_date         DATE NOT NULL DEFAULT CURRENT_DATE,
    status             VARCHAR(20) NOT NULL DEFAULT 'Draft'
                          CHECK (status IN ('Draft','Pending Approval','Approved','Received','Invoiced','Cancelled')),
    total_amount       NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    created_by         INTEGER NOT NULL REFERENCES users(user_id),
    approved_by        INTEGER REFERENCES users(user_id)
);
CREATE INDEX idx_po_supplier ON purchase_orders(supplier_id);
CREATE INDEX idx_po_status ON purchase_orders(status);

-- 11. PURCHASE ORDER LINES
CREATE TABLE purchase_order_lines (
    line_id              SERIAL PRIMARY KEY,
    purchase_order_id    INTEGER NOT NULL REFERENCES purchase_orders(purchase_order_id) ON DELETE CASCADE,
    product_id           INTEGER NOT NULL REFERENCES products(product_id),
    quantity             NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
    unit_price           NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    received_quantity    NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (received_quantity >= 0)
);
CREATE INDEX idx_pol_purchase_order ON purchase_order_lines(purchase_order_id);
CREATE INDEX idx_pol_product ON purchase_order_lines(product_id);

-- 12. INVOICES
CREATE TABLE invoices (
    invoice_id          SERIAL PRIMARY KEY,
    invoice_number      VARCHAR(20) NOT NULL UNIQUE,
    invoice_type        VARCHAR(10) NOT NULL CHECK (invoice_type IN ('Sales','Purchase')),
    sales_order_id      INTEGER REFERENCES sales_orders(sales_order_id),
    purchase_order_id   INTEGER REFERENCES purchase_orders(purchase_order_id),
    customer_id         INTEGER REFERENCES customers(customer_id),
    supplier_id         INTEGER REFERENCES suppliers(supplier_id),
    invoice_date        DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date            DATE NOT NULL,
    total_amount        NUMERIC(12,2) NOT NULL CHECK (total_amount >= 0),
    outstanding_amount  NUMERIC(12,2) NOT NULL CHECK (outstanding_amount >= 0),
    status              VARCHAR(20) NOT NULL DEFAULT 'Unpaid'
                           CHECK (status IN ('Unpaid','Partially Paid','Paid','Exception')),
    CONSTRAINT chk_invoice_source CHECK (
        (invoice_type = 'Sales'    AND sales_order_id    IS NOT NULL AND purchase_order_id IS NULL AND customer_id IS NOT NULL) OR
        (invoice_type = 'Purchase' AND purchase_order_id IS NOT NULL AND sales_order_id    IS NULL AND supplier_id IS NOT NULL)
    )
);
CREATE INDEX idx_invoices_status ON invoices(status);
CREATE INDEX idx_invoices_customer ON invoices(customer_id);
CREATE INDEX idx_invoices_supplier ON invoices(supplier_id);

-- 13. INVOICE LINES
CREATE TABLE invoice_lines (
    invoice_line_id  SERIAL PRIMARY KEY,
    invoice_id       INTEGER NOT NULL REFERENCES invoices(invoice_id) ON DELETE CASCADE,
    product_id       INTEGER NOT NULL REFERENCES products(product_id),
    quantity         NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
    unit_price       NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    line_total       NUMERIC(12,2) NOT NULL CHECK (line_total >= 0)
);
CREATE INDEX idx_il_invoice ON invoice_lines(invoice_id);

-- 14. PAYMENTS
CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    payment_number  VARCHAR(20) NOT NULL UNIQUE,
    invoice_id      INTEGER NOT NULL REFERENCES invoices(invoice_id),
    payment_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    amount          NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    payment_method  VARCHAR(20) NOT NULL CHECK (payment_method IN ('Bank Transfer','Credit Card','Check','Cash')),
    direction       VARCHAR(10) NOT NULL CHECK (direction IN ('Inbound','Outbound')),
    recorded_by     INTEGER NOT NULL REFERENCES users(user_id)
);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);

-- 15. STOCK MOVEMENTS
CREATE TABLE stock_movements (
    movement_id               SERIAL PRIMARY KEY,
    product_id                INTEGER NOT NULL REFERENCES products(product_id),
    warehouse_id              INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    destination_warehouse_id  INTEGER REFERENCES warehouses(warehouse_id),
    movement_type             VARCHAR(20) NOT NULL CHECK (movement_type IN ('Receipt','Delivery','Transfer','Adjustment')),
    quantity                  NUMERIC(12,2) NOT NULL,
    reference_type            VARCHAR(30),
    reference_id              INTEGER,
    reason_code               VARCHAR(30) CHECK (reason_code IN ('Damage','Shrinkage','CountCorrection','Other') OR reason_code IS NULL),
    movement_date             TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT chk_adjustment_reason CHECK (
        movement_type <> 'Adjustment' OR reason_code IS NOT NULL
    ),
    CONSTRAINT chk_transfer_destination CHECK (
        (movement_type = 'Transfer' AND destination_warehouse_id IS NOT NULL) OR
        (movement_type <> 'Transfer')
    )
);
CREATE INDEX idx_sm_product_warehouse ON stock_movements(product_id, warehouse_id);
CREATE INDEX idx_sm_movement_type ON stock_movements(movement_type);

-- =========================================================
-- 11.1 SCHEMA EXTENSION — Missing Workflow Entities
-- =========================================================

-- 16. QUOTATIONS
CREATE TABLE quotations (
    quotation_id      SERIAL PRIMARY KEY,
    quotation_number  VARCHAR(20) NOT NULL UNIQUE,
    customer_id       INTEGER NOT NULL REFERENCES customers(customer_id),
    warehouse_id      INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    quotation_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    valid_until       DATE NOT NULL,
    status            VARCHAR(20) NOT NULL DEFAULT 'Open'
                         CHECK (status IN ('Open','Pending Approval','Accepted','Rejected','Expired','Converted')),
    discount_percent  NUMERIC(5,2) NOT NULL DEFAULT 0 CHECK (discount_percent BETWEEN 0 AND 100),
    total_amount      NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (total_amount >= 0),
    created_by        INTEGER NOT NULL REFERENCES users(user_id),
    approved_by        INTEGER REFERENCES users(user_id),
    CHECK (valid_until >= quotation_date)
);

-- 17. QUOTATION LINES
CREATE TABLE quotation_lines (
    quotation_line_id  SERIAL PRIMARY KEY,
    quotation_id       INTEGER NOT NULL REFERENCES quotations(quotation_id) ON DELETE CASCADE,
    product_id         INTEGER NOT NULL REFERENCES products(product_id),
    quantity           NUMERIC(12,2) NOT NULL CHECK (quantity > 0),
    unit_price         NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0)
);

-- 18. DELIVERY NOTES
CREATE TABLE delivery_notes (
    delivery_note_id  SERIAL PRIMARY KEY,
    dn_number         VARCHAR(20) NOT NULL UNIQUE,
    sales_order_id    INTEGER NOT NULL REFERENCES sales_orders(sales_order_id),
    warehouse_id      INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    delivery_date     DATE NOT NULL DEFAULT CURRENT_DATE,
    status            VARCHAR(20) NOT NULL DEFAULT 'Draft'
                         CHECK (status IN ('Draft','Delivered','Cancelled')),
    created_by        INTEGER NOT NULL REFERENCES users(user_id)
);

-- 19. DELIVERY NOTE LINES
CREATE TABLE delivery_note_lines (
    delivery_note_line_id  SERIAL PRIMARY KEY,
    delivery_note_id       INTEGER NOT NULL REFERENCES delivery_notes(delivery_note_id) ON DELETE CASCADE,
    sales_order_line_id    INTEGER NOT NULL REFERENCES sales_order_lines(line_id),
    product_id             INTEGER NOT NULL REFERENCES products(product_id),
    quantity_delivered     NUMERIC(12,2) NOT NULL CHECK (quantity_delivered > 0)
);

-- 20. PURCHASE REQUESTS
CREATE TABLE purchase_requests (
    purchase_request_id  SERIAL PRIMARY KEY,
    pr_number             VARCHAR(20) NOT NULL UNIQUE,
    warehouse_id          INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    is_system_generated   BOOLEAN NOT NULL DEFAULT FALSE,
    requested_by          INTEGER REFERENCES users(user_id),
    request_date          DATE NOT NULL DEFAULT CURRENT_DATE,
    status                VARCHAR(20) NOT NULL DEFAULT 'Open'
                             CHECK (status IN ('Open','Approved','Rejected','Ordered','Cancelled')),
    approved_by            INTEGER REFERENCES users(user_id),
    CONSTRAINT chk_pr_requester CHECK (requested_by IS NOT NULL OR is_system_generated = TRUE)
);

-- 21. PURCHASE REQUEST LINES
CREATE TABLE purchase_request_lines (
    purchase_request_line_id  SERIAL PRIMARY KEY,
    purchase_request_id       INTEGER NOT NULL REFERENCES purchase_requests(purchase_request_id) ON DELETE CASCADE,
    product_id                INTEGER NOT NULL REFERENCES products(product_id),
    quantity_requested        NUMERIC(12,2) NOT NULL CHECK (quantity_requested > 0)
);

-- 22. GOODS RECEIPTS
CREATE TABLE goods_receipts (
    goods_receipt_id   SERIAL PRIMARY KEY,
    grn_number         VARCHAR(20) NOT NULL UNIQUE,
    purchase_order_id  INTEGER NOT NULL REFERENCES purchase_orders(purchase_order_id),
    warehouse_id       INTEGER NOT NULL REFERENCES warehouses(warehouse_id),
    receipt_date       DATE NOT NULL DEFAULT CURRENT_DATE,
    status             VARCHAR(20) NOT NULL DEFAULT 'Completed'
                          CHECK (status IN ('Completed','Cancelled')),
    received_by        INTEGER NOT NULL REFERENCES users(user_id)
);

-- 23. GOODS RECEIPT LINES
CREATE TABLE goods_receipt_lines (
    goods_receipt_line_id  SERIAL PRIMARY KEY,
    goods_receipt_id       INTEGER NOT NULL REFERENCES goods_receipts(goods_receipt_id) ON DELETE CASCADE,
    purchase_order_line_id INTEGER NOT NULL REFERENCES purchase_order_lines(line_id),
    product_id             INTEGER NOT NULL REFERENCES products(product_id),
    quantity_received      NUMERIC(12,2) NOT NULL CHECK (quantity_received > 0)
);

-- =========================================================
-- 11.2 SCHEMA REFINEMENT — Link Existing Headers to New Source Documents
-- =========================================================

ALTER TABLE sales_orders ADD COLUMN quotation_id INTEGER REFERENCES quotations(quotation_id);

ALTER TABLE purchase_orders ADD COLUMN purchase_request_id INTEGER REFERENCES purchase_requests(purchase_request_id);

ALTER TABLE sales_orders DROP CONSTRAINT IF EXISTS sales_orders_status_check;
ALTER TABLE sales_orders ADD CONSTRAINT sales_orders_status_check
    CHECK (status IN ('Draft','Pending Approval','Confirmed','Partially Delivered','Delivered','Invoiced','Cancelled'));

ALTER TABLE purchase_orders DROP CONSTRAINT IF EXISTS purchase_orders_status_check;
ALTER TABLE purchase_orders ADD CONSTRAINT purchase_orders_status_check
    CHECK (status IN ('Draft','Pending Approval','Approved','Partially Received','Received','Invoiced','Cancelled'));
