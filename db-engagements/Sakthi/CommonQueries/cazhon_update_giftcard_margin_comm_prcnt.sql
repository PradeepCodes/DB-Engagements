USE cazhon
GO

SET NOCOUNT ON

DROP TABLE IF EXISTS #tmp_giftcard_margin

;WITH cte_operator_margin  ( store, margin_prcnt ) as
(
SELECT 'Airindia','2.80%' UNION ALL
SELECT 'Aldo','11.00%' UNION ALL
SELECT 'Amazon (On the basis of approval)','0.80%' UNION ALL
SELECT 'Amazon Prime Voucher (On the basis of approval)','8.80%' UNION ALL
SELECT 'Amazon Shopping Voucher (On the basis of approval)','1.30%' UNION ALL
SELECT 'Apollo Pharmacy','4.50%' UNION ALL
SELECT 'AppyHigh Mage AI','13.00%' UNION ALL
SELECT 'AppyHigh Office Docs','13.00%' UNION ALL
SELECT 'AppyHigh Pixel Go','13.00%' UNION ALL
SELECT 'AppyHigh Prime','13.00%' UNION ALL
SELECT 'AppyHigh Pulpy VPN','13.00%' UNION ALL
SELECT 'AppyHigh Scanner Go','13.00%' UNION ALL
SELECT 'Archies','8.00%' UNION ALL
SELECT 'Armani Exchange - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Arrow','8.00%' UNION ALL
SELECT 'Assembly','11.00%' UNION ALL
SELECT 'Aurelia','8.00%' UNION ALL
SELECT 'Auric','27.00%' UNION ALL
SELECT 'Barbeque Nation','4.70%' UNION ALL
SELECT 'Baskin Robbins','8.00%' UNION ALL
SELECT 'Bata','6.00%' UNION ALL
SELECT 'Bath & Body Works','10.00%' UNION ALL
SELECT 'Beverly Hills Polo Club','10.00%' UNION ALL
SELECT 'Beyoung','13.80%' UNION ALL
SELECT 'Big Basket','1.80%' UNION ALL
SELECT 'Black + Decker','6.00%' UNION ALL
SELECT 'Blaupunkt','6.00%' UNION ALL
SELECT 'Blinkit','0.40%' UNION ALL
SELECT 'BlueStone Diamond Jewellery','4.00%' UNION ALL
SELECT 'BlueStone Gold Coin','1.80%' UNION ALL
SELECT 'BlueStone Gold Jewellery','1.80%' UNION ALL
SELECT 'Bombay Shaving Company','14.00%' UNION ALL
SELECT 'BPCL - Petrol Voucher','0.00%' UNION ALL
SELECT 'BrainGymJr','6.00%' UNION ALL
SELECT 'Brooks Brothers - Luxe Gift Card','6.50%' UNION ALL
SELECT 'Business Today','25.00%' UNION ALL
SELECT 'Cafe Delhi Heights','5.00%' UNION ALL
SELECT 'Call it Spring','10.00%' UNION ALL
SELECT 'Candere Diamond Jewellery','4.80%' UNION ALL
SELECT 'Candere Gold Coin','1.80%' UNION ALL
SELECT 'Candere Gold Jewellery','3.00%' UNION ALL
SELECT 'Cello','8.00%' UNION ALL
SELECT 'Charles & Keith','10.00%' UNION ALL
SELECT 'Chicago Pizza','4.50%' UNION ALL
SELECT 'Chumbak','8.00%' UNION ALL
SELECT 'Cleartrip Generic','3.50%' UNION ALL
SELECT 'Cleartrip Hotel','8.00%' UNION ALL
SELECT 'Clovia','10.00%' UNION ALL
SELECT 'Colorplus','7.00%' UNION ALL
SELECT 'Costa Coffee','2.80%' UNION ALL
SELECT 'Croma','0.80%' UNION ALL
SELECT 'Cult Gift Card','6.00%' UNION ALL
SELECT 'Daily Objects','11.00%' UNION ALL
SELECT 'Decathlon','2.80%' UNION ALL
SELECT 'Discovery Annual Plan','15.00%' UNION ALL
SELECT 'Docubay','12.00%' UNION ALL
SELECT 'Dominos Pizza Online','4.00%' UNION ALL
SELECT 'Dpauls','4.00%' UNION ALL
SELECT 'Dune - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Easybuy','7.00%' UNION ALL
SELECT 'Elver','17.00%' UNION ALL
SELECT 'Estele','10.00%' UNION ALL
SELECT 'ET Prime','35.00%' UNION ALL
SELECT 'Euphoria Jewellery Gold Coin','2.80%' UNION ALL
SELECT 'Euphoria Jewellery Silver Coin','2.80%' UNION ALL
SELECT 'Fab Hotels','8.00%' UNION ALL
SELECT 'Fashion Factory','2.80%' UNION ALL
SELECT 'Fastrack','6.00%' UNION ALL
SELECT 'Fastrack Bags','6.00%' UNION ALL
SELECT 'Ferns N Petals','6.00%' UNION ALL
SELECT 'FitPass','15.00%' UNION ALL
SELECT 'Flipkart (On the basis of approval)','1.30%' UNION ALL
SELECT 'Foxtale','15.00%' UNION ALL
SELECT 'Freecultr','10.00%' UNION ALL
SELECT 'Future world','2.80%' UNION ALL
SELECT 'Gaana','12.00%' UNION ALL
SELECT 'GAS - Luxe Gift Card','5.50%' UNION ALL
SELECT 'GIVA','10.00%' UNION ALL
SELECT 'Giva Gold Voucher','1.30%' UNION ALL
SELECT 'Giva silver coin','4.00%' UNION ALL
SELECT 'GRT Jewellers','0.80%' UNION ALL
SELECT 'G-Star Raw - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Hamleys - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Hammer','17.00%' UNION ALL
SELECT 'Healthians','8.00%' UNION ALL
SELECT 'HealthifyMe Smart Plan','12.00%' UNION ALL
SELECT 'Healthkart','8.00%' UNION ALL
SELECT 'Helios','4.50%' UNION ALL
SELECT 'Hidesign','6.00%' UNION ALL
SELECT 'HoiChoi','8.00%' UNION ALL
SELECT 'HP Pay','0.00%' UNION ALL
SELECT 'Hush Puppies','6.00%' UNION ALL
SELECT 'IGP','14.00%' UNION ALL
SELECT 'India Today English','25.00%' UNION ALL
SELECT 'INGLOT','10.00%' UNION ALL
SELECT 'ITC Hotels','4.00%' UNION ALL
SELECT 'Jack & Jones','5.50%' UNION ALL
SELECT 'Jockey','3.80%' UNION ALL
SELECT 'Just Corseca','17.00%' UNION ALL
SELECT 'Kalyan Diamond Jewellery','2.80%' UNION ALL
SELECT 'Kalyan Gold Coins','0.80%' UNION ALL
SELECT 'Kalyan Gold Jewellery','1.30%' UNION ALL
SELECT 'Kama Ayurveda','11.00%' UNION ALL
SELECT 'Ketan Diamond Diamond Jewellery','8.00%' UNION ALL
SELECT 'Ketan Diamond Gold Coin','1.30%' UNION ALL
SELECT 'Ketan Diamond Gold Jewellery','3.80%' UNION ALL
SELECT 'KFC','2.80%' UNION ALL
SELECT 'Kiehl’s','3.50%' UNION ALL
SELECT 'Lenskart','7.00%' UNION ALL
SELECT 'Levis','3.00%' UNION ALL
SELECT 'Livemint','25.00%' UNION ALL
SELECT 'Love, Beauty & Planet','8.00%' UNION ALL
SELECT 'Machaan','10.00%' UNION ALL
SELECT 'Mainland China','10.00%' UNION ALL
SELECT 'Make My Trip General','3.00%' UNION ALL
SELECT 'Make My Trip Holiday','5.00%' UNION ALL
SELECT 'Make My Trip Hotel','5.00%' UNION ALL
SELECT 'Malabar Silver coin','1.80%' UNION ALL
SELECT 'Mama Earth','5.00%' UNION ALL
SELECT 'Marks & Spencer','9.80%' UNION ALL
SELECT 'Matrix','10.80%' UNION ALL
SELECT 'MAX','7.00%' UNION ALL
SELECT 'Max Online','6.80%' UNION ALL
SELECT 'Mediwheel','17.00%' UNION ALL
SELECT 'Melorra Diamond Jewellry','5.00%' UNION ALL
SELECT 'Melorra Gold Jewellry','2.80%' UNION ALL
SELECT 'Mia','1.80%' UNION ALL
SELECT 'MORE','1.80%' UNION ALL
SELECT 'Mothercare - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Muthoot Gold Voucher','2.30%' UNION ALL
SELECT 'Myntra','4.50%' UNION ALL
SELECT 'myUpchar Medicines','1.80%' UNION ALL
SELECT 'Netmeds','8.00%' UNION ALL
SELECT 'Nykaa','5.50%' UNION ALL
SELECT 'Oh! Calcutta','11.80%' UNION ALL
SELECT 'Ola Cabs','0.80%' UNION ALL
SELECT 'Only','5.00%' UNION ALL
SELECT 'Organic India','6.00%' UNION ALL
SELECT 'Pantaloons','5.00%' UNION ALL
SELECT 'Park Avenue','7.00%' UNION ALL
SELECT 'Parx','7.00%' UNION ALL
SELECT 'PC Jewellers Diamond Jewellery','3.80%' UNION ALL
SELECT 'PC jewellers Gold Coins','0.80%' UNION ALL
SELECT 'PC jewellers Gold Jewellery','1.80%' UNION ALL
SELECT 'Pigeon','7.00%' UNION ALL
SELECT 'Pizza Hut','2.80%' UNION ALL
SELECT 'Points for People','2.80%' UNION ALL
SELECT 'Prestige','8.80%' UNION ALL
SELECT 'Puma','8.50%' UNION ALL
SELECT 'PVR Cinemas','5.00%' UNION ALL
SELECT 'R&B','10.00%' UNION ALL
SELECT 'Rangriti','6.00%' UNION ALL
SELECT 'Raymond ready to wear','6.00%' UNION ALL
SELECT 'Reader''s Digest','25.00%' UNION ALL
SELECT 'Relaxo','5.00%' UNION ALL
SELECT 'Reliance Digital','1.80%' UNION ALL
SELECT 'Reliance Jewels','1.80%' UNION ALL
SELECT 'Reliance Jio Store','1.80%' UNION ALL
SELECT 'Reliance JioMart','1.80%' UNION ALL
SELECT 'Reliance Smart','1.80%' UNION ALL
SELECT 'Reliance Smart Point','1.80%' UNION ALL
SELECT 'Reliance Trends','5.00%' UNION ALL
SELECT 'Reliance Trends Footwear','5.00%' UNION ALL
SELECT 'Replay - Luxe Gift Card','5.50%' UNION ALL
SELECT 'SatyaPaul - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Scotch & Soda - Luxe Gift Card','5.50%' UNION ALL
SELECT 'Seniority','6.00%' UNION ALL
SELECT 'Shiva Organic','13.00%' UNION ALL
SELECT 'Shoppers Stop','6.00%' UNION ALL
SELECT 'Shopy Vision','6.00%' UNION ALL
SELECT 'Sigree','9.00%' UNION ALL
SELECT 'Simple','5.50%' UNION ALL
SELECT 'Skechers','5.00%' UNION ALL
SELECT 'Skinn','6.00%' UNION ALL
SELECT 'Skullcandy','8.00%' UNION ALL
SELECT 'Smile Foundation','13.00%' UNION ALL
SELECT 'SonyLiv','15.00%' UNION ALL
SELECT 'Spencer''s Retail','3.00%' UNION ALL
SELECT 'Starbucks','7.00%' UNION ALL
SELECT 'Steve Madden - Luxe Gift Card','6.50%' UNION ALL
SELECT 'SuperBottoms','8.00%' UNION ALL
SELECT 'Superdry - Luxe Gift Card','6.50%' UNION ALL
SELECT 'Sweet Bengal','9.00%' UNION ALL
SELECT 'Swiggy','2.80%' UNION ALL
SELECT 'Taj Experiences','5.00%' UNION ALL
SELECT 'Taneira','6.50%' UNION ALL
SELECT 'Tanishq','0.40%' UNION ALL
SELECT 'TATA Cliq','4.00%' UNION ALL
SELECT 'TEGO','13.00%' UNION ALL
SELECT 'TGI Friday''s','6.00%' UNION ALL
SELECT 'The Beer Café','4.00%' UNION ALL
SELECT 'The Body Shop','3.00%' UNION ALL
SELECT 'The Man Company','7.00%' UNION ALL
SELECT 'The Raymond Shop','7.00%' UNION ALL
SELECT 'Titan','4.00%' UNION ALL
SELECT 'Titan Minimals','7.00%' UNION ALL
SELECT 'TrueFitt & Hill','9.80%' UNION ALL
SELECT 'Uber','1.80%' UNION ALL
SELECT 'Unlimited','5.00%' UNION ALL
SELECT 'V Mart','5.00%' UNION ALL
SELECT 'Veridicus','16.00%' UNION ALL
SELECT 'Vero Moda','5.00%' UNION ALL
SELECT 'VICTORIA''S SECRET','10.00%' UNION ALL
SELECT 'VICTORIA''S SECRET BEAUTY','10.00%' UNION ALL
SELECT 'Vijay Sales','2.80%' UNION ALL
SELECT 'W for Women','8.00%' UNION ALL
SELECT 'Wildcraft','5.00%' UNION ALL
SELECT 'William Penn','3.00%' UNION ALL
SELECT 'Woggles','16.00%' UNION ALL
SELECT 'Wonderchef','10.00%' UNION ALL
SELECT 'Woodland','7.00%' UNION ALL
SELECT 'Wow chicken','7.00%' UNION ALL
SELECT 'Wow China','7.00%' UNION ALL
SELECT 'Wow Momo','7.00%' UNION ALL
SELECT 'Yatra','6.00%' UNION ALL
SELECT 'Zee5','14.80%' UNION ALL
SELECT 'Zomato','1.55%'
) --SELECT * FROM CTE_comm

