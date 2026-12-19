CREATE TABLE [dbo].[dim_product] (
    [ProductKey]   INT           NULL,
    [ProductID]    BIGINT        NULL,
    [ProductName]  VARCHAR (MAX) NULL,
    [Category]     VARCHAR (MAX) NULL,
    [ListPriceNZD] FLOAT (53)    NULL
);


GO