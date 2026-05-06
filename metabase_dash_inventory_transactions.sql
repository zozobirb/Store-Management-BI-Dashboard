USE store_system;
SELECT product_id
FROM inventory;

SELECT *
FROM items;

SELECT * 
FROM items
WHERE product_id = 1;


SELECT
  store.store_id,
  items.product_id,
  product_name,
  COUNT(items.item_quantity) AS total_items_sold
FROM items
JOIN inventory
  ON items.product_id = inventory.product_id
JOIN store
  ON inventory.store_id = store.store_id
WHERE items.product_id = 1
GROUP BY store.store_id, items.product_id, product_name;


SELECT COUNT(*) FROM items WHERE product_id = 1;


SELECT COUNT(*)
FROM items
JOIN inventory ON items.product_id = inventory.product_id
WHERE items.product_id = 1;


-- Low stock product(table/chart
SELECT
  p.product_name,
  i.store_id,
  i.stock_quantity
FROM inventory i
JOIN product p ON i.product_id = p.product_id
WHERE i.stock_quantity < 200
ORDER BY i.stock_quantity ASC;

-- Inventory by product(bar)
SELECT
  p.product_name,
  SUM(i.stock_quantity) AS total_stock
FROM inventory i
JOIN product p ON i.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_stock DESC;


-- Inventory per store
SELECT
  store_id,
  SUM(stock_quantity) AS total_inventory
FROM inventory
GROUP BY store_id;

-- Inventory per product(bar)
SELECT
  p.product_id,
  p.product_name,
  SUM(i.stock_quantity) AS total_stock
FROM inventory i
JOIN product p ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name;

-- For sales dashboard queries:
-- revenue over time(need to populate transaction totals)(line)
SELECT
  t.transaction_date,
  SUM(tt.transaction_total) AS revenue
FROM transactions t
JOIN transaction_totals tt
  ON t.transaction_id = tt.transaction_id
GROUP BY t.transaction_date
ORDER BY t.transaction_date;

-- Sales per store (bar)
SELECT
  t.store_id,
  SUM(tt.transaction_total) AS revenue_per_store
FROM transactions t
JOIN transaction_totals tt
ON t.transaction_id = tt.transaction_id
GROUP BY t.store_id
ORDER BY revenue_per_store DESC;

-- Top selling product(bar)
SELECT
  p.product_name,
  SUM(items.item_quantity) AS total_sold
FROM transactions s
JOIN items ON s.transaction_id = items.transaction_id
JOIN product p ON items.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC
LIMIT 10;

-- to actually see transaction total:
CREATE VIEW transaction_totals AS
SELECT
  transaction_id,
  SUM(item_price * item_quantity) AS transaction_total
FROM items
GROUP BY transaction_id;


SELECT * FROM transaction_totals;

SELECT *
FROM transactions;
-- problem above