SELECT
	NEWID() AS operatormargin_guid
	,OPR.operator_guid
	,OPR.operator_mdname
	,1 AS value_from
	,999999 AS value_to
	,CAST(REPLACE(margin_prcnt,'%','') AS NUMERIC(18,2)) AS margin_value
	,dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent') AS margin_commission_lkupmdid
	,dbo.udf_get_ist_date() AS start_date
	,'99991231' AS end_date
	,1 AS activeflag
	,dbo.udf_get_ist_date() AS createddatetime
	,GETUTCDATE() AS createddatetimeutc
INTO #tmp_giftcard_margin
FROM dbo.tblrechargeoperatormargin MRG
	INNER JOIN dbo.tblrechargeoperator OPR
		ON OPR.operator_guid = MRG.operator_guid
		AND OPR.rechargetype_lkupmdid = '9cec1064-7774-48bd-b3b3-0389a0ee6a8f'
		AND OPR.activeflag = 1
	INNER JOIN cte_operator_margin TMP
		ON dbo.udf_removespecialcharacters(TMP.store) = OPR.operator_mdname
WHERE MRG.activeflag = 1
ORDER BY OPR.operator_mdname

PRINT CONCAT('No: of records matching with list provided : ', CAST(@@ROWCOUNT AS VARCHAR))

