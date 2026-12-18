/*
--------------------------------------------------------
this script creates a new database after checking if it 
already exists.
then it creates schemas: staging, core
--------------------------------------------------------
*/
use master;
go

--Drop and recreate the 'BikeStore' database
if exists (select 1 from sys.databases where name='BikeStore')
begin
    alter database BikeStore set single_user with rollback immediate;
    drop database BikeStore;
end;
go

create database BikeStore;
go

use BikeStore;
go

create schema staging;
go

create schema core;
go


/*
------------------------------------------------
creating 9 tables for staging schema
------------------------------------------------
*/


create table staging.brands(
brand_id int,
brand_name nvarchar(50)
);


create table staging.categories(
category_id int,
category_name nvarchar(50)
);


create table staging.customers(
customer_id int,
first_name nvarchar(50),
last_name nvarchar(50),
phone nvarchar(50),
email nvarchar(50),
street varchar(50),
city varchar(50),
state varchar(50),
zip_code varchar(50)
);


create table staging.order_items(
order_id int,
item_id int,
product_id int,
quantity int,
list_price decimal(10,2),
discount decimal(10,2)
);


create table staging.orders(
order_id int,
customer_id int,
order_status int,
order_date nvarchar(50),
required_date nvarchar(50),
shipped_date nvarchar(50),
store_id int,
staff_id int
);



create table staging.products(
product_id int,
product_name nvarchar(80),
brand_id int,
category_id int,
model_year int,
list_price decimal(10,2)
);


create table staging.staffs(
staff_id int,
first_name nvarchar(50),
last_name varchar(50),
email varchar(50),
phone varchar(50),
active int,
store_id int,
manager_id nvarchar(10) 
);


create table staging.stocks(
store_id int,
product_id int,
quantity int
);



create table staging.stores(
store_id int,
store_name nvarchar(50),
phone nvarchar(50),
email nvarchar(50),
street nvarchar(50),
city nvarchar(50),
state nvarchar(50),
zip_code nvarchar(50)
);


/*
------------------------------------------------
bulk insert to staging schema tables
------------------------------------------------
*/
truncate table staging.brands;

bulk insert staging.brands
from 'C:\YOUR_FOLDER\brands.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);



truncate table staging.categories;

bulk insert staging.categories
from 'C:\YOUR_FOLDER\categories.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.customers;

bulk insert staging.customers
from 'C:\YOUR_FOLDER\customers.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.order_items;

bulk insert staging.order_items
from 'C:\YOUR_FOLDER\order_items.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.orders;

bulk insert staging.orders
from 'C:\YOUR_FOLDER\orders.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.products;

bulk insert staging.products
from 'C:\YOUR_FOLDER\products.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.staffs;

bulk insert staging.staffs
from 'C:\YOUR_FOLDER\staffs.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.stocks;

bulk insert staging.stocks
from 'C:\YOUR_FOLDER\stocks.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);




truncate table staging.stores;

bulk insert staging.stores
from 'C:\YOUR_FOLDER\stores.csv'
with(
   firstrow=2,
   fieldterminator=',',
   tablock
);



/*
------------------------------------------------
creating 9 tables for core schema
------------------------------------------------
*/



------------------------------------------
create table core.brands(
brand_id int primary key,
brand_name nvarchar(50)
);


create table core.categories(
category_id int primary key,
category_name nvarchar(50)
);


create table core.products(
product_id int primary key,
product_name nvarchar(80),
brand_id int,
category_id int,
model_year int,
list_price decimal(10,2),
constraint FK_products_categories foreign key (category_id)
references core.categories (category_id),
constraint FK_products_brands foreign key (brand_id)
references core.brands (brand_id)
);




---------------------------------------------

create table core.stores(
store_id int primary key,
store_name nvarchar(80),
phone nvarchar(50),
email nvarchar(50),
street nvarchar(50),
city nvarchar(50),
state nvarchar(50),
zip_code nvarchar(50)
);




create table core.stocks(
store_id int,
product_id int,
quantity int,
constraint FK_stocks_products foreign key(product_id)
references core.products(product_id),
constraint FK_stocks_stores foreign key(store_id)
references core.stores(store_id)
);
---------------------------------------------

