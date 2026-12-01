-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2026 at 07:59 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `bus_ticket_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `booking_id` int(11) NOT NULL,
  `ticket_number` varchar(40) NOT NULL,
  `trip_id` int(11) NOT NULL,
  `customer_name` varchar(100) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `seat_count` int(11) NOT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `booking_status` enum('CONFIRMED','CANCELLED') DEFAULT 'CONFIRMED',
  `booked_by` int(11) NOT NULL,
  `booking_time` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bookings`
--

INSERT INTO `bookings` (`booking_id`, `ticket_number`, `trip_id`, `customer_name`, `phone`, `seat_count`, `total_amount`, `booking_status`, `booked_by`, `booking_time`) VALUES
(1, 'TKT-1795975826753', 1, 'Ornob', '01759642704', 1, 700.00, 'CONFIRMED', 2, '2026-11-29 18:10:26'),
(2, 'TKT-1795977285864', 1, 'Luckman', '01759642704', 2, 1400.00, 'CONFIRMED', 2, '2026-11-29 18:34:45'),
(3, 'TKT-1795977910814', 1, 'Ornob', '01759642704', 2, 1400.00, 'CONFIRMED', 2, '2026-11-29 18:45:10'),
(4, 'TKT-1795978133017', 1, 'Ornob', '01759642704', 4, 2800.00, 'CONFIRMED', 2, '2026-11-29 18:48:53'),
(5, 'TKT-1795978181201', 1, 'Ornob', '01759642704', 1, 700.00, 'CONFIRMED', 2, '2026-11-29 18:49:41');

-- --------------------------------------------------------

--
-- Table structure for table `booking_seats`
--

