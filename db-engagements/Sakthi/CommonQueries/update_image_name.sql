--Refresh master data after image name mapping

SELECT
	logo_circle_name_mobile, concat(store_mdname,'_c_mobile.png')
	,logo_banner_name_mobile, concat(store_mdname,'_banner_mobile.jpg')
	,logo_medium_name, concat(store_mdname,'_logo_medium.png') 
	,*--update s set logo_circle_name_mobile = concat(store_mdname,'_c_mobile.png')--update s set logo_banner_name_mobile  = concat(store_mdname,'_banner_mobile.jpg') --update s set logo_medium_name = concat(store_mdname,'_logo_medium.png')
from tblstore s
where store_mdname IN 
(	
'farmrooter','giva','goodveda','hammer','happyfares','klook','lastpass','livpure','malabar','muscletech','oppoindia','ottplay','pepejeans','quillbot','rforrabbit','sangeethamobiles','shopyvision','snitch','swissbeauty','swisse','symphony','tanishq','upakarma','zepto','apollo247app','avon','bathandbodyworks','beyoung','campusshoes','economist'
)
order by store_mdname


RETURN

--select * from tblstore where store_mdname LIKE '%krishna%'


SELECT
	 store_mdid
	,store_mdname
	,image_url
	,logo_large_name	
	,logo_medium_name	
	,logo_small_name	
	,logo_circle_name_mobile	
	,logo_banner_name_mobile
FROm tblstore	 s
WHERE store_mdname LIKE '%fire%'
ORDER BY 1

/*
	https://s3.ap-south-1.amazonaws.com/www.cazhon.com/app/assets/images/store/

	EXEC sp_get_store_v2 '8d79dca4f164067316d9cd352c6044ac'

	EXEC sp_refresh_masteR_data
*/

SELECT
	logo_large_name, logo_medium_name, logo_small_name,
	logo_circle_name_mobile, logo_banner_name_mobile
	,*--update s set logo_circle_name_mobile = concat(store_mdname,'_c_mobile.png')
	--update s set logo_banner_name_mobile = concat(store_mdname,'_banner_mobile.jpg')
	--update s set logo_large_name = ''
	--update s set logo_medium_name = 'organicharvest_logo_medium.png'
	--update s set logo_small_name = ''
from tblstore s
where store_mdname IN ( 'organicharvest' )

-------

select store_mdname, logo_large_name from dbo.tblstore WHERE logo_large_name is null or logo_large_name NOT LIKE '%large%'

select store_mdname, logo_medium_name from dbo.tblstore WHERE logo_medium_name is null or logo_medium_name NOT LIKE '%medium%'

select store_mdname, logo_small_name from dbo.tblstore WHERE logo_small_name is null or logo_small_name NOT LIKE '%small%'

select store_mdname, logo_circle_name_mobile from dbo.tblstore WHERE logo_circle_name_mobile is null or logo_circle_name_mobile NOT LIKE '%_c_%'

select store_mdname, logo_banner_name_mobile from dbo.tblstore WHERE logo_banner_name_mobile is null or logo_banner_name_mobile NOT LIKE '%banner%'


SELECT operator_mdname from tblrechargeoperator

select operator_mdname, logo_rect_name from dbo.tblrechargeoperator 
--where logo_rect_name is NOT NULL
where operator_mdname in 
(
'r&b'
,'lovebeauty&planet'
,'wow!momo'
,'docubay'
,'wow!china'
,'bath&bodyworks'
,'officedocs'
,'dpaulstravel&tours'
,'marks&spencer'
,'jack&jones'
,'wow!chicken'
,'muthootgoldvoucher'
,'oh!calcutta'
,'myupcharmedicines'
)