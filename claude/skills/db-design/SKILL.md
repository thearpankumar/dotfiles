---
name: db-design
description: Use when designing, writing or reviewing a PostgreSQL schema, data model, CREATE TABLE DDL or migration - identifying entities, splitting master vs transactional data, choosing keys and relationships, naming tables, columns and constraints, normalizing, sizing tables, or deciding what a microservice's schema may reference.
---

# Designing PostgreSQL Schemas

## Overview

These are house rules, not suggestions. Every table, column and constraint follows the conventions below exactly, even when another style looks reasonable. A design is done only when it matches the **Reference DDL** shape, passes the **Field checklist**, and comes with the **Design notes** listed at the end.

## Field checklist

Walk every table through this list before calling the design done.

| # | Item | Rule (section) |
|---|---|---|
| 1 | **Primary key** | Identity with an explicit seed; `int` for small sets, `bigint` for large sets (4) |
| 2 | **Foreign key** | Named, type matches the referenced PK, indexed (3, 4) |
| 3 | **Unique key** | Every natural/business key gets a named `UNIQUE` (4) |
| 4 | **Not null** | `NOT NULL` unless "unknown" is a real business state (4) |
| 5 | **Default value** | Set for status, flags, counters and timestamps (4) |
| 6 | **Check constraint** | Status lists, ranges, code formats, `text` length limits (4) |
| 7 | **Data type and precision** | Right type per column: `timestamptz`, `numeric(p,s)`, `text` + length check (6) |
| 8 | **Audit fields** | All four, in order, on every table (8) |
| 9 | **Naming conventions** | snake_case, plural tables, standard suffixes (8) |
| 10 | **Index** | Every FK, every frequent filter or sort, partial indexes for open rows (6) |
| 11 | **Full-text search** | Enable on columns users search by free text (6) |
| 12 | **Cascade delete** | Decide per FK: `RESTRICT` to master, `CASCADE` only to a transactional parent (3) |
| 13 | **Column comments** | `COMMENT ON` every table and every non-obvious column: units, meaning, allowed values (8) |

## 1. Entity Identification

List the nouns in the requirements. A noun becomes an entity when it has its own identity and attributes, and more than one instance of it exists. Otherwise it is an attribute.

| Kind | What it is | Examples |
|---|---|---|
| **A. Physical** (tangible) | Exists in the real world; can be seen, touched or counted | suppliers, materials, warehouses, vehicles, employees |
| **B. Conceptual** (intangible) | Exists only logically: an event, agreement, plan or classification | purchase orders, contracts, delivery schedules, price lists, accounts |

## 2. Master Data vs. Transactional Data

| | A. Master data | B. Transactional data |
|---|---|---|
| Describes | Core business entities (who / what) | Events involving those entities (what happened, when) |
| Change rate | Slow; updated occasionally | Generated continuously |
| Volume | Low (thousands) | High (millions), grows with time |
| Delete | Never hard-delete; `is_active boolean` | Kept for the retention period, then purged |
| Keys | Referenced by many tables | Holds FKs to master data |

- **Reference data** (codes such as country, currency or status) is small and static. Use a `CHECK (col IN (...))` or a small lookup table.
- **Snapshot values on the transaction.** A transaction copies the master values that must not change after the fact, such as `unit_price` or `uom` on an order line. Every other master value is reached through its FK.

## 3. Entity Relationships

| Cardinality | Implementation |
|---|---|
| 1:1 | FK on the dependent table, plus `UNIQUE` on that FK |
| 1:N | FK on the "many" side |
| M:N | Junction table (see naming) holding both FKs, plus `UNIQUE (a_id, b_id)` |

- **Optionality.** A mandatory relationship is a `NOT NULL` FK; an optional one is nullable.
- **`ON DELETE`.** Always state it.
  - Use `RESTRICT` for every FK that points at a master table, junction tables included: `supplier_materials.supplier_id` is `RESTRICT`. Master rows are deactivated, never deleted.
  - Use `CASCADE` only on an FK pointing at a transactional parent whose children mean nothing without it: order lines under an order, schedules under a line.

