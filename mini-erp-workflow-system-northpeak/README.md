# NorthPeak ERP Implementation Blueprint
### Order-to-Cash & Procure-to-Pay Case Study — Sales · Purchasing · Inventory

> A portfolio-grade ERP implementation case study, written the way a consulting team would deliver it: business process analysis, requirements, RBAC, a normalized PostgreSQL schema, sample data, and a test plan — all traceable end-to-end.

---

## 📌 Project Overview

**NorthPeak ERP Implementation Blueprint** simulates a real-world ERP rollout for *NorthPeak Outdoor Supply Co.*, a fictional outdoor-gear distributor. It covers the two business cycles that sit at the core of almost every trading/distribution company:

- **Order-to-Cash (O2C):** Quotation → Sales Order → Delivery Note → Invoice → Payment
- **Procure-to-Pay (P2P):** Purchase Request → Purchase Order → Goods Receipt → Supplier Invoice → Payment

The design is inspired by ERPNext architectural concepts (DocTypes, naming series, stock ledger, role-based workflows) without copying its documentation, and is built to double as a working PostgreSQL reference schema, not just a narrative case study.

## 🧩 Modules Covered

| Module | Covers |
|---|---|
| **Sales** | Customer management, Quotations, Sales Orders, Delivery Notes, Invoices, Payments |
| **Purchasing** | Supplier management, Purchase Requests, Purchase Orders, Goods Receipts, Supplier Invoices, Payments |
| **Inventory** | Item master, multi-warehouse stock, transfers, adjustments, moving-average valuation, stock ledger |

## ✨ Features

- AS-IS / TO-BE business process mapping with Mermaid flowcharts
- BPMN-style swimlane diagrams for O2C and P2P
- 38 traceable functional requirements (ID, Priority, Actor, Acceptance Criteria)
- Role-based access control matrix with segregation-of-duties design
- 23-table, 3NF-normalized PostgreSQL schema with full DDL (PKs, FKs, CHECK constraints, indexes)
- Recruiter-friendly seed dataset covering every table and every document relationship
- KPI-driven report/dashboard specifications (Sales Performance, Low Stock, Supplier Performance, AR Aging, etc.)
- 31 requirement-linked test cases
- A full Software Requirements Specification (SRS) tying every artifact together

## 📦 Deliverables

- [`docs/ERP_Case_Study_Documentation.md`](docs/ERP_Case_Study_Documentation.md) — the complete 18-section case study
- [`sql/schema.sql`](sql/schema.sql) — deployable PostgreSQL DDL
- [`sql/sample_data.sql`](sql/sample_data.sql) — seed data
- `diagrams/` — exported PNGs of every Mermaid diagram (ERD, BPMN, AS-IS/TO-BE flows)
- `tests/test_cases.md` — standalone QA test case table

## 🛠️ Tech Stack

| Layer | Choice |
|---|---|
| Database | PostgreSQL 14+ |
| Modeling / Diagrams | Mermaid (ER diagrams, flowcharts, BPMN-style swimlanes) |
| Documentation | Markdown |
| Conceptual Reference | ERPNext (architecture inspiration only — no code/doc reuse) |

## 📁 Folder Structure

```
NorthPeak-ERP-Implementation-Blueprint/
├── README.md
├── LICENSE
├── docs/
│   └── ERP_Case_Study_Documentation.md
├── sql/
│   ├── schema.sql
│   └── sample_data.sql
├── diagrams/
│   ├── erd.png
│   ├── o2c_bpmn.png
│   ├── p2p_bpmn.png
│   └── ... (AS-IS / TO-BE process flows)
├── images/
│   └── dashboard_mockup.png
└── tests/
    └── test_cases.md
```

*(See Section 17 of the case study for the fully annotated version of this structure.)*

## 🚀 How to Use

1. **Read the case study end-to-end:** start with `docs/ERP_Case_Study_Documentation.md` — it's written to be read top to bottom like a Blueprint deliverable.
2. **Stand up the schema locally:**
   ```bash
   createdb northpeak_erp
   psql -d northpeak_erp -f sql/schema.sql
   psql -d northpeak_erp -f sql/sample_data.sql
   ```
3. **Explore the diagrams:** every Mermaid block in the documentation renders natively on GitHub — no extra tooling needed to view the ERD, BPMN, or AS-IS/TO-BE flowcharts.
4. **Cross-check requirements against tests:** Section 7 (Functional Requirements) and Section 15 (Testing Scenarios) are written to trace to each other by ID.

## 👤 Author

Prepared as a self-directed portfolio project by an aspiring **ERP Functional Consultant / Business Analyst / Solution Architect**, demonstrating end-to-end ERP blueprint skills: process analysis, requirements engineering, RBAC design, PostgreSQL data modeling, and ERP documentation. See Section 18 of the case study for a full breakdown of the competencies this project is intended to evidence.

**Connect:** *(add your LinkedIn / GitHub / portfolio links here)*

---

*This is a fictional case study built for demonstration purposes. NorthPeak Outdoor Supply Co. is not a real company.*
