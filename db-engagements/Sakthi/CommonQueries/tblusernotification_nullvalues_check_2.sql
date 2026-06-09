/*
select * from tblbonusrewards where bonusrewards_guid = '1A09C742-18BA-4842-A70F-C7A70E4ABFC9'
select * from tblnotificationlist where notification_list_mdid = '3D583611-2FAD-4D92-B315-F3434C6CC3C1'
*/

/*
select notification_type, count(1) from vw_tblusernotification  group by notification_type order by notification_type
select notification_reference_id, count(1) from vw_tblusernotification  group by notification_reference_id order by notification_reference_id
*/

/*
SELECT
	*--SELECT distinct notification_reference_id, notification_list_mdid--update n set n.notification_Reference_id = '7DFDACA6-0974-4ACB-9D84-EAD8A00E7A56'
FROM tblusernotification n
WHERE notification_title LIKE '%welcome%'
and notification_reference_id is null
order by createddatetime desc
*/

/*
SELECT
	*--SELECT distinct notification_reference_id, notification_list_mdid--update n set n.notification_list_mdid = '6D885731-7C35-4F35-9F6C-44FEC4E088F0', notification_title = 'Welcome to CazhOn', notification_message = 'We are happy to have you as our valuable member of the CazhOn Family'
FROM tblusernotification n
WHERE notification_reference_id = '7DFDACA6-0974-4ACB-9D84-EAD8A00E7A56'
order by createddatetime desc
*/


SELECT
	*--SELECT distinct notification_reference_id, notification_list_mdid, notification_title
FROM tblusernotification n
WHERE notification_reference_id IS NULL
order by createddatetime desc



SELECT 
	* --SELECT distinct notification_reference_id, notification_list_mdid, notification_title
FROM tblusernotification 
WHERE notification_title = 'Referral Bonus'
order by createddatetime desc


--select * from tbluserreferral where referral_guid = '8C25F7BF-93F9-40BE-9660-1EAC9496AE8A'


SELECT * FROM tblusernotification  WHERE notification_reference_id IS NULL
SELECT * FROM tblusernotification  WHERE notification_list_mdid IS NULL


SELECT * FROM tblbonusrewards WHERE bonusrewards_guid IN ( 'F8A73053-2172-484D-97AA-44A7F2891398', '354cdf81-c114-47d3-ae82-e74a88cd1733')

SELECT * FROM tblnotificationlist where notification_list_mdid  IN ('D9BBF1B8-6FEF-494D-A02A-E7DE7E0415FA','')
SELECT* FROM tblusernotification  where notification_reference_id = 'F8A73053-2172-484D-97AA-44A7F2891398'
SELECT* FROM tblusernotification  where notification_reference_id = '354cdf81-c114-47d3-ae82-e74a88cd1733'

--SELECT* FROM tblusernotification where notification_title like '%movie%' or notification_message LIKE '%movie%'


--EXEC dbo.sp_get_user_notification @user_guid = '2839478E-8F90-42D4-B3E1-5BB8DE1D763D'

--SELECT* FROM tblusernotification where user_guid = '2839478E-8F90-42D4-B3E1-5BB8DE1D763D'

select * from tblnotificationlist order by createddatetime desc

select * from tbllkuplist where lkuplist_mdid IN ( 'd45d1051-96e4-4f8f-b757-bce472118a22', '1fb53efa-e8f2-421b-929c-2153d8d3839b', '9681b7f4-54ba-4e24-945f-2861f1b9e7d4')

