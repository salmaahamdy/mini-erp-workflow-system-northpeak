# NorthPeak ERP Implementation Blueprint

### Order-to-Cash & Procure-to-Pay Case Study — Sales · Purchasing · Inventory

> A portfolio-grade ERP implementation case study, written the way a consulting team would deliver it: business process analysis, requirements, RBAC, a normalized PostgreSQL schema, sample data, and a test plan — all traceable end-to-end.

---

## 📌 Project Overview

**NorthPeak ERP Implementation Blueprint** simulates a real-world ERP rollout for *NorthPeak Outdoor Supply Co.*, a fictional outdoor-gear distributor. It covers the two business cycles that sit at the core of almost every trading/distribution company:

* **Order-to-Cash (O2C):** Quotation → Sales Order → Delivery Note → Invoice → Payment
* **Procure-to-Pay (P2P):** Purchase Request → Purchase Order → Goods Receipt → Supplier Invoice → Payment

The design is inspired by ERPNext architectural concepts (DocTypes, naming series, stock ledger, role-based workflows) without copying its documentation, and is built to double as a working PostgreSQL reference schema, not just a narrative case study.

## 🧩 Modules Covered

| Module         | Covers                                                                                               |
| -------------- | ---------------------------------------------------------------------------------------------------- |
| **Sales**      | Customer management, Quotations, Sales Orders, Delivery Notes, Invoices, Payments                    |
| **Purchasing** | Supplier management, Purchase Requests, Purchase Orders, Goods Receipts, Supplier Invoices, Payments |
| **Inventory**  | Item master, multi-warehouse stock, transfers, adjustments, moving-average valuation, stock ledger   |

## ✨ Features

* AS-IS / TO-BE business process mapping with Mermaid flowcharts
* BPMN-style swimlane diagrams for O2C and P2P
* 38 traceable functional requirements (ID, Priority, Actor, Acceptance Criteria)
* Role-based access control matrix with segregation-of-duties design
* 23-table, 3NF-normalized PostgreSQL schema with full DDL (PKs, FKs, CHECK constraints, indexes)
* Recruiter-friendly seed dataset covering every table and every document relationship
* KPI-driven report/dashboard specifications (Sales Performance, Low Stock, Supplier Performance, AR Aging, etc.)
* 31 requirement-linked test cases
* A full Software Requirements Specification (SRS) tying every artifact together

## 📦 Deliverables

* [`docs/ERP_Case_Study_Documentation.md`](docs/ERP_Case_Study_Documentation.md) — the complete 18-section case study
* [`sql/schema.sql`](sql/schema.sql) — deployable PostgreSQL DDL
* [`sql/sample_data.sql`](sql/sample_data.sql) — seed data
* `diagrams/` — exported diagrams (ERD, BPMN, AS-IS/TO-BE process flows)
* `validation/` — ERPNext implementation and validation screenshots
* `tests/test_cases.md` — standalone QA test case table

## 🖥 ERPNext Functional Validation

To complement the implementation blueprint and PostgreSQL reference schema, the designed business processes were validated through hands-on configuration and execution within ERPNext v16 (Frappe Cloud Trial).

### Environment

| Component    | Value                        |
| ------------ | ---------------------------- |
| ERP Platform | ERPNext v16                  |
| Deployment   | Frappe Cloud Trial           |
| Company      | NorthPeak Outdoor Supply Co. |

### Master Data Configuration

The following master data records were configured:

* Company
* Warehouses

  * Denver DC
  * Reno Returns Hub
* Item Group

  * Outdoor Equipment
* Item Masters

  * TENT-001 – Alpine Expedition Tent
  * BAG-001 – Summit Trek Backpack
  * STOVE-001 – Titan Camp Stove
* Customer

  * Mountain Trail Retail
* Supplier

  * Summit Gear Manufacturing

### Procure-to-Pay (P2P) Validation

The procurement cycle was successfully executed and validated through ERPNext.

Implemented transactions:

* Purchase Order
* Purchase Receipt
* Purchase Invoice
* Supplier Payment Entry

Purchase Order quantities:

| Item     | Quantity |
| -------- | -------- |
| TENT-001 | 50 Units |
| BAG-001  | 30 Units |

Supplier payment was completed using a Payment Entry with **Wire Transfer** as the payment method.

### Order-to-Cash (O2C) Validation

The sales cycle was validated end-to-end.

Implemented transactions:

* Quotation
* Sales Order
* Delivery Note
* Sales Invoice
* Customer Payment Entry

Quotation details:

| Item      | Quantity |
| --------- | -------- |
| TENT-001  | 5 Units  |
| STOVE-001 | 2 Units  |

Additional discount applied:

