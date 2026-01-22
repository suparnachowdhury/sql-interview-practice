/*****************

Write a query to find the Market Share at the Product Brand level for each Territory, 
for Time Period Q4-2021. 
Market Share is the number of Products of a certain Product Brand brand sold in a territory,
divided by the total number of Products sold in this Territory.

Output the ID of the Territory, name of the Product Brand and the corresponding Market Share 
in percentages. Only include these Product Brands that had at least one sale in a given territory.

***********************/
-- drop table map_customer_territory, fct_customer_sales, dim_product;
CREATE TABLE fct_customer_sales (
    cust_id     VARCHAR(50),
    prod_sku_id VARCHAR(50),
    order_date  DATETIME,
    order_value BIGINT,
    order_id    VARCHAR(50)
);

CREATE TABLE map_customer_territory (
    cust_id     VARCHAR(50),
    territory_id VARCHAR(50)
);

CREATE TABLE dim_product (
    prod_sku_id   VARCHAR(50),
    prod_sku_name VARCHAR(255),
    prod_brand    VARCHAR(100),
    market_name   VARCHAR(100)
);

INSERT INTO fct_customer_sales (
    cust_id,
    prod_sku_id,
    order_date,
    order_value,
    order_id
) VALUES
    ('C001', 'P001', '2021-10-15', 100, 'O1001'),
    ('C002', 'P002', '2021-11-20', 200, 'O1002'),
    ('C003', 'P003', '2021-12-05', 150, 'O1003'),
    ('C001', 'P002', '2021-12-10', 300, 'O1004'),
    ('C002', 'P001', '2021-11-18', 250, 'O1005');

INSERT INTO map_customer_territory (
    cust_id,
    territory_id
) VALUES
    ('C001', 'T001'),
    ('C002', 'T002'),
    ('C003', 'T001');

INSERT INTO dim_product (
    prod_sku_id,
    prod_sku_name,
    prod_brand,
    market_name
) VALUES
    ('P001', 'Product A', 'Brand X', 'Market 1'),
    ('P002', 'Product B', 'Brand Y', 'Market 2'),
    ('P003', 'Product C', 'Brand X', 'Market 1');
    
WITH cte AS (
SELECT t.territory_id
       , p.prod_brand
	   , COUNT(s.prod_sku_id) AS unit_solds
FROM fct_customer_sales s 
JOIN map_customer_territory t 
ON s.cust_id = t.cust_id
JOIN dim_product p 
ON p.prod_sku_id = s.prod_sku_id 
WHERE s.order_date >= '2021-10-01'
      AND s.order_date <  '2022-01-01'
GROUP BY territory_id, prod_brand)
SELECT territory_id
	   , prod_brand
       , unit_solds/ sum(unit_solds) over(partition by territory_id) * 100.0 as market_percentage 
from cte;
