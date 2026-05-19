-- Run this migration if you already imported the older 20220529.sql file.
USE ecartdb;

ALTER TABLE `users`
    MODIFY COLUMN `password` varchar(500) NOT NULL;

ALTER TABLE `orders`
    ADD COLUMN `customer_name` varchar(250) NOT NULL DEFAULT 'Customer' AFTER `o_date`,
    ADD COLUMN `phone` varchar(30) NOT NULL DEFAULT '' AFTER `customer_name`,
    ADD COLUMN `email` varchar(250) NOT NULL DEFAULT '' AFTER `phone`,
    ADD COLUMN `address_line1` varchar(500) NOT NULL DEFAULT '' AFTER `email`,
    ADD COLUMN `address_line2` varchar(500) DEFAULT NULL AFTER `address_line1`,
    ADD COLUMN `city` varchar(150) NOT NULL DEFAULT '' AFTER `address_line2`,
    ADD COLUMN `state` varchar(150) NOT NULL DEFAULT '' AFTER `city`,
    ADD COLUMN `postal_code` varchar(30) NOT NULL DEFAULT '' AFTER `state`,
    ADD COLUMN `country` varchar(150) NOT NULL DEFAULT 'India' AFTER `postal_code`,
    ADD COLUMN `payment_method` varchar(100) NOT NULL DEFAULT 'Cash on Delivery' AFTER `country`,
    ADD COLUMN `delivery_option` varchar(100) NOT NULL DEFAULT 'Standard Delivery' AFTER `payment_method`,
    ADD COLUMN `order_notes` varchar(1000) DEFAULT NULL AFTER `delivery_option`,
    ADD COLUMN `order_status` varchar(50) NOT NULL DEFAULT 'Placed' AFTER `order_notes`,
    ADD COLUMN `total_amount` double NOT NULL DEFAULT 0 AFTER `order_status`;

UPDATE `products` SET `name`='Classic Women Sneakers', `category`='Women Shoes', `price`=120.00, `image`='female-shoes.jpg' WHERE `id`=1;
UPDATE `products` SET `name`='Ladies Pure PU Shoulder Bag', `category`='Bags', `price`=69.99, `image`='ladis-bag.jpg' WHERE `id`=2;
UPDATE `products` SET `name`='Stylish Men Office Suit', `category`='Men Clothing', `price`=169.00, `image`='men-suits.jpg' WHERE `id`=3;
UPDATE `products` SET `name`='Premium Men Watch', `category`='Watches', `price`=250.99, `image`='men-watch.jpg' WHERE `id`=4;
UPDATE `products` SET `name`='Slim Fit Denim Jeans', `category`='Denim', `price`=89.50, `image`='jeans.jpg' WHERE `id`=5;
UPDATE `products` SET `name`='Elegant Women Watch', `category`='Watches', `price`=145.75, `image`='femalewatch.jpg' WHERE `id`=6;
