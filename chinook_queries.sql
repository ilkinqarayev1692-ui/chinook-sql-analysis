-- Chinook Music Store: SQL Sales Analysis
-- Database: SQLite (Chinook_Sqlite.sqlite)
-- Tables used: Invoice, InvoiceLine, Customer, Employee, Track, Album, Artist, Genre

-- 1. Yearly revenue with running total
-- Skills: GROUP BY, CTE, window function (SUM OVER)
WITH yearly AS (
    SELECT strftime('%Y', InvoiceDate) AS year,
           ROUND(SUM(Total), 2)        AS revenue
    FROM Invoice
    GROUP BY year
)
SELECT year,
       revenue,
       ROUND(SUM(revenue) OVER (ORDER BY year), 2) AS running_total
FROM yearly
ORDER BY year;

-- 2. Top 10 countries by revenue with share of total
-- Skills: GROUP BY, window function (SUM OVER)
SELECT BillingCountry                                   AS country,
       ROUND(SUM(Total), 2)                             AS revenue,
       ROUND(100.0 * SUM(Total) / SUM(SUM(Total)) OVER (), 1) AS pct_of_total
FROM Invoice
GROUP BY BillingCountry
ORDER BY revenue DESC
LIMIT 10;

-- 3. Top 10 customers by lifetime spend
-- Skills: JOIN, RANK()
SELECT RANK() OVER (ORDER BY SUM(i.Total) DESC) AS spend_rank,
       c.FirstName || ' ' || c.LastName          AS customer,
       c.Country,
       COUNT(i.InvoiceId)                        AS orders,
       ROUND(SUM(i.Total), 2)                    AS total_spent
FROM Customer c
JOIN Invoice i ON i.CustomerId = c.CustomerId
GROUP BY c.CustomerId
ORDER BY spend_rank
LIMIT 10;

-- 4. Monthly revenue and month-over-month change
-- Skills: CTE, LAG()
WITH monthly AS (
    SELECT strftime('%Y-%m', InvoiceDate) AS month,
           SUM(Total)                     AS revenue
    FROM Invoice
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS change_vs_prev_month
FROM monthly
ORDER BY month;

-- 5. Revenue by genre
-- Skills: multi-table JOIN, GROUP BY
SELECT g.Name                                      AS genre,
       ROUND(SUM(il.UnitPrice * il.Quantity), 2)   AS revenue,
       SUM(il.Quantity)                            AS tracks_sold
FROM InvoiceLine il
JOIN Track t ON t.TrackId = il.TrackId
JOIN Genre g ON g.GenreId = t.GenreId
GROUP BY g.GenreId
ORDER BY revenue DESC;

-- 6. Top 5 artists by revenue
-- Skills: 4-table JOIN
SELECT ar.Name                                     AS artist,
       ROUND(SUM(il.UnitPrice * il.Quantity), 2)   AS revenue
FROM InvoiceLine il
JOIN Track t   ON t.TrackId  = il.TrackId
JOIN Album al  ON al.AlbumId = t.AlbumId
JOIN Artist ar ON ar.ArtistId = al.ArtistId
GROUP BY ar.ArtistId
ORDER BY revenue DESC
LIMIT 5;

-- 7. Best-selling track in each genre
-- Skills: CTE, ROW_NUMBER() with PARTITION BY
WITH track_sales AS (
    SELECT g.Name           AS genre,
           t.Name           AS track,
           SUM(il.Quantity) AS units_sold
    FROM InvoiceLine il
    JOIN Track t ON t.TrackId = il.TrackId
    JOIN Genre g ON g.GenreId = t.GenreId
    GROUP BY t.TrackId
),
ranked AS (
    SELECT genre, track, units_sold,
           ROW_NUMBER() OVER (PARTITION BY genre ORDER BY units_sold DESC, track) AS rn
    FROM track_sales
)
SELECT genre, track, units_sold
FROM ranked
WHERE rn = 1
ORDER BY units_sold DESC, genre;

-- 8. Customer recency: days since last purchase (relative to the last date in the data)
-- Skills: subquery, date functions
SELECT c.FirstName || ' ' || c.LastName AS customer,
       c.Country,
       MAX(i.InvoiceDate)               AS last_purchase,
       CAST(julianday((SELECT MAX(InvoiceDate) FROM Invoice))
            - julianday(MAX(i.InvoiceDate)) AS INTEGER) AS days_since_last_purchase
FROM Customer c
JOIN Invoice i ON i.CustomerId = c.CustomerId
GROUP BY c.CustomerId
ORDER BY days_since_last_purchase DESC
LIMIT 10;

-- 9. Sales representative performance
-- Skills: JOIN, aggregation
SELECT e.FirstName || ' ' || e.LastName AS sales_rep,
       COUNT(DISTINCT c.CustomerId)     AS customers,
       COUNT(i.InvoiceId)               AS invoices,
       ROUND(SUM(i.Total), 2)           AS revenue
FROM Employee e
JOIN Customer c ON c.SupportRepId = e.EmployeeId
JOIN Invoice i  ON i.CustomerId   = c.CustomerId
GROUP BY e.EmployeeId
ORDER BY revenue DESC;

-- 10. Tracks that have never been sold
-- Skills: LEFT JOIN anti-join
SELECT COUNT(*) AS never_sold_tracks,
       (SELECT COUNT(*) FROM Track) AS total_tracks
FROM Track t
LEFT JOIN InvoiceLine il ON il.TrackId = t.TrackId
WHERE il.InvoiceLineId IS NULL;