create table core.staffs(
staff_id int primary key,
first_name nvarchar(50),
last_name varchar(50),
email varchar(50),
phone varchar(50),
active int,
store_id int,
manager_id int,
constraint FK_staffs_stores foreign key (store_id)
references core.stores (store_id),
constraint FK_staffs_manager foreign key (manager_id)
references core.staffs (staff_id)
);



create table core.customers(
customer_id int primary key,
first_name nvarchar(50),
last_name nvarchar(50),
phone nvarchar(50),
email nvarchar(50),
street nvarchar(50),
city nvarchar(50),
state nvarchar(50),
zip_code nvarchar(50)
);


create table core.orders(
order_id int primary key,
customer_id int,
order_status int,
order_date date,
required_date date,
shipped_date date,
store_id int,
staff_id int,
constraint FK_orders_customers foreign key (customer_id)
references core.customers(customer_id),
constraint FK_orders_staffs foreign key (staff_id)
references core.staffs(staff_id),
constraint FK_orders_stores foreign key (store_id)
references core.stores(store_id)
);



create table core.order_items(
order_id int,
item_id int,
product_id int,
quantity int,
list_price decimal(10,2),
discount decimal(10,2),
constraint FK_order_itemsorders foreign key (order_id)
references core.orders(order_id),
constraint FK_order_items_products foreign key (product_id)
references core.products(product_id)
);


/*
------------------------------------------------------------------------
inserting datas to core schema tables
------------------------------------------------------------------------
*/

insert into core.brands (brand_id,brand_name)
select * from staging.brands;



insert into core.categories (category_id,category_name)
select * from staging.categories;



insert into core.products(product_id,product_name,brand_id,category_id,model_year,list_price)
select * from staging.products;



insert into core.stores(store_id,store_name,phone,email,street,city,state,zip_code)
select * from staging.stores;



insert into core.stocks(store_id,product_id,quantity)
select * from staging.stocks;



insert into core.staffs(staff_id,first_name,last_name,email,phone,active,store_id,manager_id)
select 
staff_id,
first_name,
last_name,
email,
phone,
active,
store_id,
TRY_CONVERT(int,NULLIF(manager_id,'NULL'))
from staging.staffs;




insert into core.customers(customer_id,first_name,last_name,phone,email,street,city,state,zip_code)
select * from staging.customers;



insert into core.orders(order_id,customer_id,order_status,order_date,required_date,shipped_date,store_id,staff_id)
select 
order_id,
customer_id,
order_status,
try_convert(date,NULLIF(order_date,'')),
try_convert(date,NULLIF(required_date,'')),
try_convert(date,NULLIF(shipped_date,'')),
store_id,
staff_id
from staging.orders;




insert into core.order_items(order_id,item_id,product_id,quantity,list_price,discount)
select * from staging.order_items;



-------------------------------------------------------------------------------------------

--------------------------------------------------------------------------
--View
--------------------------------------------------------------------------

--1	vw_StoreSalesSummary: Revenue, #Orders, AOV per store
go
create view vw_StoreSalesSummary as
select
cs.store_id,
cs.store_name,
cast(sum(coi.list_price*coi.quantity*(1-coi.discount)) as decimal(18,2)) Revenue,
count(distinct co.order_id) Orders,
cast(sum(coi.list_price*coi.quantity*(1-coi.discount))/(count(distinct co.order_id)) as decimal(18,2)) AOV
from core.stores as cs
join core.orders as co on co.store_id=cs.store_id and co.order_status=4
join core.order_items as coi on coi.order_id=co.order_id
group by cs.store_id,cs.store_name;




--2 vw_TopSellingProducts: Rank products by total sales
go
create view	vw_TopSellingProducts as 
select  
cp.product_id,
cp.product_name,
cast(sum(coi.quantity*coi.list_price* (1 - coi.discount))as decimal(18,2)) TotalSales,
DENSE_RANK()over(order by sum(coi.quantity*coi.list_price* (1 - coi.discount)) desc ) rnByTotSales
from core.products as cp
join core.order_items as coi on coi.product_id=cp.product_id
join core.orders co on coi.order_id=co.order_id and co.order_status=4
group by cp.product_id,cp.product_name;




