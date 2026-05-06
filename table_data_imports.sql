-- the following scripts are for importing the dataset into the correct tables
-- store table data
USE store_system;
INSERT INTO store (store_id, store_location, store_manager)
SELECT DISTINCT
	StoreID,
    Location,
    StoreManager
FROM retail_data;

-- cashier table data
INSERT INTO cashier (cashier_id, cashier_name, store_id)
SELECT DISTINCT
	CashierID,
    CashierName,
    StoreID
FROM retail_data;

-- product table data
INSERT INTO product (product_id, product_name, product_price)
SELECT 
    ProductID,
    MAX(Product), -- uses aplhabetical value to differentiate which works since product names are consistent in data
    MAX(UnitPrice) -- picks the highest value for the specific product (works since prices are constant in data)
FROM retail_data
GROUP BY ProductID; -- makes sure there is only one row per product

-- transaction table data
-- though the data has each transaction confined to one row since each transaction has only one product purchased,
-- the script is designed to handle multiple rows being tied to one transaction id
INSERT INTO transactions (transaction_id, transaction_total, payment_type, transaction_date, cashier_id, store_id)
SELECT
    TransactionID,
    0,  -- placeholder value for total since it will be derived
    PaymentType,
    DayOfWeek,
    CashierID,
    StoreID
FROM retail_data;

-- items table data
INSERT INTO items (transaction_id, product_id, item_quantity, item_price)
SELECT
    TransactionID,
    ProductID,
    SUM(Quantity),
    MAX(UnitPrice)
FROM retail_data
GROUP BY TransactionID, ProductID;

-- inventory table data
-- for the sake of the assignment each product was given a flat amount of product in each store's inventory
INSERT INTO inventory (store_id, product_id, product_name, stock_quantity)
SELECT 
	s.store_id, p.product_id, p.product_name, 200 -- for each combination of store_id in store and product_id in product, give each value 200
FROM store AS s
CROSS JOIN product AS p; 
-- CROSS JOIN is what allows for setting the inventory by creating a cartesian product of the store and product tables




    
	






