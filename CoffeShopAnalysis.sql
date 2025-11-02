
UPDATE dbo.Coffee_Shop
SET
  transaction_date = REPLACE(REPLACE(LTRIM(RTRIM(transaction_date)),'-','/'),'.','/'),
  transaction_time = LTRIM(RTRIM(transaction_time));

  -- Berapa baris gagal parse tanggal?
SELECT COUNT(*) AS bad_date_rows
FROM dbo.Coffee_Shop
WHERE TRY_CONVERT(date, transaction_date, 103) IS NULL
  AND transaction_date IS NOT NULL;

-- Berapa baris gagal parse waktu?
SELECT COUNT(*) AS bad_time_rows
FROM dbo.Coffee_Shop
WHERE TRY_CONVERT(time(0), transaction_time, 108) IS NULL
  AND transaction_time IS NOT NULL;

DROP TABLE IF EXISTS dbo.Coffee_Shop;

CREATE TABLE dbo.Coffee_Shops (
  transaction_id      int,
  transaction_date    date        NULL,
  transaction_time    time(0)     NULL,
  store_id            int         NULL,
  store_location      nvarchar(100),
  product_id          int         NULL,
  product_category    nvarchar(100),
  product_type        nvarchar(100),
  product_detail      nvarchar(200),
  transaction_qty     int,
  unit_price          decimal(18,2)
);





--check seluruh data
SELECT *
FROM Coffee_Shops

-- cek tipe data dan kolom
SELECT
	COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Coffee_Shop'

--cheeck duplicate pada transaction id
SELECT
	COUNT(*) AS Total_Rows,
	COUNT(DISTINCT transaction_id) AS Unique_Transaction,
	COUNT(*) - COUNT(DISTINCT transaction_id) AS Duplicate_Rows
FROM Coffee_Shops


-- Cek MISSING VALUES
SELECT
	SUM(CASE WHEN transaction_date IS NULL THEN 1 ELSE 0 END) AS MISSING_TD,
	SUM(CASE WHEN transaction_time IS NULL THEN 1 ELSE 0 END) AS MISSING_TM,
	SUM(CASE WHEN transaction_qty IS NULL THEN 1 ELSE 0 END) AS MISSING_QTY,
	SUM(CASE WHEN store_id IS NULL THEN 1 ELSE 0 END) AS MISSINGG_SI,
	SUM(CASE WHEN store_location IS NULL THEN 1 ELSE 0 END) AS MISSING_SL,
	SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS MISSING_PI,
	SUM(CASE WHEN unit_price IS NULL THEN 1 ELSE 0 END) AS MISSING_UP,
	SUM(CASE WHEN product_category IS NULL THEN 1 ELSE 0 END) AS MISSING_PC,
	SUM(CASE WHEN product_type IS NULL THEN 1 ELSE 0 END) AS MISSING_PT,
	SUM(CASE WHEN product_detail IS NULL THEN 1 ELSE 0 END) AS MISSING_PD

FROM coffee_shops


-- Total Revemue dan Total Transaksi
SELECT 
    store_location,
    FORMAT(transaction_date, 'yyyy-MM') AS month,
    SUM(transaction_qty * unit_price) AS Total_revenue,
    COUNT(DISTINCT transaction_id) AS Total_transaction,
    SUM(transaction_qty) AS Total_transaction_qty
FROM Coffee_Shops
GROUP BY 
    store_location,
    FORMAT(transaction_date, 'yyyy-MM')
ORDER BY 
    MIN(transaction_date);  


-- Produk yang paling  sering dibeli
SELECT TOP 10
	store_location,
	product_type,
	COUNT(DISTINCT transaction_id) AS Total_quantity
FROM Coffee_Shops
GROUP BY product_type,store_location
ORDER BY Total_quantity DESC

-- Produk dengan revenue terbesar
SELECT 
	store_location,
	product_type,
	FORMAT(SUM(transaction_qty * unit_price), 'C0', 'en-US') AS Total_revenue
FROM Coffee_Shops
GROUP BY product_type, store_location
ORDER BY Total_revenue DESC

-- kategori produk terlaris by revenue
SELECT
	store_location,
	product_category,
	FORMAT(SUM(transaction_qty * unit_price), 'C0', 'en-US') AS Total_revenue
FROM Coffee_Shops
GROUP BY product_category, store_location
ORDER BY Total_revenue

-- cabang dengan revenue tertinggi
SELECT
	store_location,
	FORMAT(SUM(transaction_qty * unit_price), 'C0', 'en-US') AS Total_revenue
FROM Coffee_Shops
GROUP BY store_location
ORDER BY Total_revenue


-- Hari dengan penjualan tertinggi
SET DATEFIRST 1;  -- 1 = Monday sebagai hari pertama

SELECT
    store_location,
    DATENAME(WEEKDAY, transaction_date) AS day_name,
    DATEPART(WEEKDAY, transaction_date) AS day_num,
    COUNT(DISTINCT transaction_id) AS Total_quantity,
    SUM(transaction_qty * unit_price) AS Total_revenue
FROM Coffee_Shops
GROUP BY
    store_location,
    DATENAME(WEEKDAY, transaction_date),
    DATEPART(WEEKDAY, transaction_date)
ORDER BY
    day_num;   -- biar urut Senin→Minggu (tergantung SET DATEFIRST)


-- Jam ramai (Peak Hour)
SET DATEFIRST 1;

SELECT
    store_location,
    DATENAME(WEEKDAY, transaction_date) AS day_name,
    DATEPART(WEEKDAY, transaction_date) AS day_num,
    DATEPART(HOUR, transaction_time) AS hour_num,
    CONCAT(
        RIGHT('0' + CAST(DATEPART(HOUR, transaction_time) AS VARCHAR(2)), 2),
        ':00'
    ) AS hour_label,  -- tampilkan "07:00", "08:00", dst
    COUNT(DISTINCT transaction_id) AS Total_transactions,
    SUM(transaction_qty * unit_price) AS Total_revenue
FROM Coffee_Shops
GROUP BY
    store_location,
    DATENAME(WEEKDAY, transaction_date),
    DATEPART(WEEKDAY, transaction_date),
    DATEPART(HOUR, transaction_time)
ORDER BY
    store_location,
    day_num,
    hour_num;



--Tren penjualan bulanan
SELECT
    store_location,
    YEAR(transaction_date) AS year_num,
    MONTH(transaction_date) AS month_num,
    DATENAME(MONTH, transaction_date) AS month_name,
    FORMAT(transaction_date, 'yyyy-MM') AS month_label,
    SUM(transaction_qty * unit_price) AS Total_revenue
FROM Coffee_Shops
GROUP BY
    store_location,
    YEAR(transaction_date),
    MONTH(transaction_date),
    DATENAME(MONTH, transaction_date),
    FORMAT(transaction_date, 'yyyy-MM')
ORDER BY
    year_num,
    month_num;


--Perbandingan Cabang (Revenue vs Transaksi)
SELECT
  store_location,
  COUNT(DISTINCT transaction_id)      AS total_transactions,
  FORMAT(SUM(transaction_qty * unit_price), 'C0', 'en-US') AS Total_revenue
FROM Coffee_Shops
GROUP BY store_location
ORDER BY total_revenue DESC;

--kategori terlaris per cabang
SELECT
  store_location,
  product_category,
  FORMAT(SUM(transaction_qty * unit_price), 'C0', 'en-US') AS Total_revenue
FROM Coffee_Shops
GROUP BY store_location, product_category
ORDER BY store_location, total_revenue DESC;



