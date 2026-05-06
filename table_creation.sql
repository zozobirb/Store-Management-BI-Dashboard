-- this code is created by MySQL Workbench when using the built-in GUI to create tables. We went to the table information section
-- in workbench and pasted the DDL as it was given
USE store_system;
-- store table
CREATE TABLE `store` (
  `store_id` varchar(5) NOT NULL,
  `store_location` varchar(45) NOT NULL,
  `store_manager` varchar(45) NOT NULL,
  PRIMARY KEY (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- cashier table
CREATE TABLE `cashier` (
  `cashier_id` varchar(5) NOT NULL,
  `cashier_name` varchar(45) DEFAULT NULL,
  `store_id` varchar(5) DEFAULT NULL,
  PRIMARY KEY (`cashier_id`),
  KEY `store_id_idx` (`store_id`),
  CONSTRAINT `store_id` FOREIGN KEY (`store_id`) REFERENCES `store` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- product table
CREATE TABLE `product` (
  `product_id` int NOT NULL,
  `product_name` varchar(45) NOT NULL,
  `product_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`product_id`),
  CONSTRAINT `product_chk_1` CHECK ((`product_price` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- transactions table
CREATE TABLE `transactions` (
  `transaction_id` varchar(45) NOT NULL,
  `transaction_total` decimal(10,2) NOT NULL,
  `payment_type` varchar(45) NOT NULL,
  `transaction_date` varchar(45) NOT NULL,
  `cashier_id` varchar(5) NOT NULL,
  `store_id` varchar(5) NOT NULL,
  PRIMARY KEY (`transaction_id`),
  KEY `cashier_id_idx` (`cashier_id`),
  KEY `store_id_idx` (`store_id`),
  CONSTRAINT `cashierID` FOREIGN KEY (`cashier_id`) REFERENCES `cashier` (`cashier_id`),
  CONSTRAINT `storeID` FOREIGN KEY (`store_id`) REFERENCES `store` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- items table
CREATE TABLE `items` (
  `transaction_id` varchar(45) NOT NULL,
  `product_id` int NOT NULL,
  `item_quantity` int NOT NULL,
  `item_price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`transaction_id`,`product_id`),
  KEY `product_id_idx` (`product_id`),
  CONSTRAINT `product_id` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`),
  CONSTRAINT `transaction_id` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`transaction_id`),
  CONSTRAINT `items_chk_1` CHECK ((`item_quantity` > 0)),
  CONSTRAINT `items_chk_2` CHECK ((`item_price` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- inventory table
CREATE TABLE `inventory` (
  `store_id` varchar(5) NOT NULL,
  `product_id` int NOT NULL,
  `stock_quantity` int NOT NULL,
  `product_name` varchar(45) NOT NULL,
  PRIMARY KEY (`store_id`,`product_id`),
  KEY `product_ID_idx` (`product_id`),
  CONSTRAINT `product_id_inv` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`),
  CONSTRAINT `store_id_inv` FOREIGN KEY (`store_id`) REFERENCES `store` (`store_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;



