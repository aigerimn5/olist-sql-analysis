# Olist E-commerce: SQL Analysis

SQL analysis of about 100,000 orders from a Brazilian online marketplace: revenue trends, top categories, delivery performance, customer loyalty and payment methods.

## Goal
Answer five business questions about the marketplace using only SQL: how revenue changes by month, which categories earn the most, how fast and how reliably orders are delivered, how many customers come back, and how customers pay.

## Data
- Source: [Olist Brazilian E-commerce dataset on Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- Size: about 99,000 orders (see Query 1 for the date range)
- Tables used: orders, order_items, order_payments, customers, products, category_translation
- The dataset is not stored in this repository because of its size. Download it from the link above.

## Tools
SQL (SQLite), DB Browser for SQLite

## What was done
1. Imported 6 CSV files into SQLite (DB Browser for SQLite).
2. Wrote 5 queries using JOIN, GROUP BY, CASE WHEN, a CTE and a subquery (see `queries.sql`).
3. Saved the output of each query in the `results` folder.

## Key findings
- Revenue: monthly revenue grew about 6.6x during 2017 (from 127,546 in Jan 2017 to 843,199 in Dec 2017) and then stabilized at roughly 1.0-1.1 million per month in 2018. The peak month is Nov 2017 with 1,153,528 from 7,289 orders (+54% vs. Oct 2017).
- Top categories: health_beauty (1.23M), watches_gifts (1.17M) and bed_bath_table (1.02M) lead by item revenue. bed_bath_table sells the most items (10,953) but has the lowest average price of the three (about 93 per item), while watches_gifts earns more from fewer items (5,859 items, about 199 per item).
- Delivery: the average delivery time is 12.6 days, and 8.1% of delivered orders arrive later than the estimated date.
- Loyalty: only 3.0% of customers (2,801 of 93,358) placed more than one order, so almost all buyers purchase once. Retention is the main growth opportunity.
- Payments: credit card is the most used method with 78.3% of total payment value, followed by boleto (bank slip) with 17.9%. Together they cover 96.2% of all payments.

## Results
CSV files of every query are in the `results` folder.

## How to reproduce
1. Download the dataset from Kaggle and import the 6 CSV files into a SQLite database.
2. Run the queries from `queries.sql` one by one.

## Ideas to improve
- Add a query on delivery time by state
- Build a dashboard from these results in Power BI or Tableau

## Author
Aigerim Duisenbayeva | aigerimdu24@gmail.com
