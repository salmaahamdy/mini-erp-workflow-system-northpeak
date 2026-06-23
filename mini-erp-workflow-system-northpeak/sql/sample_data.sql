-- =========================================================
-- REFERENCE / MASTER DATA
-- =========================================================

-- Roles (8 — kept in full; this is small, static lookup data)
INSERT INTO roles (role_id, role_name, description) VALUES
(1, 'Administrator', 'Full system access, user and master data governance'),
(2, 'Sales Executive', 'Creates quotations, sales orders, manages customers'),
(3, 'Sales Manager', 'Approves discounts and order cancellations'),
(4, 'Procurement Officer', 'Manages suppliers, purchase requests and purchase orders'),
(5, 'Warehouse Clerk', 'Executes goods receipts, deliveries, transfers, adjustments'),
(6, 'Inventory Manager', 'Maintains item master, approves stock adjustments and PRs'),
(7, 'Finance Officer', 'Manages invoicing, payments, AR/AP reporting'),
(8, 'Management', 'Executive oversight, approves high-value purchase orders');

-- Users (3)
INSERT INTO users (user_id, full_name, email, password_hash, role_id, is_active) VALUES
(1, 'Maria Chen',     'maria.chen@northpeak.com',     'hash_001', 1, TRUE),
(2, 'Jake Sullivan',  'jake.sullivan@northpeak.com',  'hash_002', 2, TRUE),
(3, 'Tom Whitfield',  'tom.whitfield@northpeak.com',  'hash_003', 5, TRUE);

-- Warehouses (2)
INSERT INTO warehouses (warehouse_id, warehouse_code, warehouse_name, location) VALUES
(1, 'DEN', 'Denver Distribution Center', 'Denver, CO'),
(2, 'RNO', 'Reno Distribution Center', 'Reno, NV');

-- Customers (3)
INSERT INTO customers (customer_id, customer_code, customer_name, contact_email, contact_phone, credit_limit, price_tier) VALUES
(1, 'CUST-001', 'Boulder Basecamp Outfitters', 'orders@boulderbasecamp.com', '303-555-0101', 15000, 'Wholesale'),
(2, 'CUST-002', 'Sierra Trail Supply',         'purchasing@sierratrail.com', '775-555-0102', 12000, 'Wholesale'),
(3, 'CUST-003', 'Wanderlust Gear Online',      'support@wanderlustgear.com', '720-555-0110', 5000,  'Retail');

-- Suppliers (3)
INSERT INTO suppliers (supplier_id, supplier_code, supplier_name, contact_email, contact_phone, payment_terms_days, rating) VALUES
(1, 'SUP-001', 'Pioneer Gear Works',     'accounts@pioneergear.com', '503-555-0202', 30, 4.20),
(2, 'SUP-002', 'Vertex Safety Gear',     'orders@vertexsafety.com',  '720-555-0210', 30, 4.80),
(3, 'SUP-003', 'Basecamp Cookware Ltd.', 'sales@basecampcw.com',     '312-555-0209', 30, 4.60);

-- Products (5)
INSERT INTO products (product_id, sku, product_name, category, unit_of_measure, reorder_level, standard_cost) VALUES
(1, 'TENT-2P',       'Alpine 2-Person Tent',    'Tents',         'EA', 15, 85.00),
(2, 'TENT-4P',       'Alpine 4-Person Tent',    'Tents',         'EA', 10, 125.00),
(3, 'BOOT-M-HIKE',   'Ridgeline Men''s Hiking Boot', 'Footwear', 'PR', 30, 70.00),
(4, 'CLIMB-HARNESS', 'Vertex Climbing Harness', 'Climbing Gear', 'EA', 12, 55.00),
(5, 'COOKSET-2P',    'Basecamp 2-Person Cookset', 'Cookware',    'EA', 18, 28.00);

-- INVENTORY
INSERT INTO inventory (product_id, warehouse_id, quantity_on_hand, average_cost) VALUES
(1, 1, 42, 85.00),  (1, 2, 18, 85.00),
(2, 1, 22, 125.00), (2, 2, 8,  125.00),
(3, 1, 90, 70.00),  (3, 2, 40, 70.00),
(4, 1, 30, 55.00),  (4, 2, 10, 55.00),
(5, 1, 48, 28.00),  (5, 2, 15, 28.00);

-- QUOTATIONS
INSERT INTO quotations (quotation_id, quotation_number, customer_id, warehouse_id, quotation_date, valid_until, status, discount_percent, total_amount, created_by, approved_by) VALUES
(1, 'QUO-1000', 1, 1, '2026-05-14', '2026-05-28', 'Converted', 0,  3050.00, 2, NULL),
(2, 'QUO-1001', 2, 1, '2026-05-15', '2026-05-29', 'Converted', 12, 484.00,  2, 1);

INSERT INTO quotation_lines (quotation_id, product_id, quantity, unit_price) VALUES
(1, 1, 10, 140.00),
(1, 3, 15, 110.00),
(2, 3, 5,  110.00);

