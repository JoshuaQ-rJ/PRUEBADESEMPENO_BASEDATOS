

# simulacro_db

A practice project for working with **PostgreSQL**, built around a real-world
business case: purchasing, supplier, product, warehouse, and inventory
management for the company **RiwiSupply**.

The data comes from `Dataset_RiwiSupply_SUCIO.xlsx`, normalized into a
relational schema with foreign keys.

---
## Analysis and normalization
The initial state consists of a database containing incorrectly entered values—specifically, inconsistent spellings for the same destination.
The main issue is that attempting to modify a value would affect multiple linked entries; there are also dependencies involving non-essential data.
The transformations I performed include:
1. removing duplicates
2. correcting and cleaning the data
3. applying normalization standards

## Table of contents

1. [Requirements](#requirements)
2. [Quick start](#quick-start)
3. [Project structure](#project-structure)
4. [Data model](#data-model)
5. [Table descriptions](#table-descriptions)
6. [SQL files](#sql-files)
7. [Excel → database mapping](#excel--database-mapping)
8. [Connection](#connection)
9. [Resetting from scratch](#resetting-from-scratch)
10. [Troubleshooting](#troubleshooting)
11. [Important notes](#important-notes)

---

## Requirements

| Tool | Purpose |
|------|---------|
| [Docker](https://www.docker.com/) + Docker Compose | Run PostgreSQL 17 |
| pgAdmin, DBeaver, DataGrip, or `psql` | Run scripts and queries |
| Python + `openpyxl` *(optional)* | Regenerate `insert.sql` from the Excel file |

---

## Quick start

### Option A — Step by step

```bash
# 1. Clone or enter the project
cd prueba_base_datos_joshua

# 2. Start PostgreSQL
docker compose up -d

# 3. Create tables
psql -h localhost -p 5432 -U admin -d riwiprueba_postgres -f create_table.sql

# 5. Practice (open consultas.sql and run it section by section)
```

### Option B — All in one line

```bash
docker compose up -d && \
psql -h localhost -p 5432 -U admin -d riwiprueba_postgres -f db.sql && \

```

### Connection credentials

| Parameter | Value |
|-----------|-------|
| Host | `localhost` |
| Port | `5432` |
| Database | `riwiprueba_postgres` |
| User | `admin` |
| Password | `admin123` |

---

## Project structure

```
simulacro_db/
├── docker-compose.yml              # PostgreSQL 17 in Docker (documented)
├── db.sql                          # DDL: creates the 11 tables
├── insert.sql                      # DML: loads data from the Excel file
├── consultas.sql                   # SQL practice guide, levels 1–12 (basic → advanced)
├── Dataset_RiwiSupply_SUCIO.xlsx   # Original dataset with normalized sheets
└── README.md                       # Project documentation (this file)
```

### Required execution order

```
docker-compose.yml  →  db.sql  →  insert.sql  →  consultas.sql
     (infra)           (tables)    (data)          (practice)
```

---


---

---

## SQL files

### `create_table.sql` — Schema (DDL)

- Creates all **6 tables** in FK-dependency order
- Auto-incrementing `SERIAL` primary keys
- Foreign keys with `ON DELETE RESTRICT`
- `CHECK` constraint on `movimientos_inventario.tipo`: only `'ingreso'` (inbound) or `'egreso'` (outbound)
- Every table is documented with columns and relationships in comments

### `manipulation_data.sql` — Data (DML)

- **One `INSERT` per table** (bulk format with multiple `VALUES`)
- Sequential IDs starting at **1** in every table
- Products renumbered: Excel `101–108` → DB `1–8`
- Movements: `Entrada` → `ingreso`, `Salida` → `egreso`
- Wrapped in `BEGIN` / `COMMIT`
- `setval()` at the end to sync the `SERIAL` sequences

### `consultas.sql` — Learning path

| Level | Topic | Modifies data |
|-------|-------|----------------|
| 1 | SELECT, ORDER BY, LIMIT | No |
| 2 | WHERE, filters, NULL | No |
| 3 | JOINs | No |
| 4 | Aggregations, GROUP BY, HAVING | No |
| 5 | Subqueries | No |
| 6 | CASE WHEN | No |
| 7 | CTEs (WITH) | No |
| 8 | Window functions | No |
| 9 | Inventory queries | No |
| 10 | EXISTS, UNION, dates, auditing | No |
| 11 | Views (CREATE VIEW) | Creates views |
| 12 | Transactions (COMMIT, ROLLBACK, SAVEPOINT) | Some sections do |

---

## Excel → database mapping

Source: the **normalized** sheets in the Excel file (not the raw `Dataset_RiwiSupply` sheet).

| Excel sheet | SQL table | Notes |
|-------------|-----------|-------|
| paises | paises | Direct |
| ciudades | ciudades | Direct |
| categorias | categorias | Direct |
| subcategorias | subcategorias | Direct |
| unidades_de_medida | unidades_medida | Direct |
| bodegas | bodegas | Columns renamed |
| proveedores | proveedores | Columns renamed |
| productos | productos | IDs 101–108 → 1–8 |


---

## Connection

### psql (terminal)

```bash
psql -h localhost -p 5488 -U admin -d simulacro_db
```

Useful commands:

```sql
\dt                              -- list tables
\d compras                       -- describe a table's structure
\i db.sql                        -- run a script file
SELECT COUNT(*) FROM compras;    -- verify loaded data
```

### pgAdmin / DBeaver

1. New connection → PostgreSQL
2. Host `localhost`, Port `5488`
3. Database `simulacro_db`, User `admin`, Password `admin123`
4. Run the scripts in order: `db.sql` → `insert.sql` → `consultas.sql`

---

## Resetting from scratch

If you need to wipe everything and reload:

```bash
docker compose down -v          # removes the volume, including data
docker compose up -d
psql -h localhost -p 5488 -U admin -d simulacro_db -f db.sql
psql -h localhost -p 5488 -U admin -d simulacro_db -f insert.sql
```

Or, without deleting the volume, just drop the tables:

```sql
DROP SCHEMA public CASCADE;
CREATE SCHEMA public;
-- Then run db.sql and insert.sql
```

---

## Troubleshooting

| Error | Likely cause | Solution |
|-------|--------------|----------|
| `relation "compras" does not exist` | `db.sql` wasn't run | Run `db.sql` first |
| `duplicate key value violates unique constraint` | Data already loaded | Reset the schema (see above) |
| `connection refused` on port 5488 | Docker isn't running | `docker compose up -d` |
| FK violation on insert | Wrong order in `insert.sql` | Use the project's `insert.sql` as-is |
| `database "simulacro_db" does not exist` | Container hasn't started | `docker compose up -d` and wait a few seconds |
| Duplicate views in `consultas.sql` | Level 11 was re-run | Use `CREATE OR REPLACE VIEW` (already included) or `DROP VIEW` |

---

## Important notes

- **Pure PostgreSQL**: this project uses PostgreSQL 17 syntax, not MySQL.
- **Transactions**: in `consultas.sql` level 12, blocks ending in `COMMIT`
  modify data. Blocks ending in `ROLLBACK` are safe to practice with.
- **Views**: level 11 creates views (`v_proveedores_ciudad`, etc.). Remove
  them with the commented-out `DROP VIEW` statements at the end of that
  section if you want to clean up.
- **Security**: the credentials (`admin`/`admin123`) are for local
  development only. Do not use them in production.

---

## Stopping the environment

```bash
docker compose down          # stop the container (data persists)
docker compose down -v       # stop the container AND delete the data volume
```