--3	vw_InventoryStatus: Items running low on stock
go
create view vw_InventoryStatus as 
select
cs.product_id,
cp.product_name,
cs.quantity,
cs.store_id,
case when cs.quantity<10 then 'Low Stock' end as StockStatus
from core.stocks cs
join core.products cp on cp.product_id=cs.product_id
where cs.quantity<10;



--4	vw_StaffPerformance: Orders and revenue handled per staff
go
create view vw_StaffPerformance as
select
cs.staff_id,
cs.first_name,
cs.last_name,
count(distinct co.order_id) Orders,
cast(sum(coi.list_price*coi.quantity*(1-coi.discount)) as decimal(18,2)) Revenue
from core.staffs cs
left join core.orders co on co.staff_id=cs.staff_id and co.order_status=4
left join core.order_items coi on coi.order_id=co.order_id
group by cs.staff_id,cs.first_name,cs.last_name ;



--5	vw_RegionalTrends: Revenue by city or region
go
create view vw_RegionalTrends as
select
cc.state,
cc.city,
cast(sum(coi.list_price*coi.quantity*(1-coi.discount)) as decimal(18,2)) Revenue
from core.customers cc
join core.orders co on co.customer_id=cc.customer_id and co.order_status=4
join core.order_items coi on coi.order_id=co.order_id 
group by cc.state,cc.city;




--6 vw_ProductCosts: costprice 
-- no cost data in source; assumed cost = 70% of list price
go
create view vw_ProductCosts as
select *,
CAST(list_price * 0.70 AS DECIMAL(18,2)) estimated_cost
from core.products;




--7	vw_SalesByCategory: Sales volume and margin by product category
go
create or alter view vw_SalesByCategory as
select
cca.category_id,
cca.category_name,
isnull(sum(coi.quantity), 0) as SalesVolume,
isnull(cast(sum(coi.list_price * coi.quantity * (1 - coi.discount)) as decimal(18,2))
- sum(pc.estimated_cost * coi.quantity), 0) as Margin
from core.categories cca
left join core.products cp on cp.category_id = cca.category_id
left join vw_ProductCosts pc on pc.product_id = cp.product_id
left join (core.order_items coi
join core.orders co
       on co.order_id = coi.order_id and co.order_status = 4)
       on coi.product_id = cp.product_id
group by cca.category_id, cca.category_name;
go





--8 Inventory turnover by store
go
create view vw_InventoryTurnoverByStore as
select
stor.store_id,
stor.store_name,
TotStockQuant,
TotOrders,
cast(TotOrders*1.0/nullif(TotStockQuant,0)as decimal(12,3)) InventoryTurnoverRate
from core.stores as stor
left join (
select
store_id,
sum(quantity) TotStockQuant
from core.stocks
group by store_id) as stock
on stock.store_id=stor.store_id
left join(
select
store_id,
sum(quantity) TotOrders
from core.orders co
join core.order_items coi on coi.order_id=co.order_id
where order_status=4
group by store_id) orders
on orders.store_id=stor.store_id



--------------------------------------------------------------------------
--SP
--------------------------------------------------------------------------



--sp_CalculateStoreKPI: Input store ID, return full KPI breakdown
go
create procedure sp_CalculateStoreKPI @Storeid int
as
begin
select * from vw_StoreSalesSummary
where store_id=@Storeid


select * from vw_InventoryTurnoverByStore
where store_id=@Storeid


select 
cast(sum(case when order_status=3 then 1.0 else 0.0 end)/count(*)*100 as decimal(12,2)) as RejectionRatePercent
from core.orders
where store_id = @Storeid
end

go
exec sp_CalculateStoreKPI 3



--Output low-stock items per store
go
create procedure sp_LowStockItems @Storeid int
as
begin
select * from vw_InventoryStatus
 where store_id=@Storeid
end

go
exec sp_LowStockItems 2




--sp_CompareSalesYearOverYear: Compare sales between two years
go
create procedure sp_CompareSalesYearOverYear  @Storeid int,@Year1 int,@Year2 int
as
begin


;with YearlyRev as (select 
year(order_date) SalesYear,
cast(sum(coi.list_price*coi.quantity*(1-coi.discount)) as decimal(18,2)) Revenue
from core.orders co
join core.order_items coi on coi.order_id=co.order_id
where year(order_date) in (@Year1,@Year2) and order_status=4 and co.store_id=@Storeid
group by year(order_date))

