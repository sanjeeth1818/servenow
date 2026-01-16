-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 20, 2025 at 10:05 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `servenow`
--

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(50) DEFAULT 'admin',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `name`, `email`, `password`, `role`, `is_active`, `created_at`, `updated_at`) VALUES
(2, 'Admin2', 'admin@servenow.com', '$2y$10$iNJSo2PEmvov2GtuefmYGOxRzLbSEG3JGIbiwQtCqYYq/JShUdQVy', 'super_admin', 1, '2025-10-11 02:07:20', '2025-10-11 14:57:13');

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `id` int(11) NOT NULL,
  `service_request_id` int(11) NOT NULL,
  `sender_type` enum('user','provider') NOT NULL,
  `sender_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int(11) NOT NULL,
  `user_type` enum('user','provider','admin') NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `type` varchar(50) DEFAULT NULL,
  `reference_id` int(11) DEFAULT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `user_type`, `user_id`, `title`, `message`, `type`, `reference_id`, `is_read`, `created_at`) VALUES
(6, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: test 1', 'new_request', 6, 0, '2025-10-11 14:50:07'),
(7, 'user', 6, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 6, 0, '2025-10-11 14:50:48'),
(8, 'user', 6, 'Service Started', 'Your service is now in progress', 'request_update', 6, 0, '2025-10-11 14:50:52'),
(9, 'user', 6, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 6, 0, '2025-10-11 14:50:55'),
(10, 'provider', 4, 'New Rating', 'You received a new rating', 'rating', 1, 0, '2025-10-11 14:54:18'),
(11, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: test 3', 'new_request', 7, 0, '2025-10-11 14:59:42'),
(12, 'user', 6, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 7, 0, '2025-10-11 15:01:08'),
(13, 'user', 6, 'Service Started', 'Your service is now in progress', 'request_update', 7, 0, '2025-10-11 15:01:30'),
(14, 'user', 6, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 7, 0, '2025-10-11 15:01:34'),
(15, 'provider', 4, 'New Rating', 'You received a new rating', 'rating', 2, 0, '2025-10-11 15:02:12'),
(16, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: sample', 'new_request', 8, 0, '2025-10-12 04:46:58'),
(17, 'user', 6, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 8, 0, '2025-10-12 04:47:36'),
(18, 'user', 6, 'Service Started', 'Your service is now in progress', 'request_update', 8, 0, '2025-10-12 04:48:19'),
(19, 'user', 6, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 8, 0, '2025-10-12 04:48:32'),
(20, 'provider', 4, 'New Rating', 'You received a new rating', 'rating', 3, 0, '2025-10-12 04:49:30'),
(21, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: test5', 'new_request', 9, 0, '2025-10-12 05:00:36'),
(22, 'user', 6, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 9, 0, '2025-10-12 05:02:57'),
(23, 'user', 6, 'Service Started', 'Your service is now in progress', 'request_update', 9, 0, '2025-10-12 05:03:07'),
(24, 'user', 6, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 9, 0, '2025-10-12 05:03:10'),
(25, 'provider', 4, 'New Rating', 'You received a new rating', 'rating', 4, 0, '2025-10-12 05:04:27'),
(26, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: xxxccxc', 'new_request', 10, 0, '2025-10-12 05:21:22'),
(27, 'user', 6, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 10, 0, '2025-10-12 05:21:50'),
(28, 'user', 6, 'Service Started', 'Your service is now in progress', 'request_update', 10, 0, '2025-10-12 05:21:56'),
(29, 'user', 6, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 10, 0, '2025-10-12 05:21:59'),
(30, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: cupboard', 'new_request', 11, 0, '2025-10-12 09:06:30'),
(31, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: aaa', 'new_request', 12, 0, '2025-10-29 13:33:36'),
(32, 'user', 7, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 12, 0, '2025-10-29 13:34:46'),
(33, 'user', 7, 'Service Started', 'Your service is now in progress', 'request_update', 12, 0, '2025-10-29 13:35:24'),
(34, 'user', 7, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 12, 0, '2025-10-29 13:35:27'),
(35, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: asasaasda', 'new_request', 13, 0, '2025-10-29 13:47:33'),
(36, 'user', 8, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 13, 0, '2025-10-29 13:49:38'),
(37, 'user', 8, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 13, 0, '2025-10-29 13:50:40'),
(38, 'provider', 4, 'New Rating', 'You received a new rating', 'rating', 5, 0, '2025-10-29 13:51:25'),
(39, 'provider', 4, 'New Service Request', 'A new Carpenter request is available: pipe broke', 'new_request', 14, 0, '2025-10-31 05:24:33'),
(40, 'user', 6, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 14, 0, '2025-10-31 05:30:27'),
(41, 'user', 6, 'Service Started', 'Your service is now in progress', 'request_update', 14, 0, '2025-10-31 05:31:28'),
(42, 'user', 6, 'Service Completed', 'Your service has been completed. Please rate your experience', 'request_update', 14, 0, '2025-10-31 05:32:04'),
(43, 'provider', 5, 'Account Verified', 'Congratulations! Your service provider account has been verified. You can now login and start receiving service requests.', 'verification_approved', 5, 0, '2025-11-03 02:29:29'),
(44, 'provider', 7, 'Account Verified', 'Congratulations! Your service provider account has been verified. You can now login and start receiving service requests.', 'verification_approved', 7, 0, '2025-11-03 03:12:21'),
(45, 'provider', 6, 'Account Verification Rejected', 'vxcdv', 'verification_rejected', 6, 0, '2025-11-03 03:28:12'),
(46, 'provider', 6, 'Account Verification Rejected', 'Your application did not meet our requirements. Please review your profile and try again.', 'verification_rejected', 6, 0, '2025-11-03 03:28:24'),
(47, 'provider', 8, 'Account Verified', 'Congratulations! Your service provider account has been verified. You can now login and start receiving service requests.', 'verification_approved', 8, 0, '2025-11-03 15:55:49'),
(48, 'provider', 8, 'New Service Request', 'A new Electrician request is available: fix electri', 'new_request', 15, 0, '2025-11-03 16:08:07'),
(49, 'provider', 8, 'New Service Request', 'A new Electrician request is available: electric fix', 'new_request', 16, 0, '2025-11-03 16:09:39'),
(50, 'user', 10, 'Request Accepted', 'Your service request has been accepted by a provider', 'request_update', 16, 0, '2025-11-03 16:11:11'),
(51, 'user', 10, 'Request Rejected', 'Your service request was rejected', 'request_update', 15, 0, '2025-11-03 16:21:04');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` int(11) NOT NULL,
  `service_request_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `provider_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` varchar(50) DEFAULT NULL,
  `transaction_id` varchar(255) DEFAULT NULL,
  `status` enum('pending','completed','failed','refunded') DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `provider_documents`
--

CREATE TABLE `provider_documents` (
  `id` int(11) NOT NULL,
  `provider_id` int(11) NOT NULL,
  `document_type` varchar(50) NOT NULL,
  `document_path` varchar(500) NOT NULL,
  `verification_status` enum('pending','verified','rejected') DEFAULT 'pending',
  `verified_by` int(11) DEFAULT NULL,
  `verified_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `provider_password_temp`
