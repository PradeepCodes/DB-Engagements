--="SELECT '"&A2&"','"&B2&"','"&C2&"','"&D2&"','"&E2&"' UNION ALL"

DROP TABLE IF EXISTS ##t_store_network_tracking

CREATE TABLE ##t_store_network_tracking  (store VARCHAR(30), network VARCHAR(30), tracking VARCHAR(30), tracking_in_mins INT, validate_days VARCHAR(30), verified_days VARCHAR(30))

INSERT INTO ##t_store_network_tracking  ( store, network, tracking, validate_days, verified_days )
SELECT 'Amazon India','amazon','1hr','30','60' UNION ALL
SELECT 'myntra','admitad','','','91' UNION ALL
SELECT 'myntra','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'myntra','cuelink','5Mins','45','60' UNION ALL
SELECT 'flipkart','admitad','-','-','-' UNION ALL
SELECT 'flipkart','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'flipkart','cuelink','-','-','' UNION ALL
SELECT 'Ajio','admitad','','','97' UNION ALL
SELECT 'Ajio','inrdeals','24-48 hrs','45','60' UNION ALL
SELECT 'Ajio','cuelink','5Mins','45','60' UNION ALL
SELECT 'dominos','admitad','-','-','-' UNION ALL
SELECT 'dominos','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'dominos','cuelink','48hrs','45','60' UNION ALL
SELECT 'Pizza Hut','admitad','-','-','-' UNION ALL
SELECT 'Pizza Hut','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Pizza Hut','cuelink','-','-','-' UNION ALL
SELECT 'Swiggy','admitad','','','100' UNION ALL
SELECT 'Swiggy','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Swiggy','cuelink','5Mins','45','60' UNION ALL
SELECT 'Boat','admitad','','','93' UNION ALL
SELECT 'Boat','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Boat','cuelink','5Mins','45','60' UNION ALL
SELECT 'Firstcry','admitad','-','-','-' UNION ALL
SELECT 'Firstcry','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Firstcry','cuelink','5Mins','45','60' UNION ALL
SELECT 'Mama Earth','admitad','','','58' UNION ALL
SELECT 'Mama Earth','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Mama Earth','cuelink','48hrs','45','60' UNION ALL
SELECT 'makemytrip','admitad','','','48' UNION ALL
SELECT 'makemytrip','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'makemytrip','cuelink','48hrs','45','60' UNION ALL
SELECT 'WOW','admitad','-','-','-' UNION ALL
SELECT 'WOW','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'WOW','cuelink','1hr','45','60' UNION ALL
SELECT 'Netmeds','admitad','-','-','-' UNION ALL
SELECT 'Netmeds','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Netmeds','cuelink','5mins','30','45' UNION ALL
SELECT 'KFC','admitad','-','-','-' UNION ALL
SELECT 'KFC','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'KFC','cuelink','-','-','-' UNION ALL
SELECT 'Mcaffeine','admitad','','','94' UNION ALL
SELECT 'Mcaffeine','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Mcaffeine','cuelink','5mins','45','60' UNION ALL
SELECT 'Health and Glow','admitad','-','-','-' UNION ALL
SELECT 'Health and Glow','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Health and Glow','cuelink','-','-','-' UNION ALL
SELECT 'Apollo Pharmacy','admitad','-','-','-' UNION ALL
SELECT 'Apollo Pharmacy','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Apollo Pharmacy','cuelink','1hr','45','60' UNION ALL
SELECT 'Tata Neu','admitad','-','-','-' UNION ALL
SELECT 'Tata Neu','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Tata Neu','cuelink','-','-','-' UNION ALL
SELECT 'Clovia','admitad','-','-','-' UNION ALL
SELECT 'Clovia','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Clovia','cuelink','-','-','-' UNION ALL
SELECT 'Licious','admitad','-','-','-' UNION ALL
SELECT 'Licious','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Licious','cuelink','-','-','-' UNION ALL
SELECT 'Tata Cliq','admitad','','','88' UNION ALL
SELECT 'Tata Cliq','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Tata Cliq','cuelink','5mins','60','90' UNION ALL
SELECT 'Croma Retail','admitad','','','114' UNION ALL
SELECT 'Croma Retail','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Croma Retail','cuelink','48hrs','45','60' UNION ALL
SELECT 'Godrej Professional','admitad','-','-','-' UNION ALL
SELECT 'Godrej Professional','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Godrej Professional','cuelink','48hrs','45','60' UNION ALL
SELECT 'VOOT','admitad','-','-','-' UNION ALL
SELECT 'VOOT','inrdeals','-','-','-' UNION ALL
SELECT 'VOOT','cuelink','-','-','-' UNION ALL
SELECT 'Socksoho','admitad','-','-','-' UNION ALL
SELECT 'Socksoho','inrdeals','-','-','-' UNION ALL
SELECT 'Socksoho','cuelink','-','-','-' UNION ALL
SELECT 'Karagiri','admitad','-','-','-' UNION ALL
SELECT 'Karagiri','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Karagiri','cuelink','1hr','45','60' UNION ALL
SELECT 'Oziva','admitad','-','-','-' UNION ALL
SELECT 'Oziva','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Oziva','cuelink','5mins','45','60' UNION ALL
SELECT 'Libas','admitad','','','68' UNION ALL
SELECT 'Libas','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Libas','cuelink','5mins','45','60' UNION ALL
SELECT 'Lakme','admitad','','','68' UNION ALL
SELECT 'Lakme','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Lakme','cuelink','48hrs','45','60' UNION ALL
SELECT 'Meesho','admitad','-','-','-' UNION ALL
SELECT 'Meesho','inrdeals','-','-','-' UNION ALL
SELECT 'Meesho','cuelink','-','-','-' UNION ALL
SELECT 'Cadbury Gifting','admitad','-','-','-' UNION ALL
SELECT 'Cadbury Gifting','inrdeals','-','-','-' UNION ALL
SELECT 'Cadbury Gifting','cuelink','5mins','30','45' UNION ALL
SELECT 'Oneplus','admitad','','','109' UNION ALL
SELECT 'Oneplus','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Oneplus','cuelink','-','-','-' UNION ALL
SELECT 'Dell','admitad','-','-','-' UNION ALL
SELECT 'Dell','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Dell','cuelink','-','-','-' UNION ALL
SELECT 'Goibibo','admitad','-','-','-' UNION ALL
SELECT 'Goibibo','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Goibibo','cuelink','48hrs','60','90' UNION ALL
SELECT 'Fresh To Home','admitad','','','34' UNION ALL
SELECT 'Fresh To Home','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Fresh To Home','cuelink','5mins','45','60' UNION ALL
SELECT 'Emirates','admitad','-','-','-' UNION ALL
SELECT 'Emirates','inrdeals','-','-','-' UNION ALL
SELECT 'Emirates','cuelink','-','-','-' UNION ALL
SELECT 'Snapdeal','admitad','','','72' UNION ALL
SELECT 'Snapdeal','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Snapdeal','cuelink','48hrs','60','90' UNION ALL
SELECT 'Adidas','admitad','-','-','-' UNION ALL
SELECT 'Adidas','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Adidas','cuelink','5mins','45','60' UNION ALL
SELECT 'Bookmyshow','admitad','-','-','-' UNION ALL
SELECT 'Bookmyshow','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Bookmyshow','cuelink','-','-','-' UNION ALL
SELECT 'ShopClues','admitad','-','-','-' UNION ALL
SELECT 'ShopClues','inrdeals','-','-','-' UNION ALL
SELECT 'ShopClues','cuelink','-','-','-' UNION ALL
SELECT 'Mc Donalds','admitad','-','-','-' UNION ALL
SELECT 'Mc Donalds','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Mc Donalds','cuelink','-','-','-' UNION ALL
SELECT '1MG','admitad','-','-','-' UNION ALL
SELECT '1MG','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT '1MG','cuelink','-','-','-' UNION ALL
SELECT 'Abhibus','admitad','-','-','-' UNION ALL
SELECT 'Abhibus','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Abhibus','cuelink','-','-','-' UNION ALL
SELECT 'Reliance digital','admitad','-','-','-' UNION ALL
SELECT 'Reliance digital','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Reliance digital','cuelink','-','-','-' UNION ALL
SELECT 'Zivame','admitad','','','72' UNION ALL
SELECT 'Zivame','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Zivame','cuelink','1hr','45','60' UNION ALL
SELECT 'Plum Goodness','admitad','-','-','-' UNION ALL
SELECT 'Plum Goodness','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Plum Goodness','cuelink','48hrs','45','60' UNION ALL
SELECT 'Sugar Cosmetics','admitad','-','-','-' UNION ALL
SELECT 'Sugar Cosmetics','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Sugar Cosmetics','cuelink','24hrs','60','60' UNION ALL
SELECT 'Onsitego','admitad','-','-','-' UNION ALL
SELECT 'Onsitego','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Onsitego','cuelink','5mins','45','60' UNION ALL
SELECT 'Super Bottoms','admitad','-','-','-' UNION ALL
SELECT 'Super Bottoms','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Super Bottoms','cuelink','-','-','-' UNION ALL
SELECT 'Biba','admitad','-','-','-' UNION ALL
SELECT 'Biba','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'Biba','cuelink','5mins','45','60' UNION ALL
SELECT 'ITC E-Store','admitad','-','-','-' UNION ALL
SELECT 'ITC E-Store','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'ITC E-Store','cuelink','-','-','-' UNION ALL
SELECT 'Clickoncare','admitad','-','-','-' UNION ALL
SELECT 'Clickoncare','inrdeals','-','-','-' UNION ALL
SELECT 'Clickoncare','cuelink','5mins','45','60' UNION ALL
SELECT 'GoDaddy','admitad','-','-','-' UNION ALL
SELECT 'GoDaddy','inrdeals','24-48 hrs','40','60' UNION ALL
SELECT 'GoDaddy','cuelink','48hrs','60','90'
GO

