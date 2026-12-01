# Chinook Music Store: SQL Sales Analysis

SQL analysis of the Chinook sample database (a digital music store) using SQLite. The goal was to answer business questions about revenue, customers, products and sales staff using JOINs, CTEs, subqueries and window functions.

## Dataset
- **Source:** [Chinook database](https://github.com/lerocha/chinook-database) (SQLite version, v1.4.5)
- **Size:** 11 tables, 412 invoices, 59 customers, 3,503 tracks
- **Period:** 2009-2013
- **Tables used:** Invoice, InvoiceLine, Customer, Employee, Track, Album, Artist, Genre

## Files
- `chinook_queries.sql`: 10 queries, each with a comment on the SQL skills it uses
- `schema.png`: database schema

## SQL techniques
JOINs (up to 4 tables), GROUP BY / HAVING-style aggregation, CTEs, subqueries, LEFT JOIN anti-join, window functions (`SUM OVER`, `RANK`, `LAG`, `ROW_NUMBER` with `PARTITION BY`), date functions (`strftime`, `julianday`).

## Key findings

| # | Question | Finding |
|---|----------|---------|
| 1 | Yearly revenue | Total revenue was 2,328.60. Yearly revenue stayed flat between 449.46 (2009) and 481.45 (2010); 2013 was 450.58, almost the same as 2009. |
| 2 | Revenue by country | The USA is the largest market with 523.06 (22.5% of revenue), followed by Canada (303.96, 13.1%). The top 5 countries generate about 59% of revenue. |
| 3 | Top customers | The top 10 customers each placed 7 orders and spent between 42.62 and 49.62, so there is no single dominant customer. |
| 4 | Monthly revenue | Most months are close to 37.62. The highest month was January 2010 (52.62) and the lowest was November 2011 (23.76). There is no clear seasonal pattern. |
| 5 | Revenue by genre | Rock is the top genre with 826.65 (35.5% of revenue). Rock, Latin, Metal and Alternative & Punk together generate about 74%. |
| 6 | Top artists | Iron Maiden (138.60), U2 (105.93) and Metallica (90.09) lead. |
| 7 | Best-selling track per genre | The best-selling track in most genres sold only 2 units, so sales are spread across the catalog rather than driven by a few hits. |
| 8 | Customer recency | The 10 least recently active customers last purchased 416-571 days before the end of the data (for example Puja Srivastava, India, 571 days). |
| 9 | Sales reps | Jane Peacock leads with 833.04 (21 customers), then Margaret Park (775.40, 20) and Steve Johnson (720.16, 18). Revenue per customer is similar (about 39-40), so the gap comes from the number of customers per rep. |
| 10 | Unsold tracks | 1,519 of 3,503 tracks (43%) were never sold. |

## Business takeaways
- Growth is flat, so new customers or new markets matter more than seasonal campaigns.
- Revenue is concentrated in a few countries and in Rock, so they are the priority for marketing.
- Customers who have not bought for over a year are candidates for win-back campaigns.
- Over 40% of the catalog never sold, so the catalog could be reviewed.

## How to run
1. Download `Chinook_Sqlite.sqlite` from the Chinook repository releases.
2. Open it in DB Browser for SQLite (or the `sqlite3` CLI).
3. Run the queries from `chinook_queries.sql` one by one.
