
SELECT COUNT(1) FROM cazhondev..tbllkupgroupcode--30
SELECT COUNT(1) FROM cazhonuat..tbllkupgroupcode--30

SELECT * FROM cazhondev..tbllkupgroupcode WHERE lkupgroupcode_mdid = 'cbd8035e-4a05-4ca4-b181-1b3a3bf3de39'
SELECT * FROM cazhonuat..tbllkupgroupcode WHERE lkupgroupcode_mdid = 'cbd8035e-4a05-4ca4-b181-1b3a3bf3de39'

SELECT 
	* --delete d--update d set lkupgroupcode_mdid = 'cbd8035e-4a05-4ca4-b181-1b3a3bf3de39'
FROM cazhondev..tbllkupgroupcode d
WHERE lkupgroupcode_code LIKE '@product%'
--and lkupgroupcode_mdid = 'cbd8035e-4a05-4ca4-b181-1b3a3bf3de39'

select 
	* --update t set t.lkupgroupcode_mdid = 'cbd8035e-4a05-4ca4-b181-1b3a3bf3de39'
from cazhondev..tbllkuplist  t
where lkupgroupcode_mdid IN ( SELECT lkupgroupcode_mdid FROM cazhondev..tbllkupgroupcode WHERE lkupgroupcode_code LIKE '@product%' )

SELECT 
	* --delete
FROM cazhonuat..tbllkupgroupcode 
WHERE lkupgroupcode_code LIKE '@product%'

select 
	* 
from cazhonuat..tbllkuplist 
where lkupgroupcode_mdid IN ( SELECT lkupgroupcode_mdid FROM cazhonuat..tbllkupgroupcode WHERE lkupgroupcode_code LIKE '@product%' )

INSERT INTO cazhondev..tbllkupgroupcode 
(lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, comments, active_flag, createddatetime, createddatetimeutc, updateddatetime, updateddatetimeutc, is_editable)
SELECT
	A.*
FROM cazhonuat..tbllkupgroupcode A
	LEFT JOIN cazhondev..tbllkupgroupcode B
		ON B.lkupgroupcode_mdid = A.lkupgroupcode_mdid
WHERE B.lkupgroupcode_mdid IS NULL

INSERT INTO cazhonuat..tbllkupgroupcode 
(lkupgroupcode_mdid, lkupgroupcode_mdname, lkupgroupcode_name, lkupgroupcode_code, comments, active_flag, createddatetime, createddatetimeutc, updateddatetime, updateddatetimeutc, is_editable)
SELECT
	A.*
FROM cazhondev..tbllkupgroupcode A
	LEFT JOIN cazhonuat..tbllkupgroupcode B
		ON B.lkupgroupcode_mdid = A.lkupgroupcode_mdid
WHERE B.lkupgroupcode_mdid IS NULL


---------------------------------


SELECT COUNT(1) FROM cazhondev..tbllkuplist--417
SELECT COUNT(1) FROM cazhonuat..tbllkuplist--437

select * from cazhondev..tbllkuplist where lkuplist_mdid = '03ec9e9e-c613-4c41-ac05-c84f5fe4ae80'
select * from cazhonuat..tbllkuplist where lkuplist_mdid = '03ec9e9e-c613-4c41-ac05-c84f5fe4ae80'

INSERT INTO cazhonuat..tbllkuplist
(lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, image_url, icon_name, comments, active_flag, createddatetime, createddatetimeutc, updateddatetime, updateddatetimeutc, start_date, end_date, lkuplist_display_name)
SELECT
	A.*
FROM cazhondev..tbllkuplist A
	LEFT JOIN cazhonuat..tbllkuplist B
		ON B.lkuplist_mdid = A.lkuplist_mdid
WHERE B.lkuplist_mdid IS NULL

INSERT INTO cazhondev..tbllkuplist
(lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, image_url, icon_name, comments, active_flag, createddatetime, createddatetimeutc, updateddatetime, updateddatetimeutc, start_date, end_date, lkuplist_display_name)
SELECT
	A.*
FROM cazhonuat..tbllkuplist A
	LEFT JOIN cazhondev..tbllkuplist B
		ON B.lkuplist_mdid = A.lkuplist_mdid
WHERE B.lkuplist_mdid IS NULL


---------------------------------