* 10% on Grand Total

### Inventory Validation

Partial shipment was tested by delivering:

* TENT-001 → 3 Units
* STOVE-001 → 1 Unit

ERPNext inventory controls prevented further shipment when stock was unavailable in the selected warehouse.

To continue validation, inventory was replenished through a **Stock Entry (Material Receipt)** transaction.

Stock adjustment details:

| Item      | Quantity | Warehouse |
| --------- | -------- | --------- |
| STOVE-001 | 5 Units  | Denver DC |

Following inventory adjustment:

* Sales Invoice was generated
* Customer Payment Entry was completed

Customer payment amount:

**USD 2,241.00**

Validation screenshots are available under:

`validation/`

## 🛠️ Tech Stack

| Layer                   | Choice                                                       |
| ----------------------- | ------------------------------------------------------------ |
| Database                | PostgreSQL 14+                                               |
| Modeling / Diagrams     | Mermaid (ER diagrams, flowcharts, BPMN-style swimlanes)      |
| Documentation           | Markdown                                                     |
| ERP Validation Platform | ERPNext v16 (Frappe Cloud Trial)                             |
| Conceptual Reference    | ERPNext (architecture inspiration and functional validation) |

## 📁 Folder Structure

```text
NorthPeak-ERP-Implementation-Blueprint/
├── README.md
├── validation/
│   ├── 01_company.png
│   ├── ...
│   └── 19_customer_payment.png
├── docs/
│   └── ERP_Case_Study_Documentation.md
├── sql/
│   ├── schema.sql
│   └── sample_data.sql
├── diagrams/
│   ├── erd.svg
│   ├── o2c.svg
│   └── p2p.svg
└── tests/
    └── test_cases.md
```

## 📷 Validation Evidence

The following screenshots demonstrate successful execution and validation of ERPNext transactions.

| Business Process        | Screenshot                     |
| ----------------------- | ------------------------------ |
| Company Setup           | `01_company.png`               |
| Warehouse Configuration | `02_warehouse_denver.png`      |
| Warehouse Configuration | `03_warehouse_reno.png`        |
| Item Group              | `04_item_group.png`            |
| Alpine Expedition Tent  | `05_item_tent.png`             |
| Summit Trek Backpack    | `06_item_bag.png`              |
| Titan Camp Stove        | `07_item_stove.png`            |
| Customer Master         | `08_customer.png`              |
| Supplier Master         | `09_supplier.png`              |
| Purchase Order          | `10_purchase_order.png`        |
| Purchase Receipt        | `11_purchase_receipt.png`      |
| Purchase Invoice        | `12_purchase_invoice.png`      |
| Supplier Payment        | `13_supplier_payment.png`      |
| Customer Quotation      | `14_quotation.png`             |
| Sales Order             | `15_sales_order.png`           |
| Partial Delivery        | `16_delivery_note_partial.png` |
| Inventory Adjustment    | `17_stock_entry_stove.png`     |
| Sales Invoice           | `18_sales_invoice.png`         |
| Customer Payment        | `19_customer_payment.png`      |

Screenshots are stored under:

`validation/`

## 🚀 How to Use

1. **Read the case study end-to-end:** start with `docs/ERP_Case_Study_Documentation.md` — it's written to be read top to bottom like a Blueprint deliverable.

2. **Stand up the schema locally:**

```bash
createdb northpeak_erp
psql -d northpeak_erp -f sql/schema.sql
psql -d northpeak_erp -f sql/sample_data.sql
```

3. **Explore the diagrams:** every Mermaid block in the documentation renders natively on GitHub — no extra tooling needed to view the ERD, BPMN, or AS-IS/TO-BE flowcharts.

4. **Review ERP validation evidence:** screenshots demonstrating successful ERPNext execution can be found under `validation/`.

5. **Cross-check requirements against tests:** Section 7 (Functional Requirements) and Section 15 (Testing Scenarios) are written to trace to each other by ID.

## 🚀 Future Enhancements

Potential enhancements for future iterations include:

* Approval workflow for discounts exceeding 10%
* Role-based approval chains
* Automated email notifications
* Reorder point planning
* Custom dashboards and KPI widgets
* Multi-company validation scenarios

## 👤 Author

Prepared as a self-directed portfolio project by an aspiring **ERP Functional Consultant / Business Analyst / Solution Architect**, demonstrating end-to-end ERP blueprint skills: process analysis, requirements engineering, RBAC design, PostgreSQL data modeling, ERPNext functional validation, and ERP implementation documentation.

**Connect:**  
GitHub: https://github.com/salmaahamdy

---

*This is a fictional case study built for demonstration purposes. NorthPeak Outdoor Supply Co. is not a real company.*



