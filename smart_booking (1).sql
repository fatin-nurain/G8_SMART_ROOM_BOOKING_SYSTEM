-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jun 10, 2026 at 04:29 PM
-- Server version: 8.0.44
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `smart_booking`
--

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` int NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `username`, `password`) VALUES
(1, 'admin', 'admin123'),
(2, 'admin', 'admin123');

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` int NOT NULL,
  `room_id` int NOT NULL,
  `student_id` varchar(50) NOT NULL,
  `booking_date` date NOT NULL,
  `time_slot` varchar(50) NOT NULL,
  `status` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `bookings`
--

INSERT INTO `bookings` (`id`, `room_id`, `student_id`, `booking_date`, `time_slot`, `status`) VALUES
(4, 1, 'Ali', '2026-06-08', '08:00-10:00', 'Done'),
(5, 1, 'Ali', '2026-06-09', '08:00-10:00', 'Done'),
(6, 3, 'Ali', '2026-06-09', '08:00-10:00', 'Done'),
(7, 1, 'Ali', '2026-06-09', '10:00-12:00', 'Done'),
(8, 1, 'Ali', '2026-06-09', '14:00-16:00', 'Done'),
(9, 3, 'Ali', '2026-06-09', '10:00-12:00', 'Done'),
(10, 3, 'Ali', '2026-06-09', '12:00-14:00', 'Done'),
(11, 3, 'Ali', '2026-06-09', '14:00-16:00', 'Done'),
(12, 1, 's75855', '2026-06-10', '08:00-10:00', 'Done'),
(13, 1, 's75855', '2026-06-10', '10:00-12:00', 'Cancelled'),
(14, 3, 'S75855', '2026-06-24', '08:00-10:00', 'Cancelled'),
(15, 4, 's75855', '2026-06-09', '12:00-14:00', 'Done'),
(16, 3, 's75855', '2026-06-30', '08:00-10:00', 'Cancellation Pending'),
(17, 1, 's75855', '2026-07-03', '08:00-10:00', 'Confirmed'),
(18, 5, 'Ali', '2026-07-11', '08:00-10:00', 'Confirmed'),
(19, 3, 's75855', '2026-06-29', '08:00-10:00', 'Confirmed');

-- --------------------------------------------------------

--
-- Table structure for table `rooms`
--

CREATE TABLE `rooms` (
  `id` int NOT NULL,
  `room_name` varchar(100) NOT NULL,
  `capacity` int NOT NULL,
  `availability` varchar(50) NOT NULL,
  `speciality` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `rooms`
--

INSERT INTO `rooms` (`id`, `room_name`, `capacity`, `availability`, `speciality`) VALUES
(1, 'Dewan Perdana', 100, 'Booked', 'Projector, PA System'),
(2, 'Bilik Mesyuarat A', 15, 'Under Maintenance', 'Conference Table'),
(3, 'Dewan Perdana', 100, 'Available', 'Projector, PA System'),
(4, 'Bilik Mesyuarat A', 15, 'Available', 'Conference Table'),
(5, 'Creative Zone', 6, 'Available', 'Bean Bags, Moveable Whiteboard');

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`id`, `name`, `password`) VALUES
(1, 'Ali', '123'),
(2, 'Ahmad', '123'),
(3, 's75855', '2904');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `room_id` (`room_id`);

--
-- Indexes for table `rooms`
--
ALTER TABLE `rooms`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT for table `rooms`
--
ALTER TABLE `rooms`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_ibfk_1` FOREIGN KEY (`room_id`) REFERENCES `rooms` (`id`) ON DELETE CASCADE;

DELIMITER $$
--
-- Events
--
CREATE DEFINER=`root`@`localhost` EVENT `auto_expire_bookings` ON SCHEDULE EVERY 1 MINUTE STARTS '2026-06-09 16:07:23' ON COMPLETION NOT PRESERVE ENABLE DO UPDATE bookings 
  SET status = 'Done' 
  WHERE status = 'Confirmed' 
    AND (
      -- Semak jika tarikh tempahan sudah lepas
      booking_date < CURDATE() 
      OR 
      -- Jika tarikh adalah hari ini, semak jika masa sekarang sudah melepasi waktu tamat slot
      (booking_date = CURDATE() AND STR_TO_DATE(SUBSTRING_INDEX(time_slot, '-', -1), '%H:%i') <= CURTIME())
    )$$

DELIMITER ;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
