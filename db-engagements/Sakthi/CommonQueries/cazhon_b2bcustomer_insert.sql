SET NOCOUNT ON

DROP TABLE IF EXISTS #t_tmp_b2bcustomer

CREATE TABLE #t_tmp_b2bcustomer (s_no INT IDENTITY(1,1), customer_name VARCHAR(30), phone_number VARCHAR(15), location VARCHAR(120), pincode VARCHAR(10), shop_type VARCHAR(60), sale_agent VARCHAR(30) )

INSERT INTO #t_tmp_b2bcustomer (customer_name, phone_number, location, pincode, shop_type, sale_agent)
SELECT 'Venkatesh','6381421415','Valaisaiyour','636122','E - sevai','Shanawas'  UNION ALL
SELECT 'Kannan.RR','9597399931','Sukkampatti','636122','Grocery Shop','Shanawas'  UNION ALL
SELECT 'Manivannan.K','9843237115','Thiruvannamalai','606601','E - sevai','Divya'  UNION ALL
SELECT 'Ramesh','9080464507','Konganapuram','637102','Recharge Shop','Shanawas'  UNION ALL
SELECT 'RR Maligai Shop','8526876171','Sukkampatti','636122','Grocery Shop','Shanawas'  UNION ALL
SELECT 'Kavitha','7845671699','D.Pallapatti','','Grocery Shop','Shanawas'  UNION ALL
SELECT 'Sriram ','6381666834','KRP Dam - Krishnagiri','','E - sevai','Janani'  UNION ALL
SELECT 'Kader','9677962250','Papanasam','','E - sevai','Divya'  UNION ALL
SELECT 'Tirupathi ','9629963889','Ayothiyapattinam','','E - sevai','Shanawas'  UNION ALL
SELECT 'Dhanapalan','9942633757','Vellarivelli','','E - sevai','Shanawas'  UNION ALL
SELECT 'Deva','9578860278','Yercurd','','E - sevai','Shanawas'  UNION ALL
SELECT 'Adhavan ','9578876767','Thondamanginam / Karur','','E - sevai','Divya'  UNION ALL
SELECT 'Ayyan','8220802077','Kothampatty','','E - sevai','Shanawas'  UNION ALL
SELECT 'Sudha ','8248334144','Seppakkam & Post ,Veppur','','E - sevai','Divya'  UNION ALL
SELECT 'Pachchiya ','8883473475','Puliyampatti - Dharmapuri','','E - sevai','Divya'  UNION ALL
SELECT 'Ramraj ','9952589409','Asanur','','E - sevai','Divya'  UNION ALL
SELECT 'Vijayakumar ','6382576445','Jalagandapuram road','','E - sevai','Shanawas'  UNION ALL
SELECT 'Seetharaman ','7548828757','Jalagandapuram ','','E - sevai','Shanawas'  UNION ALL
SELECT 'P V Saravanan ','9629117091','Onnupuram','','E - sevai','Janani'  UNION ALL
SELECT 'Raja','7826815990','Vellalapuram','','E - sevai','Janani'  UNION ALL
SELECT 'R.MANI','7598128258','Vilupuram','','E - sevai','Divya'  UNION ALL
SELECT 'Lalitha','7539939960','Salem - Chinnathirupathi','636008','Stationery Shop','Shanawas'  UNION ALL
SELECT 'Gobika Computers & Xerox','9524525459','Pudukottai','622001','Xerox Shop ','Divya'  UNION ALL
SELECT 'VM Arunkumar','9894402561','Pudukottai','622001','E - sevai','Divya'  UNION ALL
SELECT 'RAMJI ONLINE CENTRE','9677489448','Perambalur','621212','E - sevai','Janani'  UNION ALL
SELECT 'KV NETWORLD','9003350066','Thoothikodi ','628001','E - sevai','Divya'  UNION ALL
SELECT 'Sudha venkat','8754340376','Perambalur','621212','E - sevai','Divya'  UNION ALL
SELECT 'Ayyan Online ','8523971397','Trichy','','E - sevai','Divya'  UNION ALL
SELECT 'Zameer','9655998598','Salem ','636007','Shop','Shanawas'  UNION ALL
SELECT 'Devi xerox Shop','9944372637','Edappadi','636105','Xerox Shop ','Shanawas'  UNION ALL
SELECT 'Ramesh','9994823929','Edappadi','636105','Shop','Mani .G'  UNION ALL
SELECT 'Yuvan shankar','9609972402','','','Shop','Divya'  UNION ALL
SELECT 'Jaisurya','9952601851','Edappadi','636105','Shop','Shanawas'  UNION ALL
SELECT 'Vasantham ','9942445272','Chithoor','','Gorcey Shop','Shanawas'  UNION ALL
SELECT 'Venus.t','8870607707','','','Shop','Shanawas'  UNION ALL
SELECT 'VKS (E-Seva)','9488493396','thumbaipatti - Madurai','','Shop','Shanawas'  UNION ALL
SELECT 'Prabhu ','7871278617','Thiruvanamalai','','E-Sevai','Divya'  UNION ALL
SELECT 'Lavanya','8637496150','Coimbatore','641001','Shop','Divya'  UNION ALL
SELECT 'Kavitha','7826868368','Perumapalayam','636122','Shop','Shanawas'  UNION ALL
SELECT 'Hari','9442018807','Erumapatti','637013','Shop','Shanawas'  UNION ALL
SELECT 'Rajendran E','8667750677','Varada raja perumal kovil','636201','Shop','Divya'  UNION ALL
SELECT 'Saravanan service','8056789831','Sevanthampalayam','641606','Service Centre','Divya'  UNION ALL
SELECT 'Samuvel E-sevai','9047772244','Katchupalli','637102','Shop','Shanawas'  UNION ALL
SELECT 'Mani Electronics','9791406117','Puthukottai','622001','Shop','Divya'  UNION ALL
SELECT 'Suba','7871278323','','','Shop','Divya'  UNION ALL
SELECT 'Rajasekaran','9244446000','Valaisaiyour','','Shop','Shanawas'  UNION ALL
SELECT 'Tamilarasu','9003499009','Coimbatore','641001','Shop','Janani'  UNION ALL
SELECT 'Baskar','8668089182','','','Shop','Divya'  UNION ALL
SELECT 'UK NET CENTER','9677906836','Erode','638001','Shop','Janani'  UNION ALL
SELECT 'PV Saravanan','9443630018','Thiruvanamalai','606601','Shop','Divya'  UNION ALL
SELECT 'Raj','8838589877','Ayothiyapattinam','636103','Shop','Shanawas'  UNION ALL
SELECT 'City Mobile Repair Sjop','9025534325','Salem','636007','Mobile service shop','Shanawas'  UNION ALL
SELECT 'Mothers Mobile','9500579574','Adivaram - Kondapanaikkanpatti','636008','Mobile sale & service','Vinoth'  UNION ALL
SELECT 'Mohan  maligai','9025198011','Salem ','636007','Grocery Shop','Shanawas'  UNION ALL
SELECT 'Raj kumar ','9787540540','Udayapatti','636140','Annai Medical ','Mani V'  UNION ALL
SELECT 'Senthil Kumar','9486533900','Udayapatti','636140','Sabari Store','Mani V'  UNION ALL
SELECT 'Sam','9600392493','Udayapatti','636140','Angle Store','Mani V'  UNION ALL
SELECT 'Sam ','8883344663','Udayapatti','636140','Jayraj Maligai ','Mani V'  UNION ALL
SELECT 'Vishva / Pasupathi','9344874297','Udayapatti','636140','Guna Mobiles ','Mani V'  UNION ALL
SELECT 'Palanisammy ','9894669652','Udayapatti','636140','Shop','Mani V'  UNION ALL
SELECT 'Periyanan','9952546584','Salem Arts College','636007','Sha Mobiles Service','Shanawas'  UNION ALL
SELECT 'Mohd','9567406908','Hasthampatti','636007','Service Shop','Shanawas'  UNION ALL
SELECT 'Shanmugam','8680807007','Chinna Tirupathi','636008','Service Shop','Shanawas'  UNION ALL
SELECT 'Supreme Medicals','8438381128','Pillaiyar Nagar','636007','Medical Shop','Shanawas'  UNION ALL
SELECT 'Usha','9095340070','Salem','636007','Service Shop','Shanawas'  UNION ALL
SELECT 'Srikanth','6369852529','Salem','636007','Sha Mobiles Service','Shanawas'  UNION ALL
SELECT 'Lucky Mobiles','9123550080','Ponnamapet','636001','Lucky Mobile Service','Shanawas'  UNION ALL
SELECT 'Senthil','9880965082','Ponnamapet','636001','SRS Mobile Service','Shanawas'  UNION ALL
SELECT 'Sanjay','9944781069','Ponnamapet','636001','Sanjay Mobiles Phones','Shanawas'  UNION ALL
SELECT 'Shafi','9940866332','Agraharam','636001','SR Mobiles & Wathces','Shanawas'  UNION ALL
SELECT 'Sunil','7708509737','Ammapet','636003','Shanti Mobiles and electronics','Shanawas'  UNION ALL
SELECT 'Shanmugavel','9003967508','Old suramangalam','636005','Mobile Corner','Shanawas'  UNION ALL
SELECT 'Sakthivel','9942045135','5Roads','636004','Sakthi vel RDS Cellcorner ','Shanawas'  UNION ALL
SELECT 'Mohamed Ithris','7871965096','Junction','636005','Mobile Service Shop','Shanawas'  UNION ALL
SELECT 'Kamran ','7309842272','Jamalapuy - Bihar','811214','Kamran Mobile service','Shanawas'  UNION ALL
SELECT 'Arunprabhu','9944615582','Market street perambalur','621212','Velan xerox service','Divya'  UNION ALL
SELECT 'Irfan','8248008438',' Puthu road','636005','Mr.mobiles','Mani V'  UNION ALL
SELECT 'Dinesh Kumar','9976441944','5 Roads','636004','Dinesh Mobiles & Service','Mani V'  UNION ALL
SELECT 'Jayaraman ','8825778827','Attur','636141','Ramji mobiles','Shanawas'  UNION ALL
SELECT 'Balaji ','9865777678','Attur','636141','Balaji Enterprises','Shanawas'  UNION ALL
SELECT 'Sadham','8344488946','Attur','636141','100 Xpress Mobile shop','Shanawas'  UNION ALL
SELECT 'N.Shajith','9080397088','Attur','636141','Shajith.Network Electronics','Shanawas'  UNION ALL
SELECT 'Ramesh','7010084008','Attur','636141','RMP Mobiles','Shanawas'  UNION ALL
SELECT 'Bharathi','9894593893','Attur','636141','Kalai mobiles','Shanawas'  UNION ALL
SELECT 'Moorthy ','8438251002','vazhapady ','636111','New sakthi Electronics','Shanawas'  UNION ALL
SELECT 'Adiyaman ','9943615252','sechanchavadi','636111','Paruthi store','Shanawas'  UNION ALL
SELECT 'Manikandan','9884774547','vazhapady ','636115','Natpavai Enterprices','Shanawas'  UNION ALL
SELECT 'Niyaz Ahamed','9976797070','Yercurd','636601','Fathima Mobiels','Shanawas'  UNION ALL
SELECT 'Mohammed Inrahim','9751309326','Yercurd','636601','Fathima Stores','Shanawas'  UNION ALL
SELECT 'Ramesh Babu','9976797179','Yercurd','636601','Maheshwari Stores','Shanawas'  UNION ALL
SELECT 'Gopika /computer','9994673752','Yercurd','636601','yercurd Mobile','Shanawas'  UNION ALL
SELECT 'Yuvaraj ','8148230862','Kakkampadi - Yercurd','636601','yuvaraj stores','Shanawas'  UNION ALL
SELECT 'Balaji ','9488386332','BusStand - Yercurd','636601','Mobiles Stores','Shanawas'  UNION ALL
SELECT 'Anto ','9488081776','Nagalur yercurd','636602',' annai store','Shanawas'  UNION ALL
SELECT 'Murugaperumal ','8124902094','Ramanathapuram - Thutukoodi','623135','Selvam Store ','Shanawas'  UNION ALL
SELECT 'Mohinuddin Ali','7363800993','West Bengal','721636','Mr.Enterprise Mobile shop','Shanawas'  UNION ALL
SELECT 'Kabil','9790605807','New Bustand - Salem ','636004','Lovely Mobile Shop','Shanawas'  UNION ALL
SELECT 'Ismail ','9788359396','Salem','636001','Freinds mobiles','Shanawas'  UNION ALL
SELECT 'Karthick','7871431837','Vincent - Salem','636007','Kumaran Mobiles','Shanawas'  UNION ALL
SELECT 'Anand','9487997443','Near Holy Angels','636016','ASB Stores','Shanawas'  UNION ALL
SELECT 'Syed Abdul Kader','8973903133','Puduukottai','622001','Royal net cafe','Divya'  UNION ALL
SELECT 'Kumar','8248721556','Annadanapatti','636002','PRT agencies','Shanawas'  UNION ALL
SELECT 'Ragavan ','9944412261','Karuppur','636012','Jai mobiles','Shanawas'  UNION ALL
SELECT 'Gokulnath','9790635907','Vellalapatti ','636012','Mathi mobiles ','Shanawas'  UNION ALL
SELECT 'Saravanan.M','8778686745','Vellalapatti ','636012','Jaswanth mobiles','Shanawas'  UNION ALL
SELECT 'Beniskumar ','6369954343','Vattakadu ','636012','Annai Kanani Mayyam','Shanawas'  UNION ALL
SELECT 'Ramesh .S','9786860970','vellalapatti',' 636012','Anitha fancy store','Shanawas'  UNION ALL
SELECT 'Jai','8807656007','Karuppur','636012','Jai mobiles ','Shanawas'  UNION ALL
SELECT 'Arun','9384623712','Yercurd','636012','Friends Mobiles','Shanawas'  UNION ALL
SELECT 'Boobalan','8531832421','Sukkampatti','636122','Grocery Shop','Shanawas'  UNION ALL
SELECT 'Ranga Raj','9363535243','Edapaddi','637101','Sri Ranga Stores','Shanawas'  UNION ALL
SELECT 'Suriya Prabhu','9597225438','5 Road - Salem','636004','Sri Sha Mobiles ','Mani V'  UNION ALL
SELECT 'Sakthivel .K','9944452399','Dalmia','636004','E-sevvai Maiyam','Shanawas'  UNION ALL
SELECT 'Wifi Mobiles','6382768398','Hasthampatti','636007','Service Shop','Shanawas'  UNION ALL
SELECT 'Senthil','8144335588','Kollapatty','636030','Mathi communication','Shanawas'  UNION ALL
SELECT 'Divya','9655401713','Ramapuram Pudur - Nammakal','637001','Divya Stores','Shanawas'  UNION ALL
SELECT 'Venba Xerox','9578932783','Valasaiyoor','636122','E-sevvai Maiyam','Shanawas'  UNION ALL
SELECT 'Natarajan','8428456542','Salem - Maravaneri','636007','E-sevvai Maiyam','Shanawas'  UNION ALL
SELECT 'loganathan','9894651671','Ammapet','636003','Selvi mobiles','Shanawas'  UNION ALL
SELECT 'Bharat','9787859479','Ammapet','636003','Karthik stores','Shanawas'  UNION ALL
SELECT 'Mani','9345582232','Pattaikovil','636001','M.S. Mobiles','Shanawas'  UNION ALL
SELECT 'Sheik Farid','7373874343','Narasingapuram/Attur','636141','Tamilnadu mobiles','Shanawas'  UNION ALL
SELECT 'Raja ','9442798472','Ponnamapet','636001','','Shanawas'  UNION ALL
SELECT 'Riyas','8122787887','sevapet ','636002','Cosmo Mobiles','Shanawas'  UNION ALL
SELECT 'Kanan','9360676376','Ammapet','636003','GK mobiles','Shanawas'  UNION ALL
SELECT 'Shahul','9842541786','Ammapet','636003','Venus mobiles','Shanawas'  UNION ALL
SELECT 'Soundar','9025986949','Pattaikovil','636001','A.K','Shanawas'  UNION ALL
SELECT 'Abdul','9952477693','Gugai','636006','Ziara Xerox','Shanawas'  UNION ALL
SELECT 'Thangamani','6379369793','','','','Shanawas'  UNION ALL
SELECT 'Durai Vanitha','9626366684','Mettupatti','636111','Sabrish Mobiles','Shanawas'  UNION ALL
SELECT 'Mani','9750271858','Pedanayakanpalayam','636109','Five star mobiles','Shanawas'  UNION ALL
SELECT 'Anbu','6379605763','Pedanayakanpalayam','636109','Anbu Mobiles','Shanawas'  UNION ALL
SELECT 'Rajasekhar','7667003838','Pedanayakanpalayam','636109','Yes mobiles','Shanawas'  UNION ALL
SELECT 'Selvamani','7904332725','Attur','636108','Isai mobiles and systems','Shanawas'  UNION ALL
SELECT 'Senthil.A','7550345994','Attur','636108','Tamillan mobiles','Shanawas'  UNION ALL
SELECT 'Vinoth','7810086617','Salem - New Bustand','636005','Sha Mobiles','Shanawas'  UNION ALL
SELECT 'Beniskumar.2','9159924344','Vattakadu','636012','E-sevvai Maiyam','Shanawas'  UNION ALL
SELECT 'Mahendran','8682807710','Sukkampatti','636122','E-sevvai Maiyam','Shanawas'  UNION ALL
SELECT 'Ragupathi','8870868443','Thulukanur  - Attur','636108','Sri vinayaga mobile service','Shanawas'  UNION ALL
SELECT 'Mahendran','7708083656','Attur','636108','Sri vaari mobiles','Shanawas'  UNION ALL
SELECT 'Prakash','9894293339','Attayampatti','','Lithika computers','Shanawas'  UNION ALL
SELECT 'Devi kala','6380018644','Panamarutpatti','','Kpr mobiles','Shanawas'  UNION ALL
SELECT 'Gopi','9344146379','Belur','','Viji mobiles','Shanawas'  UNION ALL
SELECT 'Mohan raj','9865881009','','','','Shanawas'  UNION ALL
SELECT 'Majeedmullan199','8157907044','Ammapet','','Cell point','Seetha'  UNION ALL
SELECT 'Sulaiman','9003319169','','','Start mobiles','Shanawas'  UNION ALL
SELECT 'Logabharathi','8825538470','junction -railyway station','','Sri bharathi mobiles','Seetha'  UNION ALL
SELECT 'sasakumar','9003228156','sengalpatu','','sasacreation','Seetha'  UNION ALL
SELECT 'vimalraj','9551515638','anoor(senkalpaatu)','','pn store','Seetha'  UNION ALL
SELECT 'Pradeep','9952203394','Madhurai','','Mobile shop','Shanawas'  UNION ALL
SELECT 'Manirathinam','9976581117','New bus stand','','Mani Mobiles','Shanawas'  UNION ALL
SELECT 'Rajesh','7200706832','Attur','636108','Rajesh mobiles','Shanawas'  UNION ALL
SELECT 'Rajesh','8122006832','Attur','636108','Rajesh mobiles','Shanawas'  UNION ALL
SELECT 'Revathi','6379344146','Saminathapuram','','Om muruga','Seetha'  UNION ALL
SELECT 'Mathiyalagan','9080525219','Omalur','','Sasthi e sevai','Shanawas'  UNION ALL
SELECT 'Karthick','6381955018','sivathapuram','','karthick multiple service centre','Seetha'  UNION ALL
SELECT 'periyannan','6382339743','Salem','636007','5g mobiles','Shanawas'  UNION ALL
SELECT 'prabhu user[karur]','9344895764','karur','','','Seetha'  UNION ALL
SELECT 'Ramesh','7845717537','Attur,old bustand','636108','Selvi Mobiles','Shanawas'  UNION ALL
SELECT 'Anbu 2','9344195911','Pedanayakanpalayam','636109','Anbu Mobiles','Shanawas'  UNION ALL
SELECT 'Vikram','9514983015','Salem','636007','Xerox point','Shanawas'  UNION ALL
SELECT 'Pandiyan','9443961737','Salem','636007','Shop','Shanawas'  UNION ALL
SELECT 'Mohammad Zayed','9087536399','Salem','636007','Shop','Shanawas'  UNION ALL
SELECT 'Krishnan','9789390904','Attur','636108','SN Mobiles','Shanawas'  UNION ALL
SELECT 'Vasu','9566886528','Ponnamapet','636001','Vasu mobile service&sales','Shanawas'  UNION ALL
SELECT 'Murali','8667226990','Ponnamapet','636001','Shop','Divya'  UNION ALL
SELECT 'Velraj','7904821234','Ponnamapet','636001','Shop','Divya'  UNION ALL
SELECT 'Sivaraj','9952391253','Salem','636007','Shop','Shanawas'  UNION ALL
SELECT 'Sadiq','9047835073','Salem','636007','Shop','Divya'  UNION ALL
SELECT 'Rajaganapathi','9940967496','Salem','636007','Shop','Divya'  UNION ALL
SELECT 'Thamilanmari','6385646250','Salem','636001','Shop','Divya'  UNION ALL
SELECT 'Salem mobiles','9952291814','Salem','636001','Edappadi','Shanawas'  UNION ALL
SELECT 'Ragavendaran','9944392876','Salem','636007','shop','Divya'  UNION ALL
SELECT 'Revathi','8248099415','Salem','636001','shop','Divya'  UNION ALL