select 
max(case when SalesYear=@Year1 then Revenue end ) RevYear_1,
max(case when SalesYear=@Year2 then Revenue end ) RevYear_2,
max(case when SalesYear=@Year2 then Revenue end )-max(case when SalesYear=@Year1 then Revenue end ) SalesDifference
from YearlyRev

end

go
exec sp_CompareSalesYearOverYear 2,2016,2017 



--sp_GetCustomerProfile: Returns total spend, orders, and most bought items
go
create procedure sp_GetCustomerProfile @Customerid int
as
begin


select 
cco.customer_id,
cco.first_name,
cco.last_name,
cast(sum(coi.list_price*coi.quantity*(1-coi.discount)) as decimal(18,2)) TotSpent,
count(distinct co.order_id) Orders
from core.customers as cco
left join core.orders as co on co.customer_id=cco.customer_id and co.order_status=4
left join core.order_items as coi on coi.order_id=co.order_id
where cco.customer_id= @Customerid
group by cco.customer_id,cco.first_name,cco.last_name

select top 4
cp.product_id,
cp.product_name,
sum(coi.quantity) TotSold
from core.orders as co
join core.order_items as coi  on coi.order_id=co.order_id
join core.products cp on cp.product_id=coi.product_id
where co.customer_id=@Customerid and co.order_status=4
group by cp.product_id, cp.product_name
order by TotSold desc
end

go
exec sp_GetCustomerProfile 3



---------------------------------------------------------------
--KPI
---------------------------------------------------------------

--Total Revenue and Average Order Value (AOV)
select 
sum(Revenue) TotRevenue,
cast(sum(Revenue)*1.0/nullif(sum(Orders),0)as decimal(18,2)) TotAOV
from vw_StoreSalesSummary



--product rejection rate (Product Return Rate)
select 
cast(sum(case when order_status=3 then 1.0 else 0.0 end)/count(*)*100 as decimal(12,2))as RejectionRatePerc
from core.orders;



--Inventory Turnover (no begin and end date)
select 
sum(TotOrders) TotOrders,
sum(TotStockQuant)TotStockQuant,
cast(sum(TotOrders)*1.0/nullif(sum(TotStockQuant),0)as decimal (12,3)) as InventoryTurnover
from vw_InventoryTurnoverByStore


--Revenue by Store (Identifies top/weak branches)
select
store_id,
store_name,
Revenue,
DENSE_RANK()over(order by Revenue desc) Rank
from vw_StoreSalesSummary


--Gross Profit by Category	(High/low margin areas)
select
category_id,
category_name,
Margin,
DENSE_RANK()over(order by Margin desc) Rank
from vw_SalesByCategory


--Sales by Brand (Vendor effectiveness)
select 
cb.brand_id,
cb.brand_name,
sum(vw.TotalSales) TotSales
from core.brands as cb
left join core.products as cp on cb.brand_id=cp.brand_id
left join vw_TopSellingProducts as vw on cp.product_id=vw.product_id
group by cb.brand_id,cb.brand_name 
order by TotSales desc;



--Staff Revenue Contribution (Productivity tracking)
select 
*,
cast(Revenue*100.0/sum(Revenue)over() as decimal(18,2)) RevContribution
from vw_StaffPerformance
order by RevContribution desc;




-----------------------------------------------------------------------------
--Automation

create table core.StoreKPI_log (
lodId int identity (1,1) Primary Key,
store_Id int,
store_name varchar(80),
revenue decimal (18,2),
orders int,
aov decimal(18,2),
run_date datetime default getdate()
)

create table core.RestockList_Log(
logId int identity (1,1) Primary Key,
product_id int,
product_name varchar(80),
quantity int,
store_id int,
stock_status varchar(30),
run_date datetime default getdate()
)




go
create procedure sp_LogStoreKPI @StoreId int
as
begin
insert into core.StoreKPI_log (store_Id ,store_name ,revenue ,orders ,aov )
select *
from vw_StoreSalesSummary
where store_id = @StoreId
end

go
create procedure sp_LogRestockList @StoreId int
as
begin
insert into core.RestockList_Log (product_id ,product_name ,quantity ,store_id ,stock_status)
select product_id, product_name, quantity, store_id, StockStatus
from vw_InventoryStatus
where store_id = @StoreId;
end




































