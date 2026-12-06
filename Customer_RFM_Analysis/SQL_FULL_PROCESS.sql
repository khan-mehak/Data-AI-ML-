create database CustomerAnalytics;



--check rows counts after import

select count(*) as TotalRows
from dbo.[Year 2009-2010];

select count(*) as TotalRows
from dbo.[Year 2010-2011];



--combine both tables and manage data types / COMBINE BOTH YEARS AND CONVERT TYPES SAFELY

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,

    COALESCE(
        TRY_CONVERT(datetime2, InvoiceDate, 120),
        TRY_CONVERT(datetime2, InvoiceDate, 105)
    ) AS InvoiceDate,

    TRY_CONVERT(decimal(10,2), Price) AS Price,
    Customer_ID,
    Country,
    '2009-2010' AS SourceSheet

INTO dbo.RetailCombined

FROM dbo.[Year 2009-2010]

UNION ALL

SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,

    COALESCE(
        TRY_CONVERT(datetime2, InvoiceDate, 120),
        TRY_CONVERT(datetime2, InvoiceDate, 105)
    ) AS InvoiceDate,

    TRY_CONVERT(decimal(10,2), Price) AS Price,
    Customer_ID,
    Country,
    '2010-2011' AS SourceSheet

FROM dbo.[Year 2010-2011];




--confirm if the conversions worked correctly

select count(*) as TotalData
from RetailCombined;

select count(*) as ErrorDates
from dbo.RetailCombined
where InvoiceDate is null;


select count(*) as ErrorPrices
from dbo.RetailCombined
where Price is null;





--check whether the customer id is missing

select count(*) as Miss_Customer_ID
from dbo.RetailCombined
where Customer_ID is null;

--negative or zero qty

select count(*) as ZeroQty
from dbo.RetailCombined
where Quantity <=0;


--missing description

select count(*) as ErrorDates
from dbo.RetailCombined
where Description is null;

--exact duplicate rows

select Invoice,StockCode,Description,Quantity, InvoiceDate, Price,Customer_ID,Country, count(*) as Duplicate_Count
from RetailCombined
group by Invoice,StockCode,Description,Quantity, InvoiceDate, Price,Customer_ID,Country
having count(*)>1;




--final cleaned data without duplicates

with cte_cleaned_data as(
select *,
row_number() over(partition by Invoice,StockCode,Description,Quantity, InvoiceDate, Price,Customer_ID,Country
order by (select null)) as rn
from RetailCombined
)

select Invoice,StockCode,Description,Quantity, InvoiceDate, Price,Customer_ID,Country, SourceSheet
into RetailProcessedData
from cte_cleaned_data
where rn=1;



--final loading data as csv 
select * 
from dbo.RetailProcessedData;