USE TicketsSLA
GO
DROP TABLE IF EXISTS #Merge1,dbo.Cleaned, dbo.Data_Quality_Log;
--DATA PREPARATION--
SELECT
     UPPER(LTRIM(RTRIM(r.Ticket_ID))) AS Ticket_ID,
     TRY_CAST(r.Logged_Date AS DATE) AS Logged_Date,
     FORMAT(TRY_CAST(r.Logged_Date AS DATE),'yyyy-MM') AS [Month],
     UPPER(LTRIM(RTRIM(r.Site_Code))) AS Site_Code,
     UPPER(LTRIM(RTRIM(s.Site_Code))) AS Ref_Site_Code,
     LTRIM(RTRIM(r.Category)) AS Category,
     LTRIM(RTRIM(r.Priority)) AS Priority,
     LTRIM(RTRIM(t.Priority)) AS Ref_Priority,
     TRY_CAST(r.Resolution_Hours AS INT) AS Resolution_Hours,
     NULLIF(LTRIM(RTRIM(r.Technician)),'') AS Technician,
     CAST(r.Logged_Date AS NVARCHAR(50)) AS Raw_Date,
     CAST(r.Resolution_Hours AS NVARCHAR(50)) AS Raw_Hours,

     --Detecting Duplicate--
ROW_NUMBER() OVER (
   PARTITION BY UPPER(LTRIM(RTRIM(r.Ticket_ID)))
   ORDER BY (SELECT NULL)
) AS Dup_Rank,
--Validating Data Qaulity Rules--
CASE 
    WHEN ROW_NUMBER() OVER (
               PARTITION BY UPPER(LTRIM(RTRIM(r.Ticket_ID)))
                ORDER BY (SELECT NULL))>1 THEN 'Duplicate Ticket'
    WHEN NULLIF(LTRIM(RTRIM(r.Technician)),'') IS NULL THEN 'Missing Technician'
    WHEN TRY_CAST(r.Logged_Date AS DATE)  IS NULL THEN 'Invalid Date' 
    WHEN TRY_CAST(r.Resolution_Hours AS INT) IS NULL THEN 'Invald Hours'
    WHEN TRY_CAST(r.Resolution_Hours AS INT) <=0 THEN 'Non positive hours'
    WHEN s.Site_Code IS NULL THEN 'Unknown site'
    WHEN t.Priority IS NULL THEN 'Invalid Priority'
    ELSE 'Valid'
END AS Data_Quality_Status
INTO #Merge1
FROM dbo.Raw_Tickets r
---JOINING---
LEFT JOIN tblSites s ON UPPER(LTRIM(RTRIM(r.Site_Code))) = UPPER(LTRIM(RTRIM(s.Site_Code)))
LEFT JOIN tblSLA_Targets t ON LTRIM(RTRIM(r.Priority)) = LTRIM(RTRIM(t.Priority));

--FILTERING Log and Cleaned rows---
SELECT Ticket_ID, Logged_Date, [Month], Site_Code, Category, Priority, Resolution_Hours, Technician, Data_Quality_Status
INTO dbo.Cleaned
FROM #Merge1 WHERE Data_Quality_Status = 'Valid';

SELECT Ticket_ID, Raw_Date AS Logged_Date, [Month], Site_Code, Category, Priority, Raw_Hours AS Resolution_Hours, Technician, Data_Quality_Status
INTO dbo.Data_Quality_Log
FROM #Merge1 WHERE Data_Quality_Status <> 'Valid';

---Reconciling--
SELECT 
  (SELECT COUNT (*) FROM dbo.Raw_Tickets) AS Raw_Rows,
   (SELECT COUNT (*) FROM dbo.Data_Quality_Log) AS Log_Rows,
    (SELECT COUNT (*) FROM dbo.Cleaned) AS Cleaned_Rows,
     (SELECT COUNT (*) FROM dbo.Raw_Tickets) - ((SELECT COUNT (*) FROM dbo.Data_Quality_Log) + (SELECT COUNT (*) FROM dbo.Cleaned)) AS Difference;

     SELECT *FROM dbo.Data_Quality_Log;
     SELECT *FROM dbo.Cleaned;


    