SELECT 'Raja','9894453339','Shevapat','636002','Sree Ram Traders','Saravanan'  UNION ALL
SELECT 'Prasath','7598578192','Karuppur','636012','Gugan pharmacy ','Saravanan'  UNION ALL
SELECT 'Devipriya','8144417871','Karuppur','636002','S.K Xerox  shop','Saravanan'  UNION ALL
SELECT 'mohan babu','9003967349','Kondalampatty','636010','Jos mobiles','Saravanan'  UNION ALL
SELECT 'Jayaram','9489652510','Kichipalayam','636015','J.V Communication ','Saravanan'  UNION ALL
SELECT 'Govindharaj','9976221020','Kakapalayam','6367504','Classic Mobile shop','Saravanan'  UNION ALL
SELECT 'Manikandan','9042013507','Kakapalayam','6367504','A ToZ Mobile shop','Saravanan'  UNION ALL
SELECT 'Karthik raja','8667328020','Chitthur','6367504','Haripriya shop','Saravanan'  UNION ALL
SELECT 'Mahendran','9894244368','Old bus stand','636001','Guru Pharmacy','Saravanan'  UNION ALL
SELECT 'Majisa','8220031144','Gugai','636006','Majisa mobile Spares','Saravanan'  UNION ALL
SELECT 'Karthick','8668051007','Kakapalayam','636504','Sri Crazy boys','Saravanan'  UNION ALL
SELECT 'Babar','7373496886','Shevapat','636002','Hi mobile shop','Saravanan'  UNION ALL
SELECT 'Sridhar','9787939918','Shevapat','636002','Sri mobile and services','Saravanan'  UNION ALL
SELECT 'Manikandan','8825855801','Jagari ammapalyam','636302','S.M EZHIL MALIGAI','Saravanan'  UNION ALL
SELECT 'Kaviya','9943023420','Shevapet','636002','S.K Mobile shop','Saravanan'  UNION ALL
SELECT 'Senthilkumar','9080970169','Magudanchavadi','637103','GVS Stationery Notebook shop','Saravanan'  UNION ALL
SELECT 'Gowtham','8056625477','Magudanchavadi','637103','Gowtham mobiles','Saravanan'  UNION ALL
SELECT 'Madesh','9750303184','Magudanchavadi','637103','Maruthi Online mobile services','Saravanan'  UNION ALL
SELECT 'Nivash ','7200730090','Omalur','636011','Kowsik Cell shop','Saravanan'  UNION ALL
SELECT 'Velmurugan','9626188653','Magudanchavadi','637101','Mobile park','Saravanan'  UNION ALL
SELECT 'sri vinesh','9080455414','Magudanchavadi','637101','Sri mobiles ','Saravanan'  UNION ALL
SELECT 'Keerthana','8870730643','Shevapat','636002','V.T.R mobile shop','Saravanan'  UNION ALL
SELECT 'Angappan','7010152585','Muthunayaganpatti','636302','Sri P.K.S Xerox ','Saravanan'  UNION ALL
SELECT 'Abul','9894101278','Shevapet','636002','Stardegan cellur','Saravanan'  UNION ALL
SELECT 'Mohammed asif','6382917121','Gugai','636006','M.S Mobiles','Saravanan'  UNION ALL
SELECT 'Elango','97888 53033','Saminathapuram','636009','MM Studio&Xerox','Saravanan'  UNION ALL
SELECT 'chanrasekar','8667608153','New bus stand','636004','London mart','Saravanan'  UNION ALL
SELECT 'yazhni','7904928338','Magudanchavadi','637103','Vetrivel Stationary ','Saravanan'  UNION ALL
SELECT 'Kavitha','9659234589','Magudanchavadi','637103','VelanStationary ','Saravanan'  UNION ALL
SELECT 'Suresh','6379070345','Magudanchavadi','637103','Friends mobiles','Saravanan'  UNION ALL
SELECT 'Sathish','9750074180','Magudanchavadi','637103','ST mobiles','Saravanan'  UNION ALL
SELECT 'A.Murugan','9894573868','Magudanchavadi','637103','Sivasakthi sillk','Saravanan'  UNION ALL
SELECT 'Rajkaml','8056678123','Magudanchavadi','637103','Bharathi school Needs','Saravanan'  UNION ALL
SELECT 'Govindharaj','9994398638','Kakapalayam','636504','Classic. Mobile shop','Saravanan'  UNION ALL
SELECT 'Logesh','7639562837','Elampillai','637502',' Kalai mobiles','Saravanan'  UNION ALL
SELECT 'Sivakumar','9092878764','Chinnapampatti','636306','Sri vinaga mobiles','Saravanan'  UNION ALL
SELECT 'Suganish','8903062623','Chinnapampatti','636306','Sri vinush pharmacy &Xerox ','Saravanan'  UNION ALL
SELECT 'Vadivel','7010436988','Chinnapampatti','636306','Rajeshwari mobiles','Saravanan'  UNION ALL
SELECT 'Thiru','6383396960','Elampillai','637502','Happy Deals','Saravanan'  UNION ALL
SELECT 'Rajkamal','9629856123','Ammapet','636003','Bharathi school needs','Saravanan'  UNION ALL
SELECT 'Karthick','8825720835','Agraharam','636001','Hi tech mobiles','Saravanan'  UNION ALL
SELECT 'Saravanan','9894321345','Agraharam','636001','Lucky school &Home needs','Saravanan'  UNION ALL
SELECT 'Jothiswaran','8056973617','Agraharam','636001','Jothi Electrical','Saravanan'  UNION ALL
SELECT 'Athanjee','9994849325','Ammapet','636003','Best mobiles','Saravanan'  UNION ALL
SELECT 'Prabu','9789635102','Ayothiapattinam','636103','Sp Internet','Saravanan'  UNION ALL
SELECT 'Saravanan','9976138647','Ayothiapattinam','636103','Sudha Fancy','Saravanan'  UNION ALL
SELECT 'Vanitha','6381306819','Ayothiapattinam','636103','Sri Vinesh Xerox','Saravanan'  UNION ALL
SELECT 'Barath','7010928881','Ayothiapattinam','636103','Thirumugan net center','Saravanan'  UNION ALL
SELECT 'Dhanapal','9952334141','Maniyanur','636010','Lyca mobiles','Saravanan'  UNION ALL
SELECT 'Bhash','7812891913','Maniyanur','636010','Arafa mobile ','Saravanan'  UNION ALL
SELECT 'Kodieeswaran','9094901634','Maniyanur','636010','MSK Mobile shop','Saravanan'  UNION ALL
SELECT 'Prabhu','8838741692','Ammapet','636003','Mr Mobile','Saravanan'  UNION ALL
SELECT 'BarathVishwa','8838704458','Ayothiapattinam','636103','Guna multibrand. Mobile service center ','Saravanan'  UNION ALL
SELECT 'Balaji','9363691442','Shevapet','636002','Uma mobile shop','Saravanan'  UNION ALL
SELECT 'Moorthi','9944116778','Shevapet','636002','Sri Lalitha medical','Saravanan'  UNION ALL
SELECT 'Kisore','9597091479','Trichy main road','636006','Sri Kumaran mobiles','Saravanan'  UNION ALL
SELECT 'ashok','9363195141','pannapatti active','636305','diya movbileas','saravanan'  UNION ALL
SELECT 'murali','9943245311','omalur','636455','andavar xerox','saravanan'  UNION ALL
SELECT 'udhayakumar','8344449344','thirumalagiri','636307','E.sevai mayam','sarananan'  UNION ALL
SELECT 'parthipan','8667675254','vennathur','637505','parthipan mobile','saravanan'  UNION ALL
SELECT 'govarthan','9944741585','vennathur','637505','KSG Group','saravanan'  UNION ALL
SELECT 'jaganthan','8883245372','aththanur','636301','JSG Anbulakshmi mobiles','saravanan'  UNION ALL
SELECT 'Chathirasekaran','9842070548','Gugai','636006',' Sri vinayaga medical','saravanan'  UNION ALL
SELECT 'Saran','9361783806','Manivizhunthan','636121',' Indian mobiles','saravanan'  UNION ALL
SELECT 'Elavaran','8870928348','Manivizhunthan','636121','Om sakthi Mobile ','saravanan' 


