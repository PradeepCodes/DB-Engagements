

/*

	select * from sys.objects 
	where type in ( 'p', 'u' ) 
	and name like '%inv%'
	order by create_date desc

*/


SELECT * FROM tbl_stg_autoinvestment_user --UPDATE tbl_stg_autoinvestment_user SET user_guid = '4DFA2443-AA08-4422-A1DC-1D17767181E5' WHERE phone_number = '+917604879345'
SELECT * FROM tblautoinvestmentuser--TRUNCATE TABLE tblautoinvestmentuser




/*
	EXEC dbo.sp_sync_autoinvestment_user --exec sp_helptext sp_sync_autoinvestment_user

	EXEC dbo.sp_get_autoinvestment_user--exec sp_helptext sp_get_autoinvestment_user
*/

--UPDATE tblautoinvestmentuser SET user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7', phone_number = '+919789246038' WHERE autoinvest_user_id = 7

/*
	UPDATE USR SET
		USR.available_withdrawl_cash_amt = 1000
	FROM dbo.tbluser USR 
	WHERE usr.user_guid = '4DFA2443-AA08-4422-A1DC-1D17767181E5'

	UPDATE USR SET
		USR.available_withdrawl_cash_amt = 5000
	FROM dbo.tbluser USR 
	WHERE usr.user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
*/