CREATE TABLE [dbo].[dim_customer] (
    [CustomerKey] INT           NULL,
    [CustomerID]  INT           NULL,
    [FirstName]   VARCHAR (MAX) NULL,
    [LastName]    VARCHAR (MAX) NULL,
    [Email]       VARCHAR (MAX) NULL,
    [Phone]       VARCHAR (MAX) NULL,
    [City]        VARCHAR (MAX) NULL,
    [Country]     VARCHAR (MAX) NULL,
    [Segment]     VARCHAR (MAX) NULL,
    [SignupDate]  DATE          NULL
);


GO