## 4. Database Constraints

- **Primary key.** Every table, junction tables included, has a surrogate identity `id` with an explicit seed: `GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1)`.
  - **Size the type to the set.** Use `int` for small sets that can never approach 2.1 billion rows over their lifetime: master and reference tables. Use `bigint` for large sets: transactional tables, logs, events, and anything that grows with time. When unsure, use `bigint`.
  - Every FK column has the same type as the PK it references (`int` FK to an `int` PK).
  - Never use `serial`; for new applications the PostgreSQL wiki says to use identity columns.
  - When a natural/business key exists (`supplier_code`, `order_number`), keep it as a named `UNIQUE` constraint.
- **Foreign key.**
  - References a PK or UNIQUE column with a matching type.
  - **Index every FK column.** PostgreSQL does not create these indexes automatically.
  - An FK column may skip its own index only when it is the leading column of a UNIQUE or other index on the same table.
- **Not null.** Every column is `NOT NULL` unless "unknown" or "not yet" is a real business state (`closed_at` on an open order). Optional FKs are nullable (section 3).
- **Default value.** Give a `DEFAULT` to status columns (initial state), boolean flags, counters (`0`) and timestamps (`now()`). Never default a value the caller must decide, such as an FK or an amount.
- **Check.** Use for domains: status lists, `quantity > 0`, code formats, and length limits on `text`.
- **Explicit names.** Write every constraint with an explicit `CONSTRAINT name`, never inline and unnamed.

## 5. Database Normalization

| Normal form | Requirement |
|---|---|
| 1NF | Atomic values, no repeating groups, unique rows |
| 2NF | 1NF compliance and no partial dependency on a composite key |
| 3NF | 2NF compliance and no transitive dependencies |
| 4NF | Eliminate independent multivalued dependencies |
| BCNF | Every determinant must be a candidate key |

- **Target.** Aim for 3NF or BCNF.
- **Denormalization** is allowed only as a deliberate snapshot (section 2) or a measured performance need. Note each case in the design notes.
- **Never** use comma-separated IDs or repeating columns (`phone1`, `phone2`).

## 6. Database Sizing and Scalability

1. **Estimate per table:** rows/year × retention years × row width (sum of column sizes + ~24 B tuple header). Add ~30–50% for page waste and bloat, then estimate indexes separately. Show the estimate in the design notes.
2. **Measure after a sample load** with `pg_table_size`, `pg_indexes_size` and `pg_total_relation_size`. Calibrate against the estimate.
3. **Types:**

   | Use | Not | Why |
   |---|---|---|
   | `bigint` identity keys on large sets | `int` | Avoids key-type migrations; `int` only for small sets (section 4) |
   | `timestamptz` | `timestamp` | A point in time, not a clock reading |
   | `numeric(p,s)` plus a currency column | `money`, `float` | Exact, and records the currency |
   | `text` plus `CHECK (length(...) <= n)` | arbitrary `varchar(n)` | Same storage; the limit is a rule you chose |

4. **Indexes.** Every FK column is indexed. Every frequent filter or sort gets an index. Use partial indexes for "open" rows (`WHERE status IN (...)`).
   - **Full-text search.** Enable it on columns users search by free text (names, descriptions, notes). Add a stored generated `search_vector` column and a GIN index on it:

     ```sql
     search_vector tsvector GENERATED ALWAYS AS (
         to_tsvector('english', coalesce(name, '') || ' ' || coalesce(description, ''))
     ) STORED,
     ...
     CREATE INDEX <table>_search_vector_idx ON <schema>.<table> USING gin (search_vector);
     ```

     Query with `WHERE search_vector @@ websearch_to_tsquery('english', $1)`. For "contains" or typo-tolerant search on short codes, use a `pg_trgm` GIN index instead. Do not add full-text search to columns that are only matched exactly.
