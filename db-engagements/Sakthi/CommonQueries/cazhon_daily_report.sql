Use cazhon
GO

/* run this at morning */
EXEC dbo.sp_get_daily_report
GO

/* run this at evening */
DECLARE @dt DATE = GETDATE()
EXEC dbo.sp_get_daily_report @dt
GO

/*
	select 
		'tblshoppingtrip' 'tblshoppingtrip',
		u.user_email_id, st.store_name,
		l.lkuplist_name, is_Cashback_updated, s.createddatetime,
		 s.*
	from tblshoppingtrip s inner join tbllkuplist l on l.lkuplist_mdid = s.shoppingtripstatus_lkupmdid
		inner join dbo.tbluser u on u.user_guid = s.user_guid
		inner join dbo.tblstore st on st.store_mdid = s.store_mdid
	WHERE CONVERT(DATE,s.createddatetime) = '20220324'
	ORDER BY user_email_id, st.store_name
*/