-- SALES ORDERS
INSERT INTO sales_orders (sales_order_id, so_number, customer_id, warehouse_id, quotation_id, order_date, status, discount_percent, total_amount, created_by, approved_by) VALUES
(1, 'SO-2000', 1, 1, 1, '2026-05-15', 'Invoiced',  0,  3050.00, 2, NULL),
(2, 'SO-2001', 2, 1, 2, '2026-05-16', 'Confirmed', 12, 484.00,  2, 1);

INSERT INTO sales_order_lines (sales_order_id, product_id, quantity, unit_price, delivered_quantity) VALUES
(1, 1, 10, 140.00, 10),
(1, 3, 15, 110.00, 15),
(2, 3, 5,  110.00, 0);

-- DELIVERY NOTES
INSERT INTO delivery_notes (delivery_note_id, dn_number, sales_order_id, warehouse_id, delivery_date, status, created_by) VALUES
(1, 'DN-3000', 1, 1, '2026-05-20', 'Delivered', 3),
(2, 'DN-3001', 1, 1, '2026-05-21', 'Delivered', 3);

INSERT INTO delivery_note_lines (delivery_note_id, sales_order_line_id, product_id, quantity_delivered) VALUES
(1, 1, 1, 10),
(2, 2, 3, 15);

-- PURCHASE REQUESTS
INSERT INTO purchase_requests (purchase_request_id, pr_number, warehouse_id, is_system_generated, requested_by, request_date, status, approved_by) VALUES
(1, 'PR-4000', 2, TRUE, NULL, '2026-05-05', 'Ordered', 1),
(2, 'PR-4001', 2, TRUE, NULL, '2026-05-07', 'Ordered', 1);

INSERT INTO purchase_request_lines (purchase_request_id, product_id, quantity_requested) VALUES
(1, 2, 30),
(2, 5, 40);

-- PURCHASE ORDERS
INSERT INTO purchase_orders (purchase_order_id, po_number, supplier_id, warehouse_id, purchase_request_id, order_date, status, total_amount, created_by, approved_by) VALUES
(1, 'PO-1000', 1, 2, 1, '2026-05-06', 'Received', 2850.00, 1, NULL),
(2, 'PO-1001', 3, 2, 2, '2026-05-08', 'Partially Received', 960.00, 1, NULL);

INSERT INTO purchase_order_lines (purchase_order_id, product_id, quantity, unit_price, received_quantity) VALUES
(1, 2, 30, 95.00, 30),
(2, 5, 40, 24.00, 20);

-- GOODS RECEIPTS
INSERT INTO goods_receipts (goods_receipt_id, grn_number, purchase_order_id, warehouse_id, receipt_date, status, received_by) VALUES
(1, 'GRN-5000', 1, 2, '2026-05-09', 'Completed', 3),
(2, 'GRN-5001', 2, 2, '2026-05-10', 'Completed', 3);

INSERT INTO goods_receipt_lines (goods_receipt_id, purchase_order_line_id, product_id, quantity_received) VALUES
(1, 1, 2, 30),
(2, 2, 5, 20);

-- INVOICES
INSERT INTO invoices (invoice_id, invoice_number, invoice_type, sales_order_id, purchase_order_id, customer_id, supplier_id, invoice_date, due_date, total_amount, outstanding_amount, status) VALUES
(1, 'INV-S-6000', 'Sales', 1, NULL, 1, NULL, '2026-05-22', '2026-06-21', 3050.00, 0.00, 'Paid'),
(2, 'INV-P-7000', 'Purchase', NULL, 1, NULL, 1, '2026-05-10', '2026-06-09', 2850.00, 0.00, 'Paid');

INSERT INTO invoice_lines (invoice_id, product_id, quantity, unit_price, line_total) VALUES
(1, 1, 10, 140.00, 1400.00),
(1, 3, 15, 110.00, 1650.00),
(2, 2, 30, 95.00, 2850.00);

-- PAYMENTS
INSERT INTO payments (payment_id, payment_number, invoice_id, payment_date, amount, payment_method, direction, recorded_by) VALUES
(1, 'PAY-8000', 1, '2026-05-25', 3050.00, 'Bank Transfer', 'Inbound', 1),
(2, 'PAY-8001', 2, '2026-05-11', 2850.00, 'Bank Transfer', 'Outbound', 1);

-- STOCK MOVEMENTS
INSERT INTO stock_movements (product_id, warehouse_id, destination_warehouse_id, movement_type, quantity, reference_type, reference_id, reason_code, movement_date) VALUES
(2, 2, NULL, 'Receipt', 30, 'GoodsReceipt', 1, NULL, '2026-05-09 09:15:00'),
(5, 2, NULL, 'Receipt', 20, 'GoodsReceipt', 2, NULL, '2026-05-10 10:30:00'),
(1, 1, NULL, 'Delivery', -10, 'DeliveryNote', 1, NULL, '2026-05-20 14:00:00'),
(3, 1, NULL, 'Delivery', -15, 'DeliveryNote', 2, NULL, '2026-05-21 11:45:00');
