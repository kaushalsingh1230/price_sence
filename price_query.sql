create database price_sense;
use price_sense;

-- checking NULL values
select *from transactions 
where isnull(price) or 
isnull(user_id) or
quantity is null or
product_id is null ;

-- checking duplicate
select order_id ,count(*)  from transactions
group by order_id
having count(*)>1;

-- creating table or removing duplicates
create table transaction_clean as
select distinct * 
from transactions;

-- confirming that there is no duplicate remains
select count(*) as cnt,order_id from transaction_clean
group by order_id
having count(*)>1
order by cnt desc;

-- checking negative values
select * from transactions
where price<=0;
select * from transactions
where quantity<=0;
select * from transactions
where timestamp>now();

-- cleaning
delete from transaction_clean
where price is null;
/*
update transaction_clean 
set price= 
        (select avg(price) from transaction_clean 
        )
        where price is null;
*/

-- //consumer insights
-- checking null values
select * from consumer_insights
where age_group is null ;

-- checking duplicates 
select count(*),user_id from consumer_insights
group by user_id
having count(*)>1; 

-- removing duplicates
create table consumer as
select distinct * 
from consumer_insights;
drop table consumer_insights;
rename table consumer to consumer_insights;

-- checking values
select * from consumer_insights
where age_group<=0;
select max(age_group)
from consumer_insights
where age_group<=0;

describe consumer_insights;

-- cleaning
delete from consumer_insights
where age_group  not in ("55+","18-24","35-44","25-34","45-54");

set sql_safe_updates=0;
select @@sql_safe_updates;
delete from consumer_insights
where age_group  not in ("55+","18-24","35-44","25-34","45-54");

select * from consumer_insights;

-- //competitor_pricing;
-- null
select * from competitor_pricing
where price is null;
delete from competitor_pricing
where price is null;

describe competitor_pricing ;

delete from competitor_pricing
where price = "";

select * from competitor_pricing
where price is null or price ='';

-- duplicates
select competitor_product_id,count(*) 
from competitor_pricing 
group by competitor_product_id
having count(*)>1;

-- removing duplicates
create table product as
select distinct * from competitor_pricing;
drop table competitor_pricing;
rename table product to competitor_pricing;

-- cheking valid values
select * from competitor_pricing
where timestamp >now();

select * from competitor_pricing
where timestamp is null;

-- // product_metadata
select * from product_metadata;

-- duplicates
create table metadata as
select distinct * from product_metadata ;
drop table product_metadata;
rename table metadata to product_metadata;

-- null
select *from product_metadata
where ingredient_tags is null or ingredient_tags='';

delete from product_metadata
where category is null or
ingredient_tags is null or 
ingredient_tags='' or category ='';
select * from product_metadata;

-- //geography_occasion
select * from geography_occasion
where state ='' or
city_tier ="" or
state is null or
city_tier is null;

-- duplicates
select order_id ,count(*) 
from geography_occasion
group by order_id
having count(*)>1;

-- merging
create table final_dataset as
select
tc.*,
go.state,
go.city_tier,
go.occasion,
ci.persona , 
ci.trend_affinity ,
ci.age_group ,
ci.gender_identity ,
ci.income_bracket ,
ci.dietary_restriction ,
pm.category , 
pm.claims ,
pm.ingredient_tags , 
pm.pack_size,
cp.price as competitor_pricing ,
cp.timestamp as competitor_timestamp
from transaction_clean as tc
inner join geography_occasion as go
on tc.order_id=go.order_id 
inner join consumer_insights as ci
on tc.user_id=ci.user_id 
inner join product_metadata as pm
on tc.product_id=pm.product_id
left join competitor_pricing as cp
on tc.product_id=cp.competitor_product_id;

select * from  final_dataset
-- drop  table final_dataset