UPDATE T SET
	T.customer_name = TRIM(customer_name), T.phone_number = TRIM(phone_number), T.location = TRIM(location), T.pincode = TRIM(pincode), T.shop_type = TRIM(shop_type), T.sale_agent = TRIM(sale_agent)
FROM #t_tmp_b2bcustomer T

--insert new members
INSERT INTO dbo.tblb2bcustomer (customer_name, phone_number, location, pincode, shop_type, sale_agent)
SELECT 
	TMP.customer_name, TMP.phone_number, TMP.location, TMP.pincode, TMP.shop_type, TMP.sale_agent
FROM #t_tmp_b2bcustomer TMP 
	LEFT JOIN dbo.tblb2bcustomer B2B
		ON B2B.phone_number = TMP.phone_number 
WHERE B2B.b2bcustomer_id IS NULL

PRINT CONCAT('NO: OF RECORDS INSERTED - ', @@ROWCOUNT)

--update existing member info if anything missing
UPDATE B2B SET 
	B2B.customer_name = TMP.customer_name
	,B2B.location = TMP.location
	,B2B.pincode = TMP.pincode
	,B2B.shop_type = TMP.shop_type
	,B2B.sale_agent = TMP.sale_agent
	,B2B.updateddatetime = dbo.udf_get_ist_date()
	,B2B.updateddatetimeutc = GETUTCDATE()
	,B2B.comment_Desc = 'Updated from Google Sheet'