UPDATE MRG SET
	MRG.end_date = dbo.udf_get_ist_date() - 1
	,MRG.activeflag = 0
	,MRG.updateddatetime = dbo.udf_get_ist_date()
	,MRG.updateddatetimeutc = GETUTCDATE()
FROM dbo.tblrechargeoperatormargin MRG
	INNER JOIN #tmp_giftcard_margin TMP
		ON TMP.operator_guid  = MRG.operator_Guid
WHERE MRG.activeflag = 1		
AND TMP.margin_value <> MRG.margin_value

PRINT CONCAT('No: of records in tblrechargeoperatormargin with activeflag = 0 : ', CAST(@@ROWCOUNT AS VARCHAR))

INSERT INTO dbo.tblrechargeoperatormargin 
( 
	 operatormargin_guid
	,operator_guid
	,value_from
	,value_to
	,margin_value
	,margin_commission_lkupmdid
	,start_date
	,end_date
	,activeflag
	,createddatetime
	,createddatetimeutc
)
SELECT
	 TMP.operatormargin_guid
	,TMP.operator_guid
	,TMP.value_from
	,TMP.value_to
	,TMP.margin_value
	,TMP.margin_commission_lkupmdid
	,TMP.start_date
	,TMP.end_date
	,TMP.activeflag
	,TMP.createddatetime
	,TMP.createddatetimeutc
	--,MRG.margin_value
FROM #tmp_giftcard_margin TMP
	LEFT JOIN dbo.tblrechargeoperatormargin MRG
		ON MRG.operator_guid = TMP.operator_guid
		AND MRG.activeflag = 1
WHERE MRG.operatormargin_guid IS NULL

PRINT CONCAT('No: of records in tblrechargeoperatormargin with activeflag = 0 : ', CAST(@@ROWCOUNT AS VARCHAR))

--SELECT * FROM #tmp_giftcard_margin ORDER BY operator_mdname

SET NOCOUNT OFF