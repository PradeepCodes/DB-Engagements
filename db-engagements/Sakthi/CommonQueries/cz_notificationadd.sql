select * from tblnotificationlist order by start_date desc

--select * from tbllkuplist where lkuplist_code like '%notificationtype%'

--EXEC dbo.sp_get_user_notification
/*
	DECLARE @status INT
	EXEC dbo.sp_save_notification_list
		  @notification_type_mdid = 'd45d1051-96e4-4f8f-b757-bce472118a22'
		,@notification_title = 'Myntra'
		,@notification_description = 'Diwali Sale | The Festival of Deal - Ights ! 50-80% off | Best of Women''s Wear | Up to 6% Additional Cash Back'
		,@open_new_tab = 1
		,@redirect_url = 'https://www.cazhon.com/myntra.store'
		,@image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/'--https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/
		,@image_name = 'cazhon_alert.jpg'
		,@start_date = '2022-10-12'
		,@end_date = '2022-10-18'
		,@notification_publish_type_mdid = '545598da-9f42-4cec-9cae-3401021ab027'
		,@status = @status OUTPUT
*/

	--update tblnotificationlist 
	----set start_date = '2022-08-05' 
	--set notification_title = 'Mcaffeine - Raksha Bandha Offer', redirect_url = 'https://www.cazhon.com/mcaffeine.store'
	----where start_date = '2022-08-08'
	--where notification_list_mdid = '02FAF604-F790-4225-BAA7-E403E769728B'


--select 
--	* --update t set t.redirect_url  = 'https://twitter.com/CazhOn/status/1573577821187735552', image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/',image_name = 'cazhon_giveaway.jpg'
--	--update t set t.image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/notification/'
--from tblnotificationlist  t
--WHERE t.notification_title = 'AJIO - ALL STARS SALE'
--order by start_date desc