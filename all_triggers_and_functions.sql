USE store_system;
-- the INSERT trigger will reduce the stock for whatever product is bought when a transaction happens
/*
The trigger will join inventory and transactions since items doesn't contain a store id. The item purchased is then subtracted from the corresponding
stock in the inventory table. The WHERE segment is used to ensure what was bought and what store it was purchased from.
*/
DELIMITER //
CREATE TRIGGER trg_update_inventory
AFTER INSERT ON items
FOR EACH ROW
BEGIN

    UPDATE inventory AS i
    JOIN transactions AS t
		ON i.store_id = t.store_id
    SET i.stock_quantity = i.stock_quantity - NEW.item_quantity
    WHERE 
    i.product_id = NEW.product_id AND t.transaction_id = NEW.transaction_id;
END//
DELIMITER ;

-- the trigger below will calculate the transaction totals for each record
-- inputs are item_quantity and item_price from items as well as transaction_id
-- output is the values for transaction_total in transactions table
DELIMITER //
CREATE TRIGGER trg_calculate_transaction_total
AFTER INSERT ON items
FOR EACH ROW
BEGIN
    UPDATE transactions AS t
    SET t.transaction_total = (
        SELECT SUM(i.item_quantity * i.item_price)
        FROM items AS i
        WHERE i.transaction_id = NEW.transaction_id
    )
    WHERE t.transaction_id = NEW.transaction_id;
END//
DELIMITER ;

-- makes sure function doesn't already exist
DROP FUNCTION IF EXISTS f_get_payment_type_frequency;
/*
Counts how many times the payment type input into the function was used
Input: payment_type_param, a string containing the payment type desired such as 'Cash' or 'Online'
Output: frequency, an integer showing how often the payment type was used
*/
DELIMITER //
CREATE FUNCTION f_get_payment_type_frequency (payment_type_param VARCHAR (20))
RETURNS INT
DETERMINISTIC READS SQL DATA
BEGIN
	DECLARE v_payment_type_freq INT;
    -- uses the total number of rows and distributes them by the different payment types 
    SELECT COUNT(*)
    INTO v_payment_type_freq
    FROM transactions
    WHERE payment_type = payment_type_param;
    
    RETURN v_payment_type_freq;
END //
DELIMITER ;

/*
Determines if a store has met the current revenue goal
Input: current_revenue_goal INT, store INT

Called when the company wants to know the performance of each store at the end of the week, for example.
*/
DROP PROCEDURE IF EXISTS p_show_revenue_goal_progress;
DELIMITER // 
CREATE PROCEDURE p_show_revenue_goal_progress (IN revenue_goal_param INT, IN store_id_param VARCHAR(5))
BEGIN
	DECLARE v_store_revenue DECIMAL(10, 2);
    
    SELECT SUM(transaction_total)
    INTO   v_store_revenue
    FROM   transactions
    WHERE  store_id = store_id_param;
        
    CASE
		WHEN v_store_revenue >= revenue_goal_param THEN 
            SELECT 
				store_id_param AS store_id,
                'Goal Met' AS goal_status,
                v_store_revenue AS current_revenue,
                revenue_goal_param AS goal,
                (v_store_revenue - revenue_goal_param) AS amount_exceeded;
        WHEN v_store_revenue < revenue_goal_param THEN 
            SELECT 
				store_id_param AS store_id,
                'Goal Not Met' AS goal_status,
                v_store_revenue AS current_revenue,
                revenue_goal_param AS goal,
                (revenue_goal_param - v_store_revenue) AS amount_remaining;

	END CASE;
END //
DELIMITER ;

-- DELETE trigger
DELIMITER //
CREATE TRIGGER trg_transaction_item_after_delete
AFTER DELETE ON items
FOR EACH ROW
BEGIN
    -- Purpose: Restores an item that is deleted when transaction removes that item from inventory

    UPDATE inventory -- we''ll update inventory
    SET stock_quantity = stock_quantity + OLD.item_quantity -- restore the previous stock_quantity
    WHERE product_id = OLD.product_id AND
    store_id = (SELECT store_id
				FROM transactions
                WHERE transaction_id = OLD.transaction_id); -- to that particular product_id that was AT THAT STORE tranaction occurred!(need transaction_id)
    -- real life example of a delete, would be mistaken sales made, or incomplete transaction, want to undo the sale/transaction!
END//

DELIMITER ;

-- UPDATE trigger
DROP TRIGGER IF EXISTS trg_transaction_item_after_update;
DELIMITER //
CREATE TRIGGER trg_transaction_item_after_update
AFTER UPDATE ON items
FOR EACH ROW
BEGIN
    -- Purpose: Update stock when adjustments are made to a transaction, not totally undoing the sale/transaction
    -- but updating it, like say, customer gets refunded amount, and returned an item, we need to adjust it!

    UPDATE inventory
    SET stock_quantity = stock_quantity + OLD.item_quantity - NEW.item_quantity -- restore the previous stock_quantity by changing it to a new quantity then by subtracting new quantity
   
 WHERE product_id = OLD.product_id -- to that particular product_id that is adjusted
  AND  store_id = (
        SELECT store_id -- same thing to get the store location through transaction_id
        FROM transactions
        WHERE transaction_id = OLD.transaction_id
    );

END//

DELIMITER ;



