/*
SELECT
	*--UPDATE USR SET USR.available_withdrawl_cash_amt = 1000 + available_withdrawl_cash_amt 
FROm dbo.tbluser USR
WHERE USR.user_email_id = 'sakthiprku@gmail.com'
*/
--exec sp_tables 'vw%operator%ven%'

/*
	select * from tbllkupgroupcode where lkupgroupcode_code like '%oper%vendor%' order by lkupgroupcode_code

	select * from vw_tbllkuplist where lkuplist_code like '%fast%' order by lkuplist_code
	select * from vw_tbllkuplist where lkuplist_code like '@giftcard%ven%' order by lkuplist_code
	select * from vw_tbllkuplist where lkuplist_code like '%rech%type%'
	select * from vw_tbllkuplist where lkuplist_mdid = 'b3dacf5e-6a55-4c67-bb67-2d018127e26f'
	select * from vw_tbllkuplist where lkuplist_code like '%oper%vendor%' order by lkuplist_code
*/

/*	
	select * from vw_tbloperator order by 2--12
	select * from vw_tbldthoperator order by 2--5
	select * from vw_tblfastagoperator order by 2--27
	select * from vw_tblrechargeoperator order by rechargetype_code, operator_displayname--33
*/


/*
	select * from vw_tbldthoperatorvendor order by operator_displayname, dthoperatorvendor_code
	select * from vw_tblfastagoperatorvendor order by operator_displayname, fastagoperatorvendor_code
	select * from vw_tblrechargeoperatorvendor order by operatorvendor_code, operator_displayname
*/

/*
	select * from vw_tbloperatormargin order by operator_displayname, operatorvendor_name--13
	select * from vw_tbldthoperatormargin  order by operator_displayname--5
	select * from vw_tblfastagoperatormargin  order by operator_displayname--26
	select * from vw_tblrechargeoperatormargin ORDER BY operator_displayname--32
*/

--/*
	--SELECT * FROM dbo.vw_tblrechargeoperator WHERE rechargetype_code = '@rechargetype_giftcardrecharge' ORDER BY createddatetime DESC
	--SELECT * FROM dbo.vw_tblrechargeoperatorvendor WHERE rechargetype_code = '@rechargetype_giftcardrecharge' ORDER BY createddatetime DESC
	--SELECT * FROM dbo.vw_tblrechargeoperatormargin WHERE rechargetype_code = '@rechargetype_giftcardrecharge' ORDER BY createddatetime DESC
	--SELECT * FROM dbo.vw_operator_vendor_mapping WHERE operator_category = 'GiftCard Operator'
	--SELECT * FROM dbo.tbllkup WHERE lkup_column = 'GiftCard Operator' ORDER BY createddatetime DESC

	SELECT * FROM dbo.vw_tbluserrechargetransaction

	SELECT * FROM dbo.tblgiftcardvoucherhdr
	SELECT * FROM dbo.vw_tblgiftcardvoucherdtl

	--ALTER TABLE tblgiftcardvoucherhdr drop column quantity_issued

	--select OBJECT_NAME(id),* from syscomments where text like '%quantity_issued%'

	--SELECT * FROM tbluserrechargetransaction--TRUNCATE TABLE tbluserrechargetransaction --TRUNCATE TABLE tblgiftcardvoucherhdr -- TRUNCATE TABLE tblgiftcardvoucherdtl
	
	--SELECT * FROM dbo.vw_tblusertransaction_userrecharge --DELETE FROM tblusertransaction WHERE comment_desc ='GiftCard Recharge'


--*/

--sp_rename 'tbluserrechargetransaction.rechargeplandetail_id','reference_id'

--select * from sys.procedures where name like '%fastag%' and name not like 'sp_get%' ORDER By RIGHT(name,5)

--select * from sys.procedures where name like '%user_recharge%' and name not like '%mobile%' and name not like '%dth%' and name not like '%fastag%' 
--and name not like '%v1' and name not like '%v2' and name not like '%v3' and name not like 'sp_get%' ORDER BY RIGHT(name,5)

--sp_help tbluserrechargetransaction
/*

	TRUNCATE TABLE tblgiftcardvoucherdtl
	GO

	DELETE FROM tblgiftcardvoucherhdr
	GO

	DBCC CHECKIDENT('tblgiftcardvoucherhdr','RESEED',0)
	GO

	TRUNCATE TABLE tbluserrechargetransaction
	GO

*/

