SELECT 
	lifetime_cash_back_amt, available_withdrawl_cash_amt
	,* --update u set lifetime_cash_back_amt = 3000, available_withdrawl_cash_amt = 3000
FROm tbluser u
where user_guid IN (select user_guid from tbluser where user_email_id = 'sakthiprku@gmail.com')

SELECT 
	* 
FROm tblusermoney 
where user_guid IN (select user_guid from tbluser where user_email_id = 'sakthiprku@gmail.com') ORDER BY createddatetime DESC

SELECT 
	* 
FROm tblusertransaction 
where user_guid IN (select user_guid from tbluser where user_email_id = 'sakthiprku@gmail.com') 
and comment_desc = 'Add Money'
ORDER BY createddatetime DESC

--TRUNCATE TABLE tblusermoney

--SELECT * FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@transactionstatus%' 

--delete from tblusertransaction where logged_by_process_nm = 'sp_initiate_user_addmoney'