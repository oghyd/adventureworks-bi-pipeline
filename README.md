# Business Intelligence & Data Warehousing — Project (Labs 1–3)

A complete end-to-end Business Intelligence pipeline built on the Microsoft BI stack: relational data warehouse, ETL packages, slowly changing dimensions, multidimensional OLAP cube, and a paginated report.

This project rebuilds the entire BI stack from scratch around the AdventureWorks sample data, with a custom-designed warehouse (`sample_dw`) as the analytical target.

---

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Setup — Step by Step](#setup--step-by-step)
- [Running the Labs](#running-the-labs)
- [SQL Scripts Reference](#sql-scripts-reference)
- [Known Issues & Fixes](#known-issues--fixes)
- [Key Concepts (Q&A Summary)](#key-concepts-qa-summary)
- [Publishing to GitHub from Windows](#publishing-to-github-from-windows)
- [License & Acknowledgements](#license--acknowledgements)

---

## Overview

The project consists of three labs, each progressively building on the previous one:

| Lab | Focus | Output |
|-----|-------|--------|
| **Lab 1** | Schema design + first SSIS package + custom data warehouse | `sample_dw` (empty), `flatfile.dtsx`, `Loop_files.dtsx` populating `NewFactCurrencyRate` |
| **Lab 2** | Loading dimensions and facts + Slowly Changing Dimensions | `load_by_SSIS.dtsx`, `SCD_Customers.dtsx`, fully populated `sample_dw` |
| **Lab 3** | OLAP cube + paginated report | `SSAS_InternetSalesCube`, `SSRS_InternetSalesReport` |

The end deliverable is a multi-layered data product: a relational warehouse for storage, a multidimensional cube for ad-hoc analysis, and a paginated report for human consumption.

---

## Architecture

```
┌─────────────────────┐                               ┌──────────────────────────┐
│ AdventureWorks      │                               │ stg.CustomerInformation  │
│   2022 (OLTP)       │                               │ (staging in sample_dw)   │
└──────────┬──────────┘                               └────────────┬─────────────┘
           │                                                       │
           │ (Lab 1, Lab 2)                                        │ (Lab 2 SCD)
           ▼                                                       ▼
┌─────────────────────┐    SSIS packages       ┌──────────────────────────────┐
│ AdventureWorksDW    │ ───────────────────▶   │      sample_dw (custom DW)    │
│   2022 (DW)         │                        │  Customers, Products,         │
└──────────┬──────────┘                        │  Dates, InternetSales         │
           │                                   └──────────────┬────────────────┘
           │ (Lab 3 cube source)                              │
           ▼                                                  │
┌──────────────────────────────────────┐                      │
│ SSAS_InternetSalesCube                │                      │
│ (SSAS Multidimensional)               │                      │
│ Cube on AdventureWorksDW2022          │                      │
└──────────────┬───────────────────────┘                      │
               │                                              │
               ▼                                              │
┌──────────────────────────────────────┐                      │
│ SSRS_InternetSalesReport              │                      │
│ (paginated report on the cube)        │                      │
└──────────────────────────────────────┘                      │
                                                              │
                          (warehouse used by SCD logic + future reports)
```

**Why two warehouses?**
- `AdventureWorksDW2022` is used as a *source* by Lab 3 (the cube reads it) and by Lab 2's loading queries.
- `sample_dw` is the project's *own* warehouse, designed from scratch with deliberate trade-offs (star schema, simple recovery, pre-allocated files, custom surrogate-key strategy). Lab 2 populates it. Lab 3 *could* be rebuilt against `sample_dw` instead; the lab uses AdventureWorks for convenience.

---

## Project Structure

```
projectBIDwH2526/
│
├── README.md                              # This file
│
├── LABS/                                  # Original lab handouts
│   ├── Lab0.pdf
│   ├── Lab1.pdf
│   ├── Lab2.pdf
│   └── Lab3.pdf
│
├── PROJECT/                               # All Visual Studio projects
│   ├── flatfile_extraction/               # SSIS project (Labs 1 & 2)
│   │   ├── flatfile.dtsx                  # Lab 1 B — single-file load
│   │   ├── Loop_files.dtsx                # Lab 1 C — Foreach Loop
│   │   ├── load_by_SSIS.dtsx              # Lab 2 A — load all dims + fact
│   │   └── SCD_Customers.dtsx             # Lab 2 B — SCD Type 1, Type 2, soft-delete
│   │
│   ├── SSAS_InternetSalesCube/            # SSAS Multidimensional project (Lab 3 A)
│   │   ├── SSAS_InternetSalesCube.dwproj
│   │   ├── Adventure Works DW2022.ds      # Data source
│   │   ├── Adventure Works DW2022.dsv     # Data source view
│   │   ├── Dim Date.dim                   # Dimensions
│   │   ├── Dim Customer.dim
│   │   ├── Dim Product.dim
│   │   ├── Dim Geography.dim
│   │   └── InternetSalesCube.cube         # The cube
│   │
│   └── SSRS_InternetSalesReport/          # SSRS Report project (Lab 3 B)
│       ├── SSRS_InternetSalesReport.rptproj
│       ├── InternetSalesCubeDS.rds        # Shared data source pointing at cube
│       └── InternetSalesByCountryAndYear.rdl
│
├── Sample Data/                           # Flat-file inputs for Lab 1
│   ├── SampleCurrencyData.txt             # Lab 1 Section B input
│   └── Currency_*.txt                     # Lab 1 Section C input (12 files)
│
└── scripts/                               # All SQL scripts (see reference below)
    ├── create_DataWarehouse.sql
    ├── create_stagingtable_2024.sql
    ├── Lab1_*.sql
    └── Lab2_*.sql
```

---

## Prerequisites

This project runs on **Windows only** (the Microsoft BI stack does not support macOS or Linux natively).

| Tool | Version | Purpose |
|------|---------|---------|
| **SQL Server 2022 Developer** | 2022 (free) | Database Engine + SSAS in **Multidimensional mode** |
| **SSMS 22** or later | 22 | Database management |
| **Visual Studio 2022 / 2026** | latest | IDE for SSIS, SSAS, SSRS projects |
| **Visual Studio extension: SSIS** | latest | Integration Services design |
| **Visual Studio extension: SSAS** | latest | Analysis Services design |
| **Visual Studio extension: SSRS** | latest | Reporting Services design |
| **SQL Server Reporting Services** | 2022 | SSRS server (separate installer) |
| **Git for Windows** | latest | Version control (only for the GitHub publishing step) |

### Sample databases to restore

| Database | Purpose |
|----------|---------|
| **AdventureWorks2022** | OLTP source (used in Lab 1 Section A.1 only) |
| **AdventureWorksDW2022** | Pre-built DW (source for all loads in Labs 2 and 3) |

Both are available as `.bak` files at: <https://github.com/microsoft/sql-server-samples/releases/tag/adventureworks>.

---

## Setup — Step by Step

### 1. Install SQL Server with SSAS in Multidimensional mode

Download the SQL Server 2022 Developer Edition installer. During Feature Selection, check at minimum:
- ✅ Database Engine Services
- ✅ Analysis Services
- ✅ Integration Services

When prompted on the **Analysis Services Configuration** screen, select **Multidimensional and Data Mining Mode** (the first radio button) — *not* Tabular. The SSAS cube in Lab 3 requires multidimensional mode.

> ⚠️ **Common gotcha:** if you accidentally install in Tabular mode, you'll need to reinstall SSAS, or install a second SSAS named instance in Multidimensional mode and target it from VS.

### 2. Install SSMS

Run the SSMS installer from <https://learn.microsoft.com/en-us/ssms/install/install>. SSMS runs as part of Visual Studio's installer in version 21+.

### 3. Install Visual Studio + extensions

Install Visual Studio 2022 or 2026 Community (free). Then install the three BI extensions from the Visual Studio Marketplace:

- **SSIS:** [Microsoft Data Tools – Integration Services](https://marketplace.visualstudio.com/items?itemName=SSIS.MicrosoftDataToolsIntegrationServices)
- **SSAS:** [Analysis Services Modeling Projects](https://marketplace.visualstudio.com/items?itemName=ProBITools.MicrosoftAnalysisServicesModelingProjects-18855)
- **SSRS:** [Reporting Services Projects](https://marketplace.visualstudio.com/items?itemName=ProBITools.MicrosoftReportProjectsforVisualStudio-18001)

### 4. Restore AdventureWorks databases

Download `AdventureWorks2022.bak` and `AdventureWorksDW2022.bak` from the link above. Move both files into SQL Server's Backup folder:

```
C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\Backup\
```

(Adjust `MSSQL16` to match your SQL Server version.)

In SSMS:
1. Right-click **Databases** → **Restore Database**
2. **Source: Device** → Add → select the `.bak` file → OK
3. Click **OK** to perform the restore
4. Repeat for the second backup

### 5. Build the custom warehouse

In SSMS, open and run `scripts/create_DataWarehouse.sql` connected to `master`. This creates:
- The `sample_dw` database with pre-allocated file sizes
- Four tables: `Customers`, `Products`, `Dates`, `InternetSales`
- All necessary primary keys and foreign-key relationships

### 6. Configure SSRS

Open **Report Server Configuration Manager** → connect to your machine → configure each section in order:
- Service Account → keep default
- Web Service URL → Apply (default)
- **Database** → Click **Change Database** → Create new → name `ReportServer`
- Web Portal URL → Apply (default)

Verify SSRS works by browsing to `http://localhost/Reports` — you should see the empty SSRS portal.

---

## Running the Labs

### Lab 1 — SSIS Foundations

Open `PROJECT/flatfile_extraction/flatfile_extraction.sln` in Visual Studio.

**Section B — single file load:**
1. Open `flatfile.dtsx`
2. Update the Flat File Connection Manager to point at `Sample Data/SampleCurrencyData.txt`
3. Press **F5** to execute. Expected: `NewFactCurrencyRate` ends with 1,097 rows.

**Section C — loop over multiple files:**
1. Open `Loop_files.dtsx`
2. Update the Foreach Loop's folder to your `Sample Data/` path
3. Run `scripts/Lab1_C0_TruncateDestinationTable.sql` to clear the destination first
4. Press **F5**. Expected: 13,532 rows total (12 files × ~1,097 rows each)
5. Verify VEB-specific count with `scripts/Lab1_C8_VEBRowCount.sql`

### Lab 2 — Loading + SCD

**Section A — initial load:**
1. Open `load_by_SSIS.dtsx` (in the same SSIS project)
2. Verify the connection managers point at your local SQL Server (`localhost.AdventureWorksDW2022` and `localhost.sample_dw`)
3. Run `scripts/Lab2_A2.0_ResetDestination.sql` to clear and reseed all four tables
4. Press **F5**. Expected counts:
   - Customers: 18,484
   - Products: ~397
   - Dates: 3,652
   - InternetSales: ~60,398

**Section B — SCD:**
1. Run `scripts/Lab2_B1.1_ValidFromValidTo.sql` to add SCD metadata columns and drop the unique constraint
2. Run `scripts/create_stagingtable_2024.sql` to build `stg.CustomerInformation`
3. Open `SCD_Customers.dtsx` → press **F5**
4. To test change detection, run `scripts/Lab2_B2_StagingChangesApplied.sql` (modifies three customers in staging)
5. Press **F5** again — observe row counts on the SCD branches
6. Verify with `scripts/Lab2_B2_SCDVerification.sql`
7. To test deletion handling, run `scripts/Lab2_B2_SimulateDeletion.sql`, then run the package again
8. Verify with `scripts/Lab2_B22_DeletedCustomersExpired.sql`

### Lab 3 — Cube + Report

**Cube deployment:**
1. Open `PROJECT/SSAS_InternetSalesCube/SSAS_InternetSalesCube.sln`
2. Right-click project → Properties → Deployment → confirm Server is your SSAS instance (likely `localhost` or `localhost\MSSQLSERVER2022`)
3. Right-click project → **Deploy**
4. The cube takes ~1–3 minutes to deploy and process

**Report:**
1. Open `PROJECT/SSRS_InternetSalesReport/SSRS_InternetSalesReport.sln`
2. Verify the data source `InternetSalesCubeDS.rds` points at the deployed cube
3. Open `InternetSalesByCountryAndYear.rdl` → click the **Preview** tab

---

## SQL Scripts Reference

All SQL scripts live in `scripts/`. They are organized by lab and execution order:

### Setup scripts (run once, in order)

| Script | Purpose |
|--------|---------|
| `create_DataWarehouse.sql` | Creates `sample_dw` with all four tables, PKs, FKs |
| `create_stagingtable_2024.sql` | Creates `stg.CustomerInformation` from `AdventureWorksDW2022.DimCustomer` joined with `DimGeography` |

### Lab 1 verification scripts

| Script | When to run |
|--------|-------------|
| `Lab1_A1_ProductsPerRegion..sql` | Section A.1 — eight-join query against AdventureWorks2022 (OLTP) |
| `Lab1_B8_PackageExecutedGreen.sql` | After running `flatfile.dtsx` — counts rows in `NewFactCurrencyRate` |
| `Lab1_C0_TruncateDestinationTable.sql` | Before running `Loop_files.dtsx` — clears `NewFactCurrencyRate` |
| `Lab1_C8_VEBRowCount.sql` | After loop run — verifies VEB-specific row count |

### Lab 2 verification scripts

| Script | When to run |
|--------|-------------|
| `Lab2_A1_InsertRowsAffected.png.sql` | Section A.1 — initial customer load via SSMS |
| `Lab2_A1_CustomersDataPreview.sql` | Section A.1 — verifies the 18,484 rows look correct |
| `Lab2_A2.0_ResetDestination.sql` | Before running `load_by_SSIS.dtsx` — clears all tables and reseeds IDENTITY counters |
| `Lab2_B1.1_ValidFromValidTo.sql` | Section B.1 — adds `ValidFrom`/`ValidTo` and drops unique constraint |
| `Lab2_B2_BeforeState.sql` | Snapshot of the three customers about to be modified |
| `Lab2_B2_StagingChangesApplied.sql` | Modifies three staging rows (Type 1 + 2 Type 2 changes) |
| `Lab2_B2_CheckingChanges.sql` | Verifies the staging changes were applied |
| `Lab2_B2_SCDVerification.sql` | After SCD package run — confirms row counts and history |
| `Lab2_B2_RealoadInternetSales.sql` | Reloads `InternetSales` after SCD changes (filters to current customers only) |
| `Lab2_B2_SimulateDeletion.sql` | Deletes three customers from staging to test soft-delete logic |
| `Lab2_B22_DeletedCustomersExpired.sql` | After running deletion historization — confirms `CurrentFlag = 0` and `ValidTo` set |

> 💡 **Tip:** to make the script names sortable in a file explorer, the project uses prefixes that match the lab and section (e.g., `Lab2_B2_*`). They are designed to be opened in SSMS and executed individually.

---

## Known Issues & Fixes

These are real problems encountered during the project, with the fixes that worked.

### Issue 1: SQL Server 2025 SSAS Standard Developer edition not recognized

**Symptom:**
```
The current edition 'StandardDeveloper64' of the target SQL Server Analysis Services 
instance is not supported by the client.
```

**Cause:** SQL Server 2025's Standard Developer edition is a new SKU that current AMO/ADOMD client libraries don't recognize.

**Fix:** Install a second SSAS instance using SQL Server 2022 Developer in Multidimensional mode:
1. Run the SQL Server 2022 installer
2. Choose **Perform a new installation**
3. Feature Selection: only Analysis Services
4. Instance Configuration: **Named instance** → `MSSQLSERVER2022`
5. Analysis Services Configuration: **Multidimensional mode**
6. In VS: Project Properties → Deployment → Server: `localhost\MSSQLSERVER2022`

### Issue 2: SSAS service can't read source DB

**Symptom:**
```
Login failed for user 'NT SERVICE\MSOLAP$MSSQLSERVER2022'
```

**Cause:** The new SSAS service account has never been granted access to the source database.

**Fix:** In SSMS connected to the **Database Engine**:
```sql
USE master;
CREATE LOGIN [NT SERVICE\MSOLAP$MSSQLSERVER2022] FROM WINDOWS;

USE AdventureWorksDW2022;
CREATE USER [NT SERVICE\MSOLAP$MSSQLSERVER2022] FOR LOGIN [NT SERVICE\MSOLAP$MSSQLSERVER2022];
ALTER ROLE db_datareader ADD MEMBER [NT SERVICE\MSOLAP$MSSQLSERVER2022];
```

### Issue 3: `CREATE DATABASE` access denied (operating system error 5)

**Symptom:**
```
Directory lookup for the file ... failed with the operating system error 5 (Access is denied).
```

**Cause:** SQL Server's service account can't write to user folders like Desktop.

**Fix:** Don't specify explicit `FILENAME` paths in `CREATE DATABASE` — let SQL Server use its default data folder. The included `create_DataWarehouse.sql` already does this; size pre-allocation is then applied via `ALTER DATABASE MODIFY FILE`.

### Issue 4: SCD wizard inserts duplicates

**Symptom:**
```
Violation of UNIQUE KEY constraint 'UQ_Customers_BusinessKey'
```

**Cause:** The SCD wizard expects an empty target dimension on first run.

**Fix:** Wipe `Customers` before running the SCD package for the first time, and drop the unique constraint (since Type 2 SCD requires multiple rows to share the same business key). The `Lab2_B1.1_ValidFromValidTo.sql` script handles this.

### Issue 5: Foreign-key violation when reloading InternetSales

**Symptom:**
```
The INSERT statement conflicted with the FOREIGN KEY constraint
```

**Cause:** The fact table references customer surrogate keys that don't exist after a reset.

**Fix:** Always re-load dimensions before facts. The `Lab2_B2_RealoadInternetSales.sql` script filters the source query with `WHERE C.ValidTo IS NULL` to ensure each fact row joins to exactly the current customer record.

---

## Key Concepts (Q&A Summary)

A condensed reference of the questions answered across the labs.

### Lab 1
- **Star vs snowflake:** A star fully denormalizes all dimensions into single tables. A snowflake normalizes hierarchies (e.g., Product → Subcategory → Category). Stars favor read performance; snowflakes save storage.
- **Lookup full vs partial cache:** Full cache pre-loads the entire reference table into RAM (best for small dims). Partial cache queries on demand (best for large dims).
- **Foreach Loop file matching:** A file is processed if it sits in the configured folder, matches the file mask (`Currency_*.txt`), and isn't in a subfolder.
- **Surrogate key methods:** (1) `IDENTITY(1,1)` auto-generates sequential integers. (2) Preserved natural key — keep the source's existing key (e.g., `DateKey = 20050701`).
- **Why denormalize?** Fewer joins, simpler queries, faster reads, better OLAP alignment. Trade: storage redundancy (acceptable in DW workloads).

### Lab 2
- **Data Flow vs SQL Task:** Data flows are visually auditable, show row counts at every stage, and support heterogeneous sources/destinations. SQL tasks are opaque strings limited to one connection.
- **Why dimensions before facts?** Foreign-key violations otherwise — every fact row references dimension surrogate keys that don't yet exist.
- **SCD insertion vs update:** New customers route through "New Output" (INSERT). Type 1 changes route through "Changing Attribute Updates" (UPDATE in place). Type 2 changes route through "Historical Attribute Inserts" (mark old row expired + INSERT new row).
- **Soft deletion:** Deleted source rows are not removed from the dimension. Their `ValidTo` is set and `CurrentFlag` flipped to 0. Old facts still resolve correctly.

### Lab 3
- **DSV scope:** A single DSV can span multiple data sources (the first becoming primary). Multiple DSVs can sit on the same source. DSV changes are metadata only — they don't affect the underlying database.
- **Geography on Customer dim:** Yes, possible because `DimCustomer` has an FK to `DimGeography`. Advantages: fewer dimensions to traverse, single drilldown hierarchy, better cube performance.
- **Cube wizard's measure-group suggestion:** Heuristic-based (looks for `Fact*` naming and outgoing FKs). Not always perfect — verify each candidate has aggregatable numeric columns.
- **Two ways to browse a cube:** (1) Dimension Designer's Browser tab — single dimension only. (2) Cube Designer's Browser tab — pivot-table interface with measures and multiple dimensions.

---

## Publishing to GitHub from Windows

You have Git installed; the steps below assume Git Bash, PowerShell, or any Windows terminal will work.

### 1. Decide on repository structure

**Recommendation: a single repository** containing all three projects + scripts + the report. Reasons:
- The labs are interdependent (Lab 2 builds on Lab 1, Lab 3 reads data Lab 2 created).
- A single README ties everything together.
- Simpler to clone for someone reviewing your work.

### 2. Rename folders to be Git-friendly (optional but recommended)

Two cosmetic issues with the current folder names:
- `Sample Data/` contains a space — Git handles spaces but they cause friction in URLs and CI tools. Consider renaming to `sample_data/`.
- The root folder `BUISNESS INTELLIGENCE` (one level up) has a typo — it should be `BUSINESS INTELLIGENCE`. Worth fixing before going public.

If you rename `Sample Data/` to `sample_data/`, update any SSIS packages or scripts that reference it.

### 3. Create the `.gitignore` file

In the project root (`projectBIDwH2526/`), create a file called `.gitignore` with this content. This prevents Visual Studio's build artifacts, temporary files, and macOS metadata from being committed.

```gitignore
# ============================
# Visual Studio
# ============================
.vs/
*.suo
*.user
*.userosscache
*.sln.docstates
*.csproj.user
bin/
obj/
*.opensdf
*.sdf
*.cachefile
*.VC.db
*.VC.opendb

# ============================
# SSIS / SSAS / SSRS specific
# ============================
*.ispac
*.dwproj.user
*.rptproj.user
*.dtsx.user

# ============================
# SQL Server local files
# ============================
*.mdf
*.ldf
*.bak
*.ndf

# ============================
# LaTeX build artifacts (if you add the report later)
# ============================
*.aux
*.log
*.out
*.toc
*.lof
*.lot
*.fls
*.fdb_latexmk
*.synctex.gz
*.synctex(busy)
*.bbl
*.blg

# ============================
# OS junk
# ============================
__MACOSX/
.DS_Store
Thumbs.db
desktop.ini

# ============================
# Editor / IDE
# ============================
.idea/
.vscode/
*.swp
*~

# ============================
# Project-specific large files (uncomment if needed)
# ============================
# AdventureWorks*.bak
```

> ⚠️ **Important:** the `__MACOSX/` line specifically excludes the macOS-generated metadata folder you have in your tree. It serves no purpose on Windows and shouldn't be committed.

### 4. Initialize Git locally

Open a terminal in your project root. The simplest way: open File Explorer at the `projectBIDwH2526/` folder, right-click in empty space → **Open in Terminal** (or **Git Bash Here** if you have Git for Windows).

```bash
git init
git add .
git commit -m "Initial commit: BI project Labs 1-3 complete"
```

### 5. Create the GitHub repository

Two options:

**Option A: GitHub CLI** (if you have `gh` installed):
```bash
gh repo create BI-DataWarehouse-Project --public --source=. --remote=origin --push
```

**Option B: GitHub web** (no CLI needed):
1. Go to <https://github.com/new>
2. Repository name: `BI-DataWarehouse-Project` (or any name you like)
3. Choose **Public** or **Private**
4. **Do not** check "Initialize with README" (you already have one)
5. Click **Create repository**
6. Copy the URL shown on the next page (e.g., `https://github.com/yourname/BI-DataWarehouse-Project.git`)

Then in your terminal:
```bash
git remote add origin https://github.com/yourname/BI-DataWarehouse-Project.git
git branch -M main
git push -u origin main
```

### 6. Authenticate (first push only)

GitHub will prompt for credentials. **Don't use your password** — GitHub disabled password auth for HTTPS in 2021. Use a Personal Access Token (PAT) instead:

1. Go to <https://github.com/settings/tokens> → **Generate new token (classic)**
2. Scope: check `repo` (full control of repositories)
3. Generate → copy the token (it's shown only once)
4. When Git prompts for password, paste the **token** instead of your password
5. Windows Credential Manager will save it for future pushes

### 7. Verify

Refresh the GitHub page — you should see all your files. Specifically check:
- ✅ `README.md` renders correctly on the repo home page
- ✅ `.gitignore` is present and `.vs/`, `bin/`, `obj/`, `__MACOSX/` are NOT committed
- ✅ Lab handouts (`LABS/Lab*.pdf`) are present
- ✅ All `.dtsx`, `.dwproj`, `.rptproj` source files are present
- ✅ All `.sql` scripts are in `scripts/`
- ✅ Sample data files in `Sample Data/` are present

### 8. Future updates

After the initial push, your normal cycle is:
```bash
git add .
git commit -m "Updated SCD package to handle inferred members"
git push
```

### 9. What NOT to commit

- ❌ The `.bak` files for AdventureWorks (200+ MB; users should download from Microsoft)
- ❌ Your local SQL Server `.mdf`/`.ldf` files
- ❌ `.vs/` folder, `bin/`, `obj/` (build artifacts — Visual Studio regenerates them)
- ❌ `__MACOSX/` folder (macOS metadata — useless on Windows)
- ❌ Personal connection strings or passwords (use SSIS package configurations or environment variables instead)

### Bonus: making the repo look professional

- Add a meaningful repository description (top-right of the GitHub repo page → settings gear)
- Add topics: `business-intelligence`, `ssis`, `ssas`, `ssrs`, `data-warehouse`, `etl`, `olap`
- Pin the repository on your GitHub profile if it's part of a portfolio

---

## License & Acknowledgements

This project was developed as part of an academic course on Business Intelligence and Data Warehousing.

The project is intended for educational purposes. The AdventureWorks sample databases used in the project are © Microsoft and provided under the [MIT License](https://github.com/microsoft/sql-server-samples/blob/master/license.txt).

If you reuse this work, please cite it appropriately and respect the original lab handouts' authorship.

---

*Built with SQL Server, SSIS, SSAS Multidimensional, SSRS, and a healthy amount of debugging.*
