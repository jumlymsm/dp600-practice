CREATE PROCEDURE dbo.usp_build_sales_by_category
AS
BEGIN
    DROP TABLE IF EXISTS dbo.practice_sales_by_category;
    CREATE TABLE dbo.practice_sales_by_category AS
    SELECT p.Category, SUM(f.SalesAmountNZD) AS TotalSalesNZD
    FROM dbo.fact_sales f
    JOIN dbo.dim_product p ON f.ProductKey = p.ProductKey
    GROUP BY p.Category;
END;

GO