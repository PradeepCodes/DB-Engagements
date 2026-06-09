USE CazhOn
GO

--mobile recharge margin

SELECT 
	* --UPDATE o SET o.activeflag = 0, end_date = '20231130', updateddatetime = GETDATE(), updateddatetimeutc = GETUTCDATE()
FROM tbloperatormargin O
WHERE activeflag = 1
AND operator_guid IN 
(
	SELECT operator_guid FROM dbo.tbloperator WHERE operator_displayname IN ( 'Airtel', 'Jio', 'Vodafone', 'BSNL' )
)

--SELECT * FROM dbo.tbloperator
--SELECT * FROM dbo.tbloperatortype

--INSERT INTO dbo.tbloperatormargin ( operatormargin_guid, operator_guid, operatortype_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, activeflag, createddatetime, createddatetimeutc, start_date, end_date )
SELECT NEWID(), 'A812BFD3-5DE3-41A1-956A-169A5489949A','6F84479C-59C5-4294-B98D-7E674F1B67F4',1,200,2.2,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), 'A812BFD3-5DE3-41A1-956A-169A5489949A','6F84479C-59C5-4294-B98D-7E674F1B67F4',201,999999,2.8,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), '2EBF08D0-9135-45CF-9D02-D9C567D8FD60','6F84479C-59C5-4294-B98D-7E674F1B67F4',1,999999,2.75,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), '31D2EFE8-9380-4D70-B913-423D1190642A','6F84479C-59C5-4294-B98D-7E674F1B67F4',1,999999,3.5,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), 'D74D4E90-CD15-4B29-A574-61EB84DABFDF','6F84479C-59C5-4294-B98D-7E674F1B67F4',1,999999,4.5,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231'
GO

SELECT * FROM vw_tbloperatormargin WHERE activeflag = 1 ORDER BY operator_value
GO

--SELECT TOP 10 GETDATE(), * FROM vw_tblrechargetransaction ORDER BY createddatetime DESC

---------------------------------

--dth recharge margin


SELECT 
	* --UPDATE o SET o.activeflag = 0, end_date = '20231130', updateddatetime = GETDATE(), updateddatetimeutc = GETUTCDATE()
FROM tbldthoperatormargin O
WHERE activeflag = 1
AND operator_guid IN 
(
	SELECT operator_guid FROM dbo.tbldthoperator WHERE operator_displayname IN ( 'Airtel Digital TV', 'Dish Tv', 'Sun Direct', 'Tata Play', 'Videocon DTH' )
)

--SELECT * FROM dbo.tbldthoperator
--SELECT * FROM dbo.tbldthoperatortype

--INSERT INTO dbo.tbldthoperatormargin ( operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, activeflag, createddatetime, createddatetimeutc, start_date, end_date )
SELECT NEWID(), 'B5EC784C-ABB5-4509-A043-0523FE3EE709',1,999999,3.8,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), '6907223E-7789-4A6F-A586-950032C5475C',1,999999,3.5,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), '6B2662C8-E246-4C39-B933-DC32EFBD565A',1,999999,3.8,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), '182DEE53-C6BE-4A02-8A06-2DF82D4249F9',1,999999,3.5,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231' UNION ALL
SELECT NEWID(), 'D7240BFA-12F4-498E-9B11-0AC6CB300BD8',1,999999,3.5,'a36b1181-d423-4af3-9b17-5a361a510b61', 1, GETDATE(), GETUTCDATE(), '20231201','99991231'
GO

SELECT * FROM vw_tbldthoperatormargin WHERE activeflag = 1 ORDER BY operator_value
GO

---------------------------------