-- phpMyAdmin SQL Dump
-- version 5.1.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jan 13, 2025 at 08:04 AM
-- Server version: 10.4.18-MariaDB
-- PHP Version: 7.4.16

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ecommerce_advanced_queries`
--

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(50) NOT NULL,
  `parent_category_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `category_name`, `parent_category_id`) VALUES
(1, 'Electronics', NULL),
(2, 'Computers', 1),
(3, 'Smartphones', 1),
(4, 'Laptops', 2),
(5, 'Desktops', 2),
(6, 'Android Phones', 3),
(7, 'iOS Phones', 3),
(8, 'Clothing', NULL),
(9, 'Men\'s Clothing', 8),
(10, 'Women\'s Clothing', 8),
(11, 'Sports Wear', 8);

-- --------------------------------------------------------

--
-- Table structure for table `discounts`
--

CREATE TABLE `discounts` (
  `discount_id` int(11) NOT NULL,
  `discount_code` varchar(20) NOT NULL,
  `discount_type` enum('percentage','fixed_amount') DEFAULT NULL,
  `discount_value` decimal(5,2) DEFAULT NULL,
  `start_date` datetime DEFAULT NULL,
  `end_date` datetime DEFAULT NULL,
  `minimum_purchase_amount` decimal(10,2) DEFAULT NULL,
  `max_uses` int(11) DEFAULT NULL,
  `current_uses` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `discounts`
--

INSERT INTO `discounts` (`discount_id`, `discount_code`, `discount_type`, `discount_value`, `start_date`, `end_date`, `minimum_purchase_amount`, `max_uses`, `current_uses`) VALUES
(1, 'NEWYEAR2024', 'percentage', '15.00', '2024-01-01 00:00:00', '2024-01-31 23:59:59', '500.00', 1000, 456),
(2, 'SUMMER10', 'fixed_amount', '10.00', '2024-06-01 00:00:00', '2024-08-31 23:59:59', '200.00', 500, 187),
(3, 'FIRST_ORDER', 'percentage', '20.00', '2024-01-01 00:00:00', '2024-12-31 23:59:59', '100.00', 1, 0),
(4, 'TECH_LOVERS', 'percentage', '10.00', '2024-02-01 00:00:00', '2024-02-29 23:59:59', '1000.00', 250, 84);

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `order_date` datetime DEFAULT current_timestamp(),
  `total_amount` decimal(10,2) NOT NULL,
  `order_status` enum('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending',
  `shipping_method` varchar(50) DEFAULT NULL,
  `payment_method` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `user_id`, `order_date`, `total_amount`, `order_status`, `shipping_method`, `payment_method`) VALUES
(1, 1, '2024-02-15 10:30:00', '1099.98', 'delivered', 'Express Shipping', 'Credit Card'),
(2, 2, '2024-02-16 14:45:00', '259.98', 'shipped', 'Standard Shipping', 'PayPal'),
(3, 3, '2024-02-17 09:20:00', '2529.98', 'processing', 'Express Shipping', 'Bank Transfer'),
(4, 4, '2024-02-18 16:30:00', '129.99', 'pending', 'Standard Shipping', 'Debit Card'),
(5, 5, '2024-02-19 11:55:00', '3199.98', 'delivered', 'Express Shipping', 'Credit Card'),
(6, 1, '2024-02-20 13:10:00', '799.99', 'processing', 'Standard Shipping', 'Apple Pay'),
(7, 2, '2024-02-21 15:40:00', '209.98', 'shipped', 'Express Shipping', 'Google Pay');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `order_item_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `product_id` int(11) DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`order_item_id`, `order_id`, `product_id`, `quantity`, `unit_price`, `subtotal`) VALUES
(1, 1, 1, 1, '999.99', '999.99'),
(2, 1, 5, 1, '129.99', '129.99'),
(3, 2, 6, 2, '79.99', '159.98'),
(4, 2, 4, 1, '1799.99', '1799.99'),
(5, 3, 3, 1, '2399.99', '2399.99'),
(6, 3, 7, 1, '2499.99', '2499.99'),
(7, 4, 5, 1, '129.99', '129.99'),
(8, 5, 2, 1, '799.99', '799.99'),
(9, 5, 3, 1, '2399.99', '2399.99'),
(10, 6, 2, 1, '799.99', '799.99'),
(11, 7, 4, 1, '1799.99', '1799.99'),
(12, 7, 6, 1, '79.99', '79.99');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` int(11) NOT NULL,
  `product_name` varchar(200) NOT NULL,
  `category` varchar(50) DEFAULT NULL,
  `subcategory` varchar(50) DEFAULT NULL,
  `brand` varchar(100) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `stock_quantity` int(11) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `last_updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `avg_rating` decimal(3,2) DEFAULT 0.00,
  `total_reviews` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`product_id`, `product_name`, `category`, `subcategory`, `brand`, `price`, `stock_quantity`, `created_at`, `last_updated`, `avg_rating`, `total_reviews`) VALUES
(1, 'iPhone 13 Pro', 'Electronics', 'iOS Phones', 'Apple', '999.99', 150, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.70', 250),
(2, 'Samsung Galaxy S21', 'Electronics', 'Android Phones', 'Samsung', '799.99', 200, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.50', 180),
(3, 'MacBook Pro 16-inch', 'Electronics', 'Laptops', 'Apple', '2399.99', 75, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.80', 120),
(4, 'Dell XPS 15', 'Electronics', 'Laptops', 'Dell', '1799.99', 100, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.60', 95),
(5, 'Men\'s Running Shoes', 'Clothing', 'Sports Wear', 'Nike', '129.99', 300, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.40', 75),
(6, 'Women\'s Athletic Leggings', 'Clothing', 'Sports Wear', 'Adidas', '79.99', 250, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.60', 110),
(7, 'Gaming Desktop PC', 'Electronics', 'Desktops', 'Alienware', '2499.99', 50, '2024-11-21 15:25:51', '2024-11-21 15:25:51', '4.90', 40);

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `review_id` int(11) NOT NULL,
  `product_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `rating` int(11) DEFAULT NULL CHECK (`rating` between 1 and 5),
  `review_text` text DEFAULT NULL,
  `review_date` datetime DEFAULT current_timestamp(),
  `helpful_votes` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `reviews`
--

INSERT INTO `reviews` (`review_id`, `product_id`, `user_id`, `rating`, `review_text`, `review_date`, `helpful_votes`) VALUES
(1, 1, 1, 5, 'Amazing phone with incredible camera quality!', '2024-02-16 11:20:00', 24),
(2, 2, 3, 4, 'Great Android phone, battery life could be better', '2024-02-17 15:45:00', 16),
(3, 3, 5, 5, 'Best laptop I\'ve ever owned. Performance is top-notch!', '2024-02-18 09:30:00', 37),
(4, 4, 2, 4, 'Solid laptop for work and light gaming', '2024-02-19 14:10:00', 12),
(5, 5, 4, 5, 'Comfortable running shoes, perfect fit', '2024-02-20 10:05:00', 8),
(6, 6, 1, 4, 'Good quality leggings, slightly tight on the waist', '2024-02-21 16:25:00', 6),
(7, 7, 3, 5, 'Incredible gaming PC, handles everything I throw at it!', '2024-02-22 13:40:00', 42);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `registration_date` datetime DEFAULT current_timestamp(),
  `last_login` datetime DEFAULT NULL,
  `account_status` enum('active','suspended','inactive') DEFAULT 'active',
  `total_spent` decimal(10,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `username`, `email`, `full_name`, `registration_date`, `last_login`, `account_status`, `total_spent`) VALUES
(1, 'tech_lover87', 'john.doe@example.com', 'John Doe', '2022-01-15 10:30:00', '2024-02-20 14:45:00', 'active', '1250.75'),
(2, 'fashionista_queen', 'emma.smith@example.com', 'Emma Smith', '2022-03-22 15:45:00', '2024-02-18 09:20:00', 'active', '875.50'),
(3, 'gadget_guru', 'michael.chen@example.com', 'Michael Chen', '2021-11-05 11:20:00', '2024-02-22 16:30:00', 'active', '2500.25'),
(4, 'casual_shopper', 'sarah.johnson@example.com', 'Sarah Johnson', '2023-05-10 08:15:00', '2024-02-19 13:10:00', 'inactive', '350.00'),
(5, 'power_user', 'alex.williams@example.com', 'Alex Williams', '2022-07-30 17:50:00', '2024-02-21 11:55:00', 'active', '1750.60');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `category_name` (`category_name`),
  ADD KEY `parent_category_id` (`parent_category_id`);

--
-- Indexes for table `discounts`
--
ALTER TABLE `discounts`
  ADD PRIMARY KEY (`discount_id`),
  ADD UNIQUE KEY `discount_code` (`discount_code`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `idx_order_status` (`order_status`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `idx_product_category` (`category`,`subcategory`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`review_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `idx_review_product` (`product_id`,`rating`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_user_registration` (`registration_date`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `discounts`
--
ALTER TABLE `discounts`
  MODIFY `discount_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `order_item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `review_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `categories_ibfk_1` FOREIGN KEY (`parent_category_id`) REFERENCES `categories` (`category_id`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`);

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
