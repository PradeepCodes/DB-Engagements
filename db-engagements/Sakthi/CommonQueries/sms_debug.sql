select * from tblsmstemplate order by smstemplate_id
select TOP 5 * from tblsmssent order by createddatetime desc
--select * from tblsmssent_bkp order by createddatetime desc

--TRUNCATE TABLE tblsmssent

--SELECT DISTINCT smstemplate_guid from tblsmssent

/*
SELECT dbo.udf_get_user_phone_number('02A16ACC-2379-4820-8A01-5E62066914B7'), dbo.udf_get_user_email_id('02A16ACC-2379-4820-8A01-5E62066914B7')
,dbo.udf_get_smstemplate_guid('APDCAS'), dbo.udf_get_smstemplate_desc('APDCAS')
*/

--Dear Customer, You earned {#rs#} CazhOn Cashback for your shopping at {#storeinbold#} on {#date#}, Thank you for using CazhOn
--Dear Customer, Your CazhOn Cashback {#rs#} has been approved for your shopping at {#storeinbold#} on {#date#}, Thank you for using CazhOn
--SELECt * FROM tblsmstemplate WHERE smstemplate_desc LIKE '%withdr%'

--INSERT INTO dbo.tblsmstemplate (smstemplate_guid, smstoken, smstemplate_id, smstemplate_desc, active_flag, created_by, createddatetime, createddatetimeutc)
--SELECT NEWID(), 'MOBCAS',NULL,'Dear Customer, Your mobile recharge request for the number {#mobileno#} has been successful. You have earned CazhOn cashback of {#rs#} on your recharge. Thank you, CazhOn Team', 1, 'ADMIN', GETDATE(), GETUTCDATE()

--dbo.sp_save_smssent

----selEcT * INTO dbo.tblsmssent_bkp  FROM tblsmssent

--ALTER TABLE tblsmstemplate ADD CONSTRAINT PK_tblsmstemplate PRIMARY KEY (smstemplate_guid)

--CREATe UNIQUE NONCLUSTERED INDEX Idx_tblsmstemplate_1 ON tblsmstemplate(smstoken)

--ALTER TABLE tblsmstemplate DROP CONSTRAINT PK_tblsmstemplate_smstoken

--select * from tblsmstemplate order by 1

--update tblsmstemplate set smstemplate_guid = '8E5E4040-CB28-42DD-A68B-6AACD928D74C' where smstoken  = 'RCGREM'

RETURN

SELECT * FROM vw_tbluserreferral 
--WHERE referred_by_user_email_id = 'sakthiprku@gmail.com'
ORDER BY createddatetime desc


--select * from tbluserreferral where referral_guid = 'B106F70A-9B6B-4C3E-BE2C-E73528BB421C'
--select * from vw_tbluserreferral where referral_guid = 'B106F70A-9B6B-4C3E-BE2C-E73528BB421C'
--select * from tbluser where user_guid = 'D2D9F32A-4E44-45CA-88E8-18DBA2234617'

select 
	* --update u set u.user_email_id = user_email_id + '-' + SUBSTRING(user_guid,1,8)
from tbluser u
where user_email_id = 'Sruthespk@gmail.com'
--where user_email_id LIKE 'Sruthespk@gmail.com%'

--SELECT * FROM tbluser WHERE user_email_id LIKE 'sruthe%'



--dbo.
--dbo.
--dbo.


select *  from tblglobalpostback 
--WHERE advertisername LIKE 'flip%'
order by createddate desc

/*
insert into tblglobalpostback (transactionid, advertisername, transactiondate, transactiontime, saleamount, commission, status, subid, vendor, createddate)
SELECT 123,'Fresh To Home',getdate(), NULL,500, 80, 'pending', '5074251417', 'INRDeals', GETDATE()
*/

--select * from sys.procedures order by modify_date desc

/*
	DECLARE @shopping_cashback_list typ_shopping_cashback_list, @status INT

	INSERT INTO @shopping_cashback_list (shoppingtrip_id, shoppingtripstatus_lkupmdid, cashback_amt)
	SELECT 40390s,'397ab385-6ad4-4ac8-933d-509cc6cd9d9a',35
	
	--select * from tbllkuplist WHERE lkuplist_code like '%shoppingtripstatus%'
	--cf1520c2-b6e2-44be-aab7-6fe902d26991 / 01559fc6-3e10-4e40-95fe-d1e3d0e33e9c / 397ab385-6ad4-4ac8-933d-509cc6cd9d9a / 47374798-fe9f-42fe-9510-ca659813cb50

	EXEC dbo.sp_update_shopping_cashback
		 @shopping_cashback_list = @shopping_cashback_list
		,@status = @status OUTPUT
*/


/*
	DECLARE @status INT
	EXEC dbo.sp_update_shoppingtrip_status_job
		 @days = 100
		,@status = @status OUTPUT
		,@debug = 1
*/

/*
	DECLARE @STATUS INT
	EXEC dbo.sp_update_user_referral_amount_job @status = @status OUTPUT, @debug = 0
*/