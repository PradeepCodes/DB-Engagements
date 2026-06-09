select * from tbllkuplist where lkuplist_code like '@notificationtype%' and lkuplist_mdid = '9681b7f4-54ba-4e24-945f-2861f1b9e7d4'
order by lkuplist_mdid


select * from tblbonusrewards where bonusrewards_guid = '1045FD66-B04F-4CA0-A385-591A52DD1F5D'

--select notification_type_mdid, count(1) from tblnotificationlist group by notification_type_mdid order by notification_type_mdid


SELECT 
	* --update n set end_date = '9999-12-31', updated_by = NULL, updateddatetime = null, updateddatetimeutc = null
From tblnotificationlist  n
where notification_type_mdid <> 'd45d1051-96e4-4f8f-b757-bce472118a22' 
and active_flag = 1
and notification_list_mdid = '3D583611-2FAD-4D92-B315-F3434C6CC3C1'
order by notification_list_mdid

select * from tblusernotification 
--where notification_reference_id is null or notification_list_mdid is null
order by createddatetime desc


--select notification_list_mdid, count(1) from tblusernotification group by notification_list_mdid order by notification_list_mdid
--select notification_reference_id, count(1) from tblusernotification group by notification_reference_id order by notification_reference_id

select * from vw_tblusertransaction where user_guid = 'D24B797F-A3AE-43F5-8736-F5C914FA91ED' and transaction_date = '2022-07-15'

--cazhon giveaway
SELECT 
	*--update n set notification_reference_id  = 'BBE109B0-80EF-457C-8F3D-25F922985FBD' --update n set notification_list_mdid = 'DCB29895-5992-452A-A936-3B75F652C71C', notification_title = 'CazhOn Giveaway', notification_message = 'Congrats! You won a giveway. Please contact our Team at contact@cazhon.com'
FROM tblusernotification n
WHERE 1=1
--and notification_list_mdid is null
and user_guid = 'D24B797F-A3AE-43F5-8736-F5C914FA91ED'
and notification_date = '2022-07-15'
--and notification_title like '%super%'
order by createddatetime desc
s

SELECT
	*--update n set n.notification_reference_id = transaction_reference_id
FROM tblusernotification N
		inner  join dbo.vw_tblusertransaction t
			on t.user_guid = n.user_guid
			and t.transaction_date = n.notification_date
			and t.transactiontype = 'Shopping Trip'
			--and t.createddatetime = n.createddatetime
			--and t.comment_desc = n.notification_title
			and  datepart(HH,t.createddatetime) = datepart(HH,n.createddatetime)
			and  datepart(MINUTE,t.createddatetime) = datepart(MINUTE,n.createddatetime)
WHERE N.notification_title = 'Super Cool Cashback'
AND N.notification_reference_id IS NULL--38r
and n.user_guid = 'D24B797F-A3AE-43F5-8736-F5C914FA91ED'