5. **Partitioning.** Consider it only when a table is expected to reach hundreds of millions of rows, or when retention purges need to drop whole periods.
   - Range-partition by an immutable date.
   - The partition key must be part of the PK and of every UNIQUE constraint.
   - Indexes are per partition.
   - Below that size, do not partition.
6. **Retention.** For every transactional table, state the retention period and the purge method (batched `DELETE`, or `DROP PARTITION`).

## 7. Microservice-Based Database Architecture

1. Each microservice must interact only with its own schema.
2. One microservice must not directly access or modify another microservice's schema.
3. Cross-service communication should happen through APIs or other explicitly defined service communication mechanisms.
4. Avoid direct database-level dependencies between microservices.
5. Design schemas to support independent evolution and deployment.

**Applying this:**

- **No cross-schema references.** Never write a cross-schema FK, view, join or grant. One schema per service.
- **IDs owned by another service.** Store them as a plain column named like any FK (`warehouse_id`), with the owner's type and **no FK**. Validate them through the owner's API.
- **Local replica (optional).** If integrity checks or joins are needed locally, keep a replica table in your own schema, filled by the owner's events or API. Name it after the entity (`warehouses`) and use the owner's ID as `id`, not identity.
- **User references.** `created_by` and `updated_by` hold the identity provider's user ID, with no FK.

## 8. PostgreSQL Naming Conventions

All names are `snake_case` and lowercase, written in full: `purchase_order_id`, never `po_id`, `pol_` or `ds_`. Each name must fit in 63 bytes, PostgreSQL's identifier limit; longer names are silently truncated.

| Element | Convention | Example |
|---|---|---|
| Schema | snake_case, the service / bounded context | `order_management` |
| Table | snake_case, **plural** | `orders`, `purchase_order_lines` |
| Column | snake_case | `customer_id` |
| Primary key column | `id` | `id` |
| Foreign key column | `<referenced_entity_singular>_id` | `customer_id`, `purchase_order_id` |
| Junction table | `<entity1_singular>_<entity2_plural>` | `order_products`, `supplier_materials` |
| PK constraint | `<table>_pkey` | `orders_pkey` |
| FK constraint | `<table>_<column>_fkey` | `orders_customer_id_fkey` |
| Unique constraint | `<table>_<columns>_key` | `orders_order_number_key` |
| Check constraint | `<table>_<column>_check` | `orders_status_check` |
| Index | `<table>_<columns>_idx` | `orders_customer_id_idx` |
| Boolean column | `is_` / `has_` prefix | `is_active` |
| Timestamp / date column | `_at` for `timestamptz`, `_date` for `date` | `closed_at`, `need_date` |

- **Suffixes.** These match PostgreSQL's own auto-generated suffixes (`_pkey`, `_fkey`, `_key`, `_check`, `_idx`), so explicit and generated names never clash in style.
- **Shortening.** When a name exceeds 63 bytes, shorten the column part, never the table part.

### Audit fields

Every table ends with these four columns, in this order:

```sql
created_at  timestamptz NOT NULL DEFAULT now(),
created_by  text        NOT NULL,             -- user/service id from the identity provider, no FK
updated_at  timestamptz NOT NULL DEFAULT now(),
updated_by  text        NOT NULL
```

- **Keeping `updated_at` current.** The application, or one shared `BEFORE UPDATE` trigger, sets it on every update; the `DEFAULT` covers only inserts.
- **Soft delete.** Add `deleted_at timestamptz` only if the table needs it. Master data uses `is_active` instead.

### Column comments

Write `COMMENT ON TABLE` for every table and `COMMENT ON COLUMN` for every column whose meaning is not obvious from its name: units (`weight_kg`), currency, allowed values, and where an external ID comes from. Comments ship in the same migration as the table.

## Reference DDL

