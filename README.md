## Student Conversion Funnel – SQL Analysis

This repo contains a small MySQL-based analysis of a course platform’s **student conversion funnel**.  
The main goal is to understand how students move from **registration → first engagement → first purchase** and how long each step takes.

**Data source**: anonymized learning data from the *365 Data Science* course platform.

### Project structure

- **`db_student_engagement.sql`**: MySQL dump that bootstraps the demo database:
  - creates the `db_course_conversions` database
  - defines the `student_engagement` table
  - loads sample engagement data
- **`db_student_info.sql` / `db_student_purchases.sql`** (if present): schema and data for student info and purchases.
- **`data_preprocessing.sql`**: main analysis script:
  - builds the `student_analysis` table (one row per student)
  - computes:
    - registration date
    - first engagement date
    - first purchase date (if any)
    - date differences between these events
  - calculates high-level funnel metrics such as conversion rate and average days between steps.

### Prerequisites

- **MySQL 8+** (or compatible)
- Access to a user that can create databases and tables.

### How to run

1. **Create and populate the demo database**

   Run the dump files in this order (adjust paths as needed):

   ```sql
   -- From within a MySQL client
   SOURCE db_student_engagement.sql;
   -- If you have separate dumps for info/purchases:
   SOURCE db_student_info.sql;
   SOURCE db_student_purchases.sql;
   ```

   This will:

   - create the `db_course_conversions` database
   - create and fill the `student_engagement` (and other) tables.

2. **Run the preprocessing / analysis script**

   With the database in place, execute:

   ```sql
   USE db_course_conversions;
   SOURCE data_preprocessing.sql;
   ```

   The script will:

   - (re)create the `student_analysis` table
   - insert one aggregated row per student
   - run checks on time deltas
   - output:
     - **funnel KPIs** (conversion rate, average time between steps)
     - a **per-student detail view** that you can export to CSV.

3. **Exporting results**

   The final query in `data_preprocessing.sql`:

   ```sql
   SELECT student_id, date_diff_reg_watch, date_diff_watch_purch
   FROM student_analysis;
   ```

   is designed for **CSV export** from your SQL client for further analysis (e.g. Excel, Python, BI tools).

### Adapting to your data

- Replace the dump files with your own data while keeping:
  - table names: `student_info`, `student_engagement`, `student_purchases`
  - column names: `student_id`, `date_registered`, `date_watched`, `date_purchased`
- Or adjust the joins and column names in `data_preprocessing.sql` to match your schema.

### Versioning

See `VERSION.md` for a simple change log of this project.

