-- StyleMart / eShop database seed
-- Compatible with the existing JSP + Servlet + JDBC Maven WAR project.

CREATE DATABASE IF NOT EXISTS ecartdb;
USE ecartdb;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `users`;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(250) NOT NULL,
  `email` varchar(250) NOT NULL,
  `password` varchar(500) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email_UNIQUE` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(450) NOT NULL,
  `category` varchar(450) NOT NULL,
  `price` double NOT NULL,
  `image` varchar(450) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `orders` (
  `o_id` int NOT NULL AUTO_INCREMENT,
  `p_id` int NOT NULL,
  `u_id` int NOT NULL,
  `o_quantity` int NOT NULL,
  `o_date` varchar(450) NOT NULL,
  `customer_name` varchar(250) NOT NULL,
  `phone` varchar(30) NOT NULL,
  `email` varchar(250) NOT NULL,
  `address_line1` varchar(500) NOT NULL,
  `address_line2` varchar(500) DEFAULT NULL,
  `city` varchar(150) NOT NULL,
  `state` varchar(150) NOT NULL,
  `postal_code` varchar(30) NOT NULL,
  `country` varchar(150) NOT NULL,
  `payment_method` varchar(100) NOT NULL,
  `delivery_option` varchar(100) NOT NULL,
  `order_notes` varchar(1000) DEFAULT NULL,
  `order_status` varchar(50) NOT NULL DEFAULT 'Placed',
  `total_amount` double NOT NULL DEFAULT 0,
  PRIMARY KEY (`o_id`),
  KEY `idx_orders_user` (`u_id`),
  KEY `idx_orders_product` (`p_id`),
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`u_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_orders_product` FOREIGN KEY (`p_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `users` (`id`, `name`, `email`, `password`) VALUES
(1, 'Demo User', 'demo@stylemart.com', '123456');

INSERT INTO `products` (`id`, `name`, `category`, `price`, `image`) VALUES
(1, 'Classic Women Sneakers', 'Women Shoes', 120.00, 'female-shoes.jpg'),
(2, 'Ladies Pure PU Shoulder Bag', 'Bags', 69.99, 'ladis-bag.jpg'),
(3, 'Stylish Men Office Suit', 'Men Clothing', 169.00, 'men-suits.jpg'),
(4, 'Premium Men Watch', 'Watches', 250.99, 'men-watch.jpg'),
(5, 'Slim Fit Denim Jeans', 'Denim', 89.50, 'jeans.jpg'),
(6, 'Elegant Women Watch', 'Watches', 145.75, 'femalewatch.jpg');

INSERT INTO `orders` (`p_id`, `u_id`, `o_quantity`, `o_date`, `customer_name`, `phone`, `email`, `address_line1`, `address_line2`, `city`, `state`, `postal_code`, `country`, `payment_method`, `delivery_option`, `order_notes`, `order_status`, `total_amount`) VALUES
(3, 1, 1, '2026-05-19', 'Demo User', '9876543210', 'demo@stylemart.com', '123 Demo Street', 'Near City Center', 'Bengaluru', 'Karnataka', '560001', 'India', 'Cash on Delivery', 'Standard Delivery', 'Demo order', 'Placed', 169.00);