```sql
CREATE SCHEMA procurement;

CREATE TABLE procurement.suppliers (            -- master, physical, small set: int key
    id             int         GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1),
    supplier_code  text        NOT NULL,
    name           text        NOT NULL,
    is_active      boolean     NOT NULL DEFAULT true,
    search_vector  tsvector    GENERATED ALWAYS AS (to_tsvector('english', coalesce(name, ''))) STORED,
    created_at     timestamptz NOT NULL DEFAULT now(),
    created_by     text        NOT NULL,
    updated_at     timestamptz NOT NULL DEFAULT now(),
    updated_by     text        NOT NULL,
    CONSTRAINT suppliers_pkey PRIMARY KEY (id),
    CONSTRAINT suppliers_supplier_code_key UNIQUE (supplier_code)
);
CREATE INDEX suppliers_search_vector_idx ON procurement.suppliers USING gin (search_vector);
COMMENT ON TABLE  procurement.suppliers IS 'Master list of suppliers; deactivate with is_active, never delete.';
COMMENT ON COLUMN procurement.suppliers.supplier_code IS 'Business key from the ERP supplier master.';

CREATE TABLE procurement.purchase_orders (      -- transactional, conceptual, large set: bigint key
    id            bigint      GENERATED ALWAYS AS IDENTITY (START WITH 1 INCREMENT BY 1),
    order_number  text        NOT NULL,
    supplier_id   int         NOT NULL,         -- matches suppliers.id type
    warehouse_id  uuid        NOT NULL,         -- owned by inventory service: no FK, validated via API
    status        text        NOT NULL DEFAULT 'draft',
    created_at    timestamptz NOT NULL DEFAULT now(),
    created_by    text        NOT NULL,
    updated_at    timestamptz NOT NULL DEFAULT now(),
    updated_by    text        NOT NULL,
    CONSTRAINT purchase_orders_pkey PRIMARY KEY (id),
    CONSTRAINT purchase_orders_order_number_key UNIQUE (order_number),
    CONSTRAINT purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id)
        REFERENCES procurement.suppliers (id) ON DELETE RESTRICT,
    CONSTRAINT purchase_orders_status_check CHECK (status IN ('draft', 'issued', 'closed', 'cancelled'))
);
CREATE INDEX purchase_orders_supplier_id_idx  ON procurement.purchase_orders (supplier_id);
CREATE INDEX purchase_orders_warehouse_id_idx ON procurement.purchase_orders (warehouse_id);
```

A junction table follows the same shape:
- **Name:** `supplier_materials`.
- **Columns:** `id`, `supplier_id`, `material_id`, the relationship's own attributes, then the audit fields.
- **Constraints:** `supplier_materials_supplier_id_material_id_key UNIQUE (supplier_id, material_id)`, plus an index on `material_id`.

## Design notes

Every schema design delivers:

1. **Entity table:** each entity's classification as physical/conceptual and master/transactional/reference.
2. **Relationships:** cardinality and `ON DELETE` for each one.
3. **Cross-service references:** how each is handled (section 7).
4. **Normalization:** the normal form reached, and each deliberate denormalization.
5. **Sizing:** a row/size estimate per large table, the retention and purge method, and the partitioning decision.

## Common Mistakes

| Mistake | Fix |
|---|---|
| Singular table names (`supplier`) | Plural (`suppliers`) |
| `supplier_id` as the table's own PK | `id`; `supplier_id` is the FK name elsewhere |
| Abbreviations (`po_id`, `pol_material_ix`) | Full words, standard suffixes |
| Inline unnamed `PRIMARY KEY` / `REFERENCES` / `CHECK` | `CONSTRAINT <name> ...` |
| Only `created_at` / `updated_at` | All four audit fields |
| FK into another service's schema | Plain ID column, or a local replica |
| FK column without an index | `CREATE INDEX <table>_<col>_idx` |
| `ON DELETE CASCADE` from a master table (e.g. junction → `suppliers`) | `RESTRICT`; deactivate master rows with `is_active` |
| `bigint` FK pointing at an `int` PK (or the reverse) | FK type matches the referenced PK |
| `int` key on a transactional or log table | `bigint`; `int` only for small sets |
| `LIKE '%word%'` on free-text columns | `search_vector` + GIN index (section 6) |
| No comments on tables or unit-bearing columns | `COMMENT ON TABLE` / `COMMENT ON COLUMN` |
