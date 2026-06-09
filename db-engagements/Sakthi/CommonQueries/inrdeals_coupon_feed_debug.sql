--select * from tblcouponfeed order by coupon_id desc

select count(1), min(createddatetime), max(createddatetime) from tblcouponfeed_bkp_21042022--1987	2022-04-17 15:48:42.733	2022-04-21 06:47:43.047
select count(1), min(createddatetime), max(createddatetime) from tblcouponfeed--754	2022-04-21 06:50:07.560	2022-04-21 06:50:26.553

--sELECT * INTO dbo.tblcouponfeed_1 FROM tblcouponfeed--1987

/*
	select count(1) from tblcouponfeed_bkp_21042022
	select count(1) from tblcouponfeed_1
	select count(1) from tblcouponfeed

	truncate table tblcouponfeed

	set identity_insert tblcouponfeed on 
	insert into tblcouponfeed 
	(coupon_url,coupon_label,offer,coupon_code,steps,coupon_desc,expire_date,external_storelogo_id,external_category,couponlogo_id,store_name,vendor,
	createdby,createddatetime,createddatetimeutc,updatedby,updateddatetime,updateddatetimeutc)
	select 
	coupon_url,coupon_label,offer,coupon_code,steps,coupon_desc,expire_date,external_storelogo_id,external_category,couponlogo_id,store_name,vendor,
	createdby,createddatetime,createddatetimeutc,updatedby,updateddatetime,updateddatetimeutc 
	from tblcouponfeed_1
	set identity_insert tblcouponfeed off 
*/
--truncate table tblcouponfeed

