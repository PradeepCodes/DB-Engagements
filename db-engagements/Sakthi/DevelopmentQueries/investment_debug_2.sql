--select * from tbluserinvestmenttransaction
--select * from vw_tbluserinvestmenttransaction

--sp_rename 'tbluserinvestmenttransaction.investment_amt','investment_value'

--ALTER TABLE tbluserinvestmenttransaction ALTER COLUMN investment_value DECIMAL(18,4)

--Requirements for One-Time Purchase
--1. The Quantity parameter is required when the UnitOfMeasureCode parameter is "@unitofmeasure_gram" in the InitiateProc. - done
--2. The Vendor Name output parameter's value is null in the InitiateProc. -- Check with Mani and add Vendor in vw_tbllkuplist similar to DTH/FAST/GIFTcard
--3. The investmentTypeCode output parameter is required in the sp_pull_user_investment_transaction procedure. - done
--4. We need to discuss the Vendor External Status for the sp_update_user_investment_transaction procedure. - Add giftcard & augment status code in vw_tbllkup table

--SELECT * FROM dbo.vw_tbllkuplist WHERE lkupgroupcode_code LIKE '%@investmenttype%' order by 4

SELECT * FROM dbo.vw_tbllkuplist WHERE lkupgroupcode_code LIKE '%trans%typ%' order by createddatetime
SELECT * FROM dbo.vw_tbllkuplist WHERE lkupgroupcode_code LIKE '%inv%typ%' order by createddatetime

SELECT * FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code like '%%vend%'

--update tbllkuplist set lkuplist_code = concat(lkuplist_code, 'investment') where lkuplist_code IN  ('@investmenttype_silver', '@investmenttype_gold')

SELECT * FROM dbo.vw_tbllkuplist WHERE lkupgroupcode_code LIKE '%%vendor' order by 4


--select distinct user_mobileno, user_email_id from vw_tbluserrechargetransaction order by 1

--select * FROM dbo.vw_tblusertransaction where transactiontype_code like '%gift%'

--select
--	*--delete
--from tblusertransaction
--where transactiontype_lkupmdid = '220f8ec9-18e5-424b-aaa1-654a495785cd'

----TRUNCATE TABLE tbluserrechargetransaction

--SELECT * FROM vw_tbluserrechargetransaction
select * from vw_tbluserinvestmenttransaction


--update tbluserinvestmenttransaction set investmentmargin_guid = '50B18334-6436-4A43-BCED-00FB9E51302E' where investment_id = 25

--update tbluserinvestmenttransaction set investmentvendor_lkupmdid = '7AFB2E61-59AD-4BE7-B6E4-F17D4B93E6EE'

----exec sp_tables '%margin%'

--sp_rename 'tbluserinvestmenttransaction.investmargin_guid','investmentmargin_guid'


--Type - Vendor - Operator
--Recharge - Cyruz - Airtel, Vodfone, Jio
--DTH - Cyriz - Videocon etc.
--Gift - Vouchagram - Baskinrobi


--Gold - Augmont
--Silver  - Augmont



--SELECT * FROM vw_vendor_cazhon_recharge_txn_status_mapping WHERE ext_status_message LIKE '%wrong%'


--SELECT distinct OBJECT_NAME(id) From sys.syscomments where text like '%vw_vendor_cazhon_recharge_txn_status_mapping%'

--sp_helptext vw_vendor_cazhon_recharge_txn_status_mapping

--inve_type vendor_code active_ind
--investmenttype_gold		@goldinvestmentvendor_augmont 1
--investmenttype_gold		@goldinvestmentvendor_xyz 0
--investmenttype_gold		@goldinvestmentvendor_pradeep 0

--select rechargetype_code, operatorvendor_code, operator_value, activeflag, COUNT(1) from vw_tblrechargeoperatorvendor 
--group by rechargetype_code, operatorvendor_code, activeflag, operator_value
--order by rechargetype_code, activeflag, operatorvendor_code, operator_value