UPDATE t SET
	t.tracking_in_mins = CASE
							WHEN tracking = '24-48 hrs' THEN 48 * 60 
							WHEN tracking LIKE '%hrs%'	THEN REPLACE(tracking, 'hrs', '') * 60
							WHEN tracking LIKE '%hr%'	THEN REPLACE(tracking, 'hr', '') * 60
							WHEN tracking LIKE '%mins%'	THEN REPLACE(tracking, 'mins', '')
							WHEN tracking LIKE '%min%'	THEN REPLACE(tracking, 'min', '')
						 END
	,t.validate_days = CASE WHEN validate_days IN ('','-') THEN NULL ELSE validate_days END
	,t.verified_days = CASE WHEN verified_days IN ('','-') THEN NULL ELSE verified_days END
FROM ##t_store_network_tracking t

/*
	SELECT 
		TMP.*
		,MET.store_meta_id
	FROM ##t_store_network_tracking TMP
		LEFT JOIN tblstoremeta MET
			ON MET.store_name = TMP.store
			AND MET.vendor_name = TMP.network
	WHERE MET.store_meta_id IS NULL
	ORDER BY store, network
	
	SELECT * FROM ##t_store_network_tracking WHERE store LIKE '%' + network + '%'

*/


UPDATE MET SET
	 MET.tracking_in_mins = TMP.tracking_in_mins
	,MET.validate_days = TMP.validate_days
	,MET.verified_days = TMP.verified_days
	,MET.updateddatetime = GETDATE()
	,MET.updateddatetimeutc = GETUTCDATE()--SELECT *--SELECT DISTINCT TMp.store, TMP.network, MET.vendor_name
