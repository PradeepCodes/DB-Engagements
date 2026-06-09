select 
	*--delete 
from tbluseremailnotification where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblusertransaction where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tbluserpayment where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tbluserbank where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblmissingcashback where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblshoppingtriphistory where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblshoppingtrip where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tbluserreferral where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tbluseraddress where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 


select 
	*--delete 
from tblamazontrackingusermapping where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblrechargetransaction where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tbluser_history where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 


select 
	*--delete 
from tbluserfavoritestore where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tbluserloginhistory where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblusernotification where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 


select 
	*--delete 
from tbluserpaymenthistory where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 


select 
	*--delete 
from tbluserpwdreset where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 


select 
	*--delete 
from tbluserreferral where referred_by_user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 

select 
	*--delete 
from tblusersignupconfirm  where user_guid iN (select user_guid from tbluser where phone_number = '9578550056') 



select
	*--delete u
from tbluser u where phone_number = '9578550056'