FROM dbo.tblb2bcustomer B2B 
	INNER JOIN #t_tmp_b2bcustomer TMP 
		ON TMP.phone_number = B2B.phone_number
WHERE (ISNULL(B2B.customer_name,'') <> ISNULL(TMP.customer_name,'')
OR ISNULL(B2B.phone_number,'') <> ISNULL(TMP.phone_number,'')
OR ISNULL(B2B.location,'') <> ISNULL(TMP.location,'')
OR ISNULL(B2B.pincode,'') <> ISNULL(TMP.pincode,'')
OR ISNULL(B2B.shop_type,'') <> ISNULL(TMP.shop_type,'')
OR ISNULL(B2B.sale_agent,'') <> ISNULL(TMP.sale_agent,''))

PRINT CONCAT('NO: OF RECORDS UPDATE - ', @@ROWCOUNT)

DROP TABLE IF EXISTS #t_tmp_b2bcustomer

SET NOCOUNT OFF

/*
	SELECT * FROM tblb2bcustomer WHERE sale_agent <> 'Exclusion' and customer_name = 'NA' --98 -01/25

	SELECT * FROM tblb2bcustomer WHERE phone_number = '9655401713'
*/

/*
	DECLARE @dt DATE = dbo.udf_get_ist_date()-1
	EXEC dbo.sp_get_daily_report @dt

	EXEC sp_get_daily_b2bcustomers
*/