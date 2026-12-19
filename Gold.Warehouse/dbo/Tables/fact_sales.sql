CREATE TABLE [dbo].[fact_sales] (
    [OrderID]        BIGINT        NULL,
    [OrderDate]      DATE          NULL,
    [CustomerKey]    INT           NULL,
    [ProductKey]     INT           NULL,
    [DateKey]        INT           NULL,
    [Quantity]       BIGINT        NULL,
    [UnitPriceNZD]   FLOAT (53)    NULL,
    [SalesAmountNZD] FLOAT (53)    NULL,
    [Channel]        VARCHAR (MAX) NULL
);


GO