CREATE TABLE `booking_seats` (
  `id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `trip_id` int(11) NOT NULL,
  `seat_number` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `booking_seats`
--

INSERT INTO `booking_seats` (`id`, `booking_id`, `trip_id`, `seat_number`) VALUES
(1, 1, 1, 'A4'),
(2, 2, 1, 'C3'),
(3, 2, 1, 'C4'),
(4, 3, 1, 'A2'),
(5, 3, 1, 'A1'),
(6, 4, 1, 'D2'),
(7, 4, 1, 'D1'),
(8, 4, 1, 'C2'),
(9, 4, 1, 'C1'),
(10, 5, 1, 'F2');

-- --------------------------------------------------------

--
-- Table structure for table `buses`
--

CREATE TABLE `buses` (
  `bus_id` int(11) NOT NULL,
  `bus_name` varchar(100) NOT NULL,
  `bus_number` varchar(30) NOT NULL,
  `bus_type` varchar(50) DEFAULT NULL,
  `seat_capacity` int(11) NOT NULL DEFAULT 45,
  `status` enum('ACTIVE','INACTIVE') DEFAULT 'ACTIVE'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `buses`
--

INSERT INTO `buses` (`bus_id`, `bus_name`, `bus_number`, `bus_type`, `seat_capacity`, `status`) VALUES
(1, 'RS Travels', 'B-042', 'NON-AC', 45, 'ACTIVE'),
(2, 'TT', 'TT-042', 'NON-AC', 45, 'ACTIVE');

-- --------------------------------------------------------

--
-- Table structure for table `bus_seats`
--

CREATE TABLE `bus_seats` (
  `seat_id` int(11) NOT NULL,
  `bus_id` int(11) NOT NULL,
  `seat_number` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bus_seats`
--

INSERT INTO `bus_seats` (`seat_id`, `bus_id`, `seat_number`) VALUES
(1, 1, 'A1'),
(3, 1, 'A2'),
(5, 1, 'A3'),
(7, 1, 'A4'),
(9, 1, 'B1'),
(11, 1, 'B2'),
(13, 1, 'B3'),
(15, 1, 'B4'),
(17, 1, 'C1'),
(19, 1, 'C2'),
(21, 1, 'C3'),
(23, 1, 'C4'),
(25, 1, 'D1'),
(27, 1, 'D2'),
(29, 1, 'D3'),
(31, 1, 'D4'),
(33, 1, 'E1'),
(35, 1, 'E2'),
(37, 1, 'E3'),
(39, 1, 'E4'),
(41, 1, 'F1'),
(43, 1, 'F2'),
(45, 1, 'F3'),
(47, 1, 'F4'),
(49, 1, 'G1'),
(51, 1, 'G2'),
(53, 1, 'G3'),
(55, 1, 'G4'),
(57, 1, 'H1'),
(59, 1, 'H2'),
(61, 1, 'H3'),
(63, 1, 'H4'),
(65, 1, 'I1'),
(67, 1, 'I2'),
(69, 1, 'I3'),
(71, 1, 'I4'),
(73, 1, 'J1'),
(75, 1, 'J2'),
(77, 1, 'J3'),
(79, 1, 'J4'),
(81, 1, 'K1'),
(83, 1, 'K2'),
(85, 1, 'K3'),
(87, 1, 'K4'),
(89, 1, 'K5'),
(2, 2, 'A1'),
(4, 2, 'A2'),
(6, 2, 'A3'),
(8, 2, 'A4'),
(10, 2, 'B1'),
(12, 2, 'B2'),
(14, 2, 'B3'),
(16, 2, 'B4'),
(18, 2, 'C1'),
(20, 2, 'C2'),
(22, 2, 'C3'),
(24, 2, 'C4'),
(26, 2, 'D1'),
(28, 2, 'D2'),
(30, 2, 'D3'),
(32, 2, 'D4'),
(34, 2, 'E1'),
(36, 2, 'E2'),
(38, 2, 'E3'),
(40, 2, 'E4'),
(42, 2, 'F1'),
(44, 2, 'F2'),
(46, 2, 'F3'),
(48, 2, 'F4'),
(50, 2, 'G1'),
(52, 2, 'G2'),
(54, 2, 'G3'),
(56, 2, 'G4'),
(58, 2, 'H1'),
(60, 2, 'H2'),
(62, 2, 'H3'),
(64, 2, 'H4'),
(66, 2, 'I1'),
(68, 2, 'I2'),
(70, 2, 'I3'),
(72, 2, 'I4'),
(74, 2, 'J1'),
(76, 2, 'J2'),
(78, 2, 'J3'),
(80, 2, 'J4'),
(82, 2, 'K1'),
(84, 2, 'K2'),
(86, 2, 'K3'),
(88, 2, 'K4'),
(90, 2, 'K5');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` enum('CASH','CARD','MOBILE_BANKING') DEFAULT 'CASH',
  `payment_status` enum('PAID','REFUNDED','PENDING') DEFAULT 'PAID',
  `payment_time` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`payment_id`, `booking_id`, `amount`, `payment_method`, `payment_status`, `payment_time`) VALUES
(1, 1, 700.00, 'CASH', 'PAID', '2026-11-29 18:10:26'),
(2, 2, 1400.00, 'CASH', 'PAID', '2026-11-29 18:34:45'),
(3, 3, 1400.00, 'CASH', 'PAID', '2026-11-29 18:45:10'),
(4, 4, 2800.00, 'CASH', 'PAID', '2026-11-29 18:48:53'),
(5, 5, 700.00, 'MOBILE_BANKING', 'PAID', '2026-11-29 18:49:41');

-- --------------------------------------------------------

--
-- Table structure for table `routes`
--

CREATE TABLE `routes` (
  `route_id` int(11) NOT NULL,
  `source` varchar(100) NOT NULL,
  `destination` varchar(100) NOT NULL,
  `distance` decimal(10,2) DEFAULT NULL,
  `fare` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `routes`
--

INSERT INTO `routes` (`route_id`, `source`, `destination`, `distance`, `fare`) VALUES
(1, 'Jamalpur', 'Dhaka', 175.00, 500.00),
(2, 'Dhaka', 'Chittagong', 245.00, 700.00);

-- --------------------------------------------------------

--
-- Table structure for table `ticket_cancellations`
--

CREATE TABLE `ticket_cancellations` (
  `cancellation_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `cancelled_by` int(11) NOT NULL,
  `seat_numbers` text DEFAULT NULL,
  `cancellation_reason` varchar(255) DEFAULT NULL,
  `cancelled_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `trips`
--

CREATE TABLE `trips` (
  `trip_id` int(11) NOT NULL,
  `bus_id` int(11) NOT NULL,
  `route_id` int(11) NOT NULL,
  `departure_date` date NOT NULL,
  `departure_time` time NOT NULL,
  `trip_status` enum('SCHEDULED','COMPLETED','CANCELLED') DEFAULT 'SCHEDULED'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `trips`
--

INSERT INTO `trips` (`trip_id`, `bus_id`, `route_id`, `departure_date`, `departure_time`, `trip_status`) VALUES
(1, 1, 2, '2026-12-05', '10:30:00', 'SCHEDULED');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` enum('ADMIN','STAFF') NOT NULL DEFAULT 'STAFF',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_active` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `username`, `password_hash`, `full_name`, `role`, `created_at`, `is_active`) VALUES
(1, 'Ornob', '120000:NI3o8IW8KCcxSTKmZOfv/Q==:6zh/oHPqrKpnIXx3Mx7/IuOxkvHQfDOmBfABbzxebRs=', 'Ornob', 'ADMIN', '2026-11-21 21:23:28', 1),
(2, 'anowar', '120000:7hS4qtLQ4JxChvCx9wXpnQ==:fLuokNiN8Ohz+ptTZSCEAU27uk302z5QIl3DK/ZsTQw=', 'Anowar Hossain', 'STAFF', '2026-11-26 19:44:37', 1);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`booking_id`),
  ADD UNIQUE KEY `ticket_number` (`ticket_number`),
  ADD KEY `trip_id` (`trip_id`),
  ADD KEY `booked_by` (`booked_by`);

--
-- Indexes for table `booking_seats`
--
ALTER TABLE `booking_seats`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_trip_seat` (`trip_id`,`seat_number`),
  ADD KEY `booking_id` (`booking_id`);

--
-- Indexes for table `buses`
--
ALTER TABLE `buses`
  ADD PRIMARY KEY (`bus_id`),
  ADD UNIQUE KEY `bus_number` (`bus_number`);

--
-- Indexes for table `bus_seats`
--
ALTER TABLE `bus_seats`
  ADD PRIMARY KEY (`seat_id`),
  ADD UNIQUE KEY `unique_bus_seat` (`bus_id`,`seat_number`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `booking_id` (`booking_id`);

--
-- Indexes for table `routes`
--
ALTER TABLE `routes`
  ADD PRIMARY KEY (`route_id`),
  ADD UNIQUE KEY `unique_route` (`source`,`destination`);

--
-- Indexes for table `ticket_cancellations`
--
ALTER TABLE `ticket_cancellations`
  ADD PRIMARY KEY (`cancellation_id`),
  ADD KEY `booking_id` (`booking_id`),
  ADD KEY `cancelled_by` (`cancelled_by`);

--
-- Indexes for table `trips`
--
ALTER TABLE `trips`
  ADD PRIMARY KEY (`trip_id`),
  ADD KEY `bus_id` (`bus_id`),
  ADD KEY `route_id` (`route_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `booking_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `booking_seats`
--
ALTER TABLE `booking_seats`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `buses`
--
ALTER TABLE `buses`
  MODIFY `bus_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `bus_seats`
--
ALTER TABLE `bus_seats`
  MODIFY `seat_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=128;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `routes`
--
ALTER TABLE `routes`
  MODIFY `route_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `ticket_cancellations`
--
ALTER TABLE `ticket_cancellations`
  MODIFY `cancellation_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `trips`
--
ALTER TABLE `trips`
  MODIFY `trip_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`),
  ADD CONSTRAINT `bookings_ibfk_2` FOREIGN KEY (`booked_by`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `booking_seats`
--
ALTER TABLE `booking_seats`
  ADD CONSTRAINT `booking_seats_ibfk_1` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`booking_id`),
  ADD CONSTRAINT `booking_seats_ibfk_2` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`trip_id`);

--
-- Constraints for table `bus_seats`
--
ALTER TABLE `bus_seats`
  ADD CONSTRAINT `bus_seats_ibfk_1` FOREIGN KEY (`bus_id`) REFERENCES `buses` (`bus_id`);

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`booking_id`);

--
-- Constraints for table `ticket_cancellations`
--
ALTER TABLE `ticket_cancellations`
  ADD CONSTRAINT `ticket_cancellations_ibfk_1` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`booking_id`),
  ADD CONSTRAINT `ticket_cancellations_ibfk_2` FOREIGN KEY (`cancelled_by`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `trips`
--
ALTER TABLE `trips`
  ADD CONSTRAINT `trips_ibfk_1` FOREIGN KEY (`bus_id`) REFERENCES `buses` (`bus_id`),
  ADD CONSTRAINT `trips_ibfk_2` FOREIGN KEY (`route_id`) REFERENCES `routes` (`route_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