/*

	delete from tbllkup where lkup_column = 'GiftCard Operator'

	delete FROM tblrechargeoperatormargin WHERE operator_guid IN ( select operator_guid from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f' )

	delete FROM tblrechargeoperatorvendor WHERE operator_guid IN ( select operator_guid from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f' )

	TRUNCATE TABLE tblgiftcardvoucherdtl

	delete FROM tblgiftcardvoucherhdr WHERE operator_guid IN ( select operator_guid from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f' )

	delete from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f'


*/


/*



	SELECT * from tbllkup where lkup_column = 'GiftCard Operator'

	SELECT * FROM tblrechargeoperatormargin WHERE operator_guid IN ( select operator_guid from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f' )

	SELECT * FROM tblrechargeoperatorvendor WHERE operator_guid IN ( select operator_guid from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f' )

	SELECT * FROM tblgiftcardvoucherdtl

	SELECT * FROM tblgiftcardvoucherhdr WHERE operator_guid IN ( select operator_guid from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f' )

	SELECT * from tblrechargeoperator where rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f'

	SELECT * FROM dbo.vw_tbluserrechargetransaction

*/

/*


	DECLARE @recharge_id BIGINT, @status INT, @reference_no_out VARCHAR(60), @vendor VARCHAR(100), @customer_type VARCHAR(10) , @reference_id_out BIGINT
	EXEC dbo.sp_initiate_user_recharge_transaction
		 @rechargetype_code = '@rechargetype_giftcardrecharge'
		,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'   
		,@reference_id = 100 
	    ,@reference_no = 'REF #'   
		,@recharge_amt ='100'   
		,@recharge_customerid =''   
		,@ext_operator = 'Bata4xfRrUnT46Uv4iol'   
	    ,@ext_status_message ='Initiated'   
		,@external_amt = 0
		,@recharge_id = @recharge_id OUTPUT   
		,@reference_no_out = @reference_no_out OUTPUT   
		,@reference_id_out = @reference_id_out OUTPUT   
		,@customer_type = @customer_type OUTPUT   
		,@vendor = @vendor OUTPUT   
		,@status = @status OUTPUT   
		,@debug = 1   
   
	SELECT @status '@status', @recharge_id '@recharge_id', @reference_no_out '@reference_no_out', @vendor '@vendor', @customer_type 'customer_type'  , @reference_id_out '@reference_id_out'
	GO

	DECLARE @status INT 
	EXEC dbo.sp_validate_user_recharge_transaction 
		 @recharge_id = 1 
		,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7' 
		,@status = @status OUTPUT 
		,@debug = 0 
 
	SELECT @status '@status' 
	GO

	DECLARE @giftcard_voucher_list dbo.typ_giftcard_voucher_list, @status INT
 
	INSERT INTO @giftcard_voucher_list 
	(
		product_guid, product_name, voucher_name, voucher_end_date, voucher_value, voucher_gc_code, voucher_guid, voucher_no, voucher_pin
	)
	SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005274099985081', '824cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV694924999941', '123'

	EXEC dbo.sp_save_giftcardvoucher
		 @giftcardvoucherhdr_id = 1
		,@giftcard_voucher_list = @giftcard_voucher_list
		,@external_order_id  = 'TEST-01'
		,@status = @status OUTPUT
		,@debug = 1

	SELECT @status '@status'
	GO

	DECLARE @status INT , @cashback_amt DECIMAL(18,2), @rechargetxnstatus_desc VARCHAR(60)
	EXEC dbo.sp_update_user_recharge_transaction
		 @recharge_id = 1, @ext_status_message = 'Success', @ext_transaction_id = '1000001', @comment_desc_json = 'test:{test1: {}}'
		, @cashback_amt = @cashback_amt OUTPUT, @rechargetxnstatus_desc = @rechargetxnstatus_desc OUTPUT, @status = @status OUTPUT, @debug = 1

	SELECT @cashback_amt '@cashback_amt', @status '@status', @rechargetxnstatus_desc '@rechargetxnstatus_desc'
	GO
*/

/*

	EXEC sp_helptext sp_initiate_user_recharge_transaction
	EXEC sp_helptext sp_validate_user_recharge_transaction
	EXEC sp_helptext sp_save_giftcardvoucher
	EXEC sp_helptext sp_update_user_recharge_transaction

*/