
IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'tblusertransaction' and COLUMN_NAME = 'transaction_value' )
BEGIN
	ALTER TABLE dbo.tblusertransaction ADD transaction_value DECIMAL(18,4)
END
GO

ALTER VIEW dbo.vw_tblusertransaction
AS
(
	SELECT 
		 TXN.transaction_id
		,TXN.user_guid
		,USR.user_email_id
		,USR.phone_number
		,USR.customer_type
		,TXN.transaction_date
		,TXN.transactiontype_lkupmdid
		,LKP1.lkuplist_name as transactiontype
		,LKP1.lkuplist_code as transactiontype_code
		,TXN.transaction_reference_id
		,TXN.transaction_amt
		,TXN.comment_desc
		,TXN.created_by
		,TXN.createddatetime
		,TXN.createddatetimeutc
		,TXN.updated_by
		,TXN.updateddatetime
		,TXN.updateddatetimeutc
		,TXN.coupon_code
		,TXN.logged_by_process_nm 
		,TXN.transaction_value
	FROM dbo.tblusertransaction TXN (NOLOCK)
		INNER JOIN dbo.vw_tbluser USR (NOLOCK)
			ON USR.user_guid = TXN.user_guid
		INNER JOIN dbo.tbllkuplist LKP1 (NOLOCK)
			ON LKP1.lkuplist_mdid = TXN.transactiontype_lkupmdid
	WHERE TXN.active_flag = 1
)
GO

IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'tbluser' and COLUMN_NAME = 'wallet_balance_amt' )
BEGIN
	ALTER TABLE dbo.tbluser ADD wallet_balance_amt DECIMAL(18,2)
END
GO

ALTER VIEW dbo.vw_tbluser
AS
(
	SELECT
		 USR.user_guid
		,USR.user_mdid
		,USR.user_email_id
		,USR.user_first_name
		,USR.user_last_name
		,USR.phone_number
		,USR.email_verified
		,USR.phone_verified
		,USR.user_pwd
		,USR.userlogintype_name
		,USR.last_login_datetime
		,USR.pic_name
		,USR.activeflag
		,USR.accountactiveflag
		,USR.createddatetime
		,USR.createddatetimeutc
		,USR.updateddatetime
		,USR.updateddatetimeutc
		,USR.timestamp_cnt
		,USR.available_withdrawl_cash_amt
		,USR.lifetime_cash_back_amt
		,USR.referral_code
		,USR.referral_amt
		,USR.welcomebonus_guid
		,USR.welcomebonus_amt
		,USR.dob
		,USR.gender
		,ISNULL(B2B.customer_type,'B2C') as customer_type
		,ISNULL(wallet_balance_amt,0) as wallet_balance_amt
	FROM dbo.tbluser USR (NOLOCK)
		 LEFT JOIN dbo.vw_tblb2bcustomer B2B --get b2b details
			ON B2B.phone_number = USR.phone_number 
			AND B2B.sale_agent <> 'Exclusion'
)
GO