FROM dbo.tblstoremeta MET
	INNER JOIN ##t_store_network_tracking TMP
		ON TMP.store = MET.store_name
		 AND CASE WHEN TMP.store LIKE '%' + TMP.network + '%' THEN 'Direct' ELSE TMP.network END = MET.vendor_name
WHERE (ISNULL(MET.tracking_in_mins,-999) <> ISNULL(TMP.tracking_in_mins,-999)
OR ISNULL(MET.validate_days,-999) <> ISNULL(TMP.validate_days,-999)
OR ISNULL(MET.verified_days,-999) <> ISNULL(TMP.verified_days,-999))

/*
SELECT  DISTINCT tracking_in_mins, validate_days, verified_days from ##t_store_network_tracking ORDER BY tracking_in_mins, validate_days, verified_days
SELECT  DISTINCT tracking_in_mins, validate_days, verified_days from tblstoremeta ORDER BY tracking_in_mins, validate_days, verified_days



SELECT * FROM ##t_store_network_tracking WHERE tracking_in_mins = 60 and validate_days = 30 and verified_days = 60
SELECT * FROM tblstoremeta WHERE tracking_in_mins = 60 and validate_days = 30 and verified_days = 60
SELECT * FROM tblstoremeta where store_name = 'amazon india'

*/

/*

	SELECT distinct  store, tracking_in_mins, validate_days, verified_days from  ##t_store_network_tracking--130
	SELECT distinct  store_name, tracking_in_mins, validate_days, verified_days from  tblstoremeta WHERE tracking_in_mins IS NOT NULL OR validate_days IS NOT NULL OR verified_days IS NOT NULL--91

	SELECT * FROM ##t_store_network_tracking WHERE store LIKE '%reliance%'
	SELECT * FROM tblstoremeta WHERE store_mdname LIKE '%reliance%' ORDER BY store_mdname

	--SELECT max(createddatetime) FROM dbo.tblstoremeta

*/

SELECT distinct  store, tracking_in_mins, validate_days, verified_days from ##t_store_network_tracking
except
SELECT distinct  store_name, tracking_in_mins, validate_days, verified_days from tblstoremeta ORDER BY tracking_in_mins, validate_days, verified_days

SELECT distinct  store_name, tracking_in_mins, validate_days, verified_days from tblstoremeta 
except
SELECT distinct  store, tracking_in_mins, validate_days, verified_days from ##t_store_network_tracking ORDER BY tracking_in_mins, validate_days, verified_days