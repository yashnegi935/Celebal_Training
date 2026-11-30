# Celebal Learning Engagement – Lab 1: SQL Analytics and Data Profiling

## 1. Project Overview

This project is part of the Celebal Technologies Data Engineering training program. The main objective is to work with e-commerce data, identify data quality issues, and perform basic business analysis using SQL.

I used PostgreSQL to create tables, load CSV data, write profiling queries, and analyse sales information.

## 2. Tools Used

- Database: PostgreSQL
- Editor: Visual Studio Code
- Operating System: macOS (Apple Silicon M1)
- Language: SQL

## 3. Project Structure

```text
Celebal_Lab_1_SQL_Analytics/
├── data/
│   ├── customers.csv
│   ├── products.csv
│   ├── orders.csv
│   └── order_items.csv
├── sql/
│   ├── schema.sql
│   ├── load.sql
│   └── queries.sql
├── screenshots/
└── README.md
```

## 4. Database Design

I created a PostgreSQL database named `cle_lab_db` with a schema named `cle_lab`.

The project contains four tables:

- **customers:** Stores customer details such as name, email, city, and state.
- **products:** Stores product names, categories, SKUs, and prices.
- **orders:** Stores order details, customer IDs, dates, and order statuses.
- **order_items:** Stores products, quantities, and prices for each order.

I also created a view named `v_order_line_analytics` that joins these tables and calculates revenue for each order item.

## 5. Data Quality Issues

I included some common data quality issues in the sample data to practise SQL profiling.

- Duplicate source customer ID: `C002` appears twice with different customer details.
- Duplicate email: `diya@example.com` is used by multiple records.
- Duplicate source order ID: `WEB-1012` appears in two order records.
- Missing values: Some customers have missing email or city values.
- Invalid date: Order `1025` has the raw date `31/02/2025`.
- Negative quantity: Order item `44` has a quantity of `-1`.
- NULL quantity: Order item `45` has no quantity.
- Late-arriving data: Order `1027` was placed in January but loaded in March, with a delay of 66 days.

## 6. SQL Queries and Analysis

I divided the queries into two main sections.

**Data Profiling**

I used SQL queries to:
- Check the total number of records in each table.
- Find missing and NULL values.
- Identify duplicate customer and order identifiers.
- Check invalid dates, quantities, and prices.
- Find the minimum and maximum order dates.
- Calculate data arrival delays.
- Validate relationships between tables.

**Business Analysis**

I wrote queries to:
- Calculate daily revenue.
- Find the top 5 products by revenue.
- Identify repeat customers.
- Analyse order status distribution.
- Calculate Average Order Value (AOV).
- Compare monthly and category-wise revenue.

## 7. Advanced SQL Concepts

I also used some intermediate SQL concepts:

- **CTE:** Used a CTE to calculate order-level revenue before finding the average order value.
- **RANK():** Ranked products based on revenue within each category.
- **ROW_NUMBER():** Assigned a sequence number to customer orders.
- **LAG():** Retrieved the previous order date for each customer.
- **Running Total:** Used `SUM() OVER()` to calculate cumulative revenue.
- **View:** Created a reusable view to avoid writing the same table joins repeatedly.

## 8. Execution Steps

Run the SQL files in the following order:

```bash
createdb cle_lab_db

psql -d cle_lab_db -f sql/schema.sql
psql -d cle_lab_db -f sql/load.sql
psql -d cle_lab_db -f sql/queries.sql
```

Expected records after loading the data:

| Table | Records |
|---|---:|
| Customers | 14 |
| Products | 8 |
| Orders | 27 |
| Order Items | 45 |

## 9. Screenshots and Results

I saved screenshots of important query outputs in the `screenshots/` folder. These include table counts, duplicate records, missing values, invalid data, revenue analysis, repeat customers, AOV, window functions, and the analytical view.

## 10. Conclusion

Through this lab, I practised creating relational tables, loading CSV data, identifying data quality issues, and writing SQL queries for business analysis. I also gained practical experience with CTEs, window functions, joins, aggregations, and reusable views.