--

CREATE TABLE `provider_password_temp` (
  `provider_id` int(11) NOT NULL,
  `temp_password` varchar(500) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `provider_password_temp`
--

INSERT INTO `provider_password_temp` (`provider_id`, `temp_password`, `created_at`) VALUES
(6, 'dmVsdXBpbGxhaXJhc2FrdW1hckBnbWFpbC5jb20=', '2025-11-03 03:09:45');

-- --------------------------------------------------------

--
-- Table structure for table `ratings`
--

CREATE TABLE `ratings` (
  `id` int(11) NOT NULL,
  `service_request_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `provider_id` int(11) NOT NULL,
  `rating` int(11) NOT NULL CHECK (`rating` >= 1 and `rating` <= 5),
  `review` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `ratings`
--

INSERT INTO `ratings` (`id`, `service_request_id`, `user_id`, `provider_id`, `rating`, `review`, `created_at`) VALUES
(5, 13, 8, 4, 5, 'jjjj', '2025-10-29 13:51:25');

-- --------------------------------------------------------

--
-- Table structure for table `service_categories`
--

CREATE TABLE `service_categories` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `icon` varchar(50) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `service_categories`
--

INSERT INTO `service_categories` (`id`, `name`, `icon`, `description`, `is_active`, `created_at`) VALUES
(1, 'Mechanic', 'car_repair', 'Vehicle repair and maintenance services', 1, '2025-10-11 01:53:23'),
(2, 'Plumber', 'plumbing', 'Plumbing and pipe repair services', 1, '2025-10-11 01:53:23'),
(3, 'Electrician', 'electric_bolt', 'Electrical installation and repair', 1, '2025-10-11 01:53:23'),
(4, 'Cleaner', 'cleaning_services', 'Home and office cleaning services', 1, '2025-10-11 01:53:23'),
(5, 'Carpenter', 'carpenter', 'Carpentry and woodwork ', 1, '2025-10-11 01:53:23'),
(6, 'Pest Control', 'pest_control', 'Pest control and extermination', 1, '2025-10-11 01:53:23'),
(7, 'Gardener', 'grass', 'Gardening and landscaping services', 1, '2025-10-11 01:53:23'),
(8, 'Painter', 'format_paint', 'Painting and decoration services', 1, '2025-10-11 01:53:23');

-- --------------------------------------------------------

--
-- Table structure for table `service_providers`
--

CREATE TABLE `service_providers` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `profile_image` varchar(500) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `service_category` varchar(100) NOT NULL,
  `experience_years` int(11) DEFAULT 0,
  `skills` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `hourly_rate` decimal(10,2) DEFAULT NULL,
  `is_verified` tinyint(1) DEFAULT 0,
  `is_active` tinyint(1) DEFAULT 1,
  `is_available` tinyint(1) DEFAULT 1,
  `rating` decimal(3,2) DEFAULT 0.00,
  `total_jobs` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `service_providers`
--

INSERT INTO `service_providers` (`id`, `name`, `email`, `password`, `phone`, `profile_image`, `address`, `latitude`, `longitude`, `service_category`, `experience_years`, `skills`, `description`, `hourly_rate`, `is_verified`, `is_active`, `is_available`, `rating`, `total_jobs`, `created_at`, `updated_at`) VALUES
(4, 'carpenter2', 'carpenter2@gmail.com', '$2y$10$e8k3dBrrM39t9kRVeuZ14.TPOOpU5873WFy81dzyC19ZMNZ9sPQ8.', '76134057', NULL, '', 6.92707860, 79.86124300, 'Carpenter', 4, 'carpenter', '', 2000.00, 1, 1, 1, 5.00, 3, '2025-10-11 13:35:20', '2025-11-03 02:39:15'),
(5, 'garden1', 'gardener1@gmail.com', '$2y$10$vdPeoj6gYLcxzstjfPxQb.xeiV5hUIy5i7Vj.tBbqOSlxFUK2LFey', '1234567894', NULL, 'sadasdas', NULL, NULL, 'Gardener', 6, 'sample', 'asdadas', 2500.00, 1, 1, 1, 0.00, 0, '2025-11-03 02:29:01', '2025-11-03 02:30:10'),
(6, 'vivekanv93', 'velupillairasakumar@gmail.com', '$2y$10$uVTeze48Pmrqdx8ZeGFHc.QMqk4g2l8LaL1IvcAC03JM4iP1u1oeC', '1234567891', NULL, NULL, NULL, NULL, 'Mechanic', 5, 'sample', NULL, 5000.00, 0, 0, 1, 0.00, 0, '2025-11-03 03:09:45', '2025-11-03 03:28:24'),
(7, 'velupillai', 'veluppillairasakumar@gmail.com', '$2y$10$IuWLaO975U8K5fDqdhOdBeOoRaSgakYlBPj1/YMwuTGNZJ8YAdu0u', '1234567897', NULL, NULL, NULL, NULL, 'Pest Control', 4, 'sadasda', NULL, 4000.00, 1, 1, 1, 0.00, 0, '2025-11-03 03:11:13', '2025-11-03 03:12:16'),
(8, 'devilesixteen', 'devilesixteen@gmail.com', '$2y$10$CtclqkrwJlK0/0AOTkCLs.CEcIuZ0lCGNi.od64DaZDEJoa.mlJDu', '1234567234', NULL, '', 9.82385860, 80.17215830, 'Electrician', 4, 'electrician', '', 4000.00, 1, 1, 1, 0.00, 0, '2025-11-03 15:53:30', '2025-11-03 16:06:19');

-- --------------------------------------------------------

--
-- Table structure for table `service_requests`
--

CREATE TABLE `service_requests` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `provider_id` int(11) DEFAULT NULL,
  `category` varchar(100) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `location_address` text NOT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `status` enum('pending','accepted','in_progress','completed','cancelled','rejected') DEFAULT 'pending',
  `scheduled_date` datetime DEFAULT NULL,
  `estimated_price` decimal(10,2) DEFAULT NULL,
  `final_price` decimal(10,2) DEFAULT NULL,
  `payment_status` enum('pending','paid','refunded') DEFAULT 'pending',
  `payment_method` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `completed_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `service_requests`
--

INSERT INTO `service_requests` (`id`, `user_id`, `provider_id`, `category`, `title`, `description`, `location_address`, `latitude`, `longitude`, `status`, `scheduled_date`, `estimated_price`, `final_price`, `payment_status`, `payment_method`, `created_at`, `updated_at`, `completed_at`) VALUES
(12, 7, 4, 'Carpenter', 'aaa', 'aaaaa', 'Lat: 6.9271, Lng: 79.8612', 6.92707860, 79.86124300, 'completed', NULL, 8500.00, NULL, 'pending', NULL, '2025-10-29 13:33:36', '2025-10-29 13:35:27', '2025-10-29 13:35:27'),
(13, 8, 4, 'Carpenter', 'asasaasda', 'asdasda', 'Lat: 6.9271, Lng: 79.8612', 6.92707860, 79.86124300, 'completed', NULL, 6000.00, NULL, 'pending', NULL, '2025-10-29 13:47:33', '2025-10-29 13:50:40', '2025-10-29 13:50:40'),
(14, 6, 4, 'Carpenter', 'pipe broke', 'want to fix this', 'Lat: 9.6731, Lng: 80.0195', 9.67311360, 80.01945600, 'completed', NULL, 6000.00, NULL, 'pending', NULL, '2025-10-31 05:24:33', '2025-10-31 05:32:04', '2025-10-31 05:32:04'),
(15, 10, NULL, 'Electrician', 'fix electri', 'issue related to electric', 'Lat: 9.8239, Lng: 80.1722', 9.82385860, 80.17215830, 'rejected', NULL, 6000.00, NULL, 'pending', NULL, '2025-11-03 16:08:07', '2025-11-03 16:21:04', NULL),
(16, 10, 8, 'Electrician', 'electric fix', 'electric fix', 'Lat: 9.8239, Lng: 80.1722', 9.82385650, 80.17215440, 'accepted', NULL, 8000.00, NULL, 'pending', NULL, '2025-11-03 16:09:39', '2025-11-03 16:11:11', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `profile_image` varchar(500) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `phone`, `profile_image`, `address`, `latitude`, `longitude`, `is_active`, `created_at`, `updated_at`) VALUES
(6, 'customer2', 'customer2@gmail.com', '$2y$10$v5pFwXaLHkyM58h8iR2h2uIKGHiADZzMDyO2SPmQTwbphs0sW.YhS', '75393032', NULL, 'Lat: 9.6731, Lng: 80.0195', 9.67311360, 80.01945600, 1, '2025-10-11 13:33:18', '2025-10-31 05:17:58'),
(7, 'customer3@gmail.com', 'customer3@gmail.com', '$2y$10$CeYPXD0w4wN.UVF9/nblKOPwO36mzg79uOlR5my4CzVMkjN/sEE6i', '1234567892', NULL, 'Lat: 6.9271, Lng: 79.8612', 6.92707860, 79.86124300, 1, '2025-10-29 12:44:20', '2025-10-29 12:44:51'),
(8, 'customer4@gmail.com', 'customer4@gmail.com', '$2y$10$csVhmJ/IwU0wvTH1/f2kLOPqxD2gBRR7HKkjGdOC9mnTz9v8IWRNG', '1234567899', NULL, 'Lat: 6.9271, Lng: 79.8612', 6.92707860, 79.86124300, 1, '2025-10-29 13:45:36', '2025-10-29 14:21:13'),
(9, 'vivekan', 'vivekanv93@gmail.com', '$2y$10$C686LhCnRnW9ouC6XU0Hruhy8r8H.pmrp5kNNDWbhSJqxxryIFMJS', '1234567892', NULL, 'Lat: 6.9271, Lng: 79.8612', 6.92707860, 79.86124300, 1, '2025-11-03 03:05:51', '2025-11-03 03:07:07'),
(10, 'diviyan04', 'diviyan04@gmail.com', '$2y$10$gQvaZtzq4utEIi4Dzv3pre/nIb6MCy9IAFdi0BgnHwjPWbQQrlxr2', '1234567894', NULL, 'Lat: 9.8239, Lng: 80.1722', 9.82385860, 80.17215830, 1, '2025-11-03 15:45:40', '2025-11-03 16:07:08');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_request` (`service_request_id`),
  ADD KEY `idx_sender` (`sender_type`,`sender_id`),
  ADD KEY `idx_created` (`created_at`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_type`,`user_id`),
  ADD KEY `idx_read` (`is_read`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `provider_id` (`provider_id`),
  ADD KEY `idx_request` (`service_request_id`),
  ADD KEY `idx_status` (`status`);

--
-- Indexes for table `provider_documents`
--
ALTER TABLE `provider_documents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `verified_by` (`verified_by`),
  ADD KEY `idx_provider` (`provider_id`),
  ADD KEY `idx_status` (`verification_status`);

--
-- Indexes for table `provider_password_temp`
--
ALTER TABLE `provider_password_temp`
  ADD PRIMARY KEY (`provider_id`),
  ADD KEY `idx_created` (`created_at`);

--
-- Indexes for table `ratings`
--
ALTER TABLE `ratings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `service_request_id` (`service_request_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `idx_provider` (`provider_id`),
  ADD KEY `idx_rating` (`rating`);

--
-- Indexes for table `service_categories`
--
ALTER TABLE `service_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `service_providers`
--
ALTER TABLE `service_providers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_category` (`service_category`),
  ADD KEY `idx_location` (`latitude`,`longitude`),
  ADD KEY `idx_rating` (`rating`);

--
-- Indexes for table `service_requests`
--
ALTER TABLE `service_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user` (`user_id`),
  ADD KEY `idx_provider` (`provider_id`),
  ADD KEY `idx_status` (`status`),
  ADD KEY `idx_category` (`category`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_location` (`latitude`,`longitude`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `provider_documents`
--
ALTER TABLE `provider_documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ratings`
--
ALTER TABLE `ratings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `service_categories`
--
ALTER TABLE `service_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `service_providers`
--
ALTER TABLE `service_providers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `service_requests`
--
ALTER TABLE `service_requests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`service_request_id`) REFERENCES `service_requests` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`service_request_id`) REFERENCES `service_requests` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `payments_ibfk_3` FOREIGN KEY (`provider_id`) REFERENCES `service_providers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `provider_documents`
--
ALTER TABLE `provider_documents`
  ADD CONSTRAINT `provider_documents_ibfk_1` FOREIGN KEY (`provider_id`) REFERENCES `service_providers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `provider_documents_ibfk_2` FOREIGN KEY (`verified_by`) REFERENCES `admins` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `provider_password_temp`
--
ALTER TABLE `provider_password_temp`
  ADD CONSTRAINT `provider_password_temp_ibfk_1` FOREIGN KEY (`provider_id`) REFERENCES `service_providers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ratings`
--
ALTER TABLE `ratings`
  ADD CONSTRAINT `ratings_ibfk_1` FOREIGN KEY (`service_request_id`) REFERENCES `service_requests` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `ratings_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `ratings_ibfk_3` FOREIGN KEY (`provider_id`) REFERENCES `service_providers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `service_requests`
--
ALTER TABLE `service_requests`
  ADD CONSTRAINT `service_requests_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `service_requests_ibfk_2` FOREIGN KEY (`provider_id`) REFERENCES `service_providers` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
