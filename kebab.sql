-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 06, 2026 at 09:00 AM
-- Server version: 8.0.42-0ubuntu0.20.04.1
-- PHP Version: 8.1.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `kebab`
--

-- --------------------------------------------------------

--
-- Table structure for table `discussions`
--

CREATE TABLE `discussions` (
  `id` int UNSIGNED NOT NULL,
  `author_id` int UNSIGNED NOT NULL,
  `title` varchar(180) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` enum('School life','Society','Technology','Environment','Club news') COLLATE utf8mb4_unicode_ci NOT NULL,
  `pinned` tinyint(1) NOT NULL DEFAULT '0',
  `locked` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `discussions`
--

INSERT INTO `discussions` (`id`, `author_id`, `title`, `body`, `category`, `pinned`, `locked`, `created_at`) VALUES
(1, 1, 'Konkon kunkun kinkin jrjdbd jsjsjsn isisjs jsjsjw', 'Jendidkeidoeownend sjsisjd idiekd isiekd', 'Club news', 0, 0, '2026-11-20 05:00:03'),
(2, 1, 'Dewan ini menyetujui pemindahan badak bercula satu dari taman nasional ujung kulon ke taman nasional alas purwo', 'Jaidjejxjemmfjdmmgfhshshhshdjdjjsjwjjjwjejdndjxjxijxjdj jj  d f r d d esisije f d djeb dbud e  dhheuuuuuehehehdjsjj', 'Environment', 0, 0, '2026-11-20 05:01:44'),
(3, 2, 'Qwqw skskske', 'Ksdkkeekekekekbuvwvhwvhwhowoheohvpuevu0evjpepvejpevsevuev0s0vuoevu0v', 'Environment', 0, 0, '2026-11-20 05:17:32'),
(4, 3, 'sebagai juki, dewan ini akan boker di tengah hutan—tainya akan ditutupi oleh daun pisang', 'salindia informasi : juki adalah seorang petualang yang suka mengembara ke berbagai tempat—gunung, pantai, gurun, dlsb. suatu hari juki pergi ke hutan delayota lalu mendengar larangan bahwa dilarang boker sembarangan karena pantatnya akan digigit harimau. saat tengah-tengah perjalanan, juki kebelet boker karena diare. boker artinya adalah buang air besar.', 'Society', 0, 0, '2026-11-23 11:20:07'),
(5, 8, 'Dewan ini menentang mbg', 'Menguras anggaran negara. Meracuni siswa', 'School life', 0, 0, '2026-12-06 01:51:08');

-- --------------------------------------------------------

--
-- Table structure for table `discussion_tags`
--

CREATE TABLE `discussion_tags` (
  `discussion_id` int UNSIGNED NOT NULL,
  `tag_id` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `discussion_tags`
--

INSERT INTO `discussion_tags` (`discussion_id`, `tag_id`) VALUES
(2, 1),
(3, 1),
(5, 1),
(2, 2),
(3, 2),
(4, 2),
(2, 4),
(3, 4),
(1, 5),
(3, 6),
(1, 7),
(2, 7),
(3, 7),
(4, 7),
(5, 7);

-- --------------------------------------------------------

--
-- Table structure for table `login_attempts`
--

CREATE TABLE `login_attempts` (
  `fingerprint` char(64) NOT NULL,
  `attempts` int NOT NULL DEFAULT '1',
  `window_start` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `login_attempts`
--

INSERT INTO `login_attempts` (`fingerprint`, `attempts`, `window_start`) VALUES
('1c2f1eb55c2ab8e3272a549d861001af3e9d7124dd7e7a55fb1a81f58b9c4aa6', 1, '2026-12-06 01:38:27');

-- --------------------------------------------------------

--
-- Table structure for table `replies`
--

CREATE TABLE `replies` (
  `id` int UNSIGNED NOT NULL,
  `discussion_id` int UNSIGNED NOT NULL,
  `author_id` int UNSIGNED NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `stance` enum('For','Against','Exploring') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Exploring',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `replies`
--

INSERT INTO `replies` (`id`, `discussion_id`, `author_id`, `body`, `stance`, `created_at`) VALUES
(1, 3, 2, 'U sukassnim pro', 'Exploring', '2026-11-20 05:17:43'),
(2, 3, 2, 'I hate you, therefor iw in', 'For', '2026-11-20 05:17:59'),
(3, 4, 3, 'Yang buat bukan aku', 'Exploring', '2026-11-23 11:26:16'),
(4, 5, 8, 'Ada siswa yang tidak mampu membeli makanan', 'Against', '2026-12-06 01:51:41');

-- --------------------------------------------------------

--
-- Table structure for table `reports`
--

CREATE TABLE `reports` (
  `id` int UNSIGNED NOT NULL,
  `reporter_id` int UNSIGNED NOT NULL,
  `discussion_id` int UNSIGNED DEFAULT NULL,
  `reply_id` int UNSIGNED DEFAULT NULL,
  `reason` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `resolved` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `reports`
--

INSERT INTO `reports` (`id`, `reporter_id`, `discussion_id`, `reply_id`, `reason`, `resolved`, `created_at`) VALUES
(1, 8, 3, NULL, 'tidak sesuai untuk kalangan siswa', 1, '2026-12-06 01:52:14');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `token_hash` char(64) NOT NULL,
  `user_id` int UNSIGNED NOT NULL,
  `expires_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`token_hash`, `user_id`, `expires_at`) VALUES
('02c56009c6ab9a93efc6cbf1cecd3e360d33d71ad6991d1fac2bc6ea74b90157', 6, '2026-12-11 14:46:17'),
('4b147b61e5173a4b0e2e06807b22c41c41ee92e235acfa4d06e55295276360c0', 5, '2026-12-11 08:37:22'),
('7be4db8bf9f22fe13eab420aef3d87946c4d63484568c4458a6fbb9fca787bc8', 3, '2026-12-12 06:46:47'),
('abea37e0ab44c829ab9f6b6deeb8b83ed7fd118e9ce0b6b30388e04829507b28', 8, '2026-12-13 01:53:06');

-- --------------------------------------------------------

--
-- Table structure for table `tags`
--

CREATE TABLE `tags` (
  `id` int UNSIGNED NOT NULL,
  `slug` varchar(32) NOT NULL,
  `kind` enum('topic','language') NOT NULL,
  `sort_order` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `tags`
--

INSERT INTO `tags` (`id`, `slug`, `kind`, `sort_order`) VALUES
(1, 'school-life', 'topic', 1),
(2, 'society', 'topic', 2),
(3, 'technology', 'topic', 3),
(4, 'environment', 'topic', 4),
(5, 'club-news', 'topic', 5),
(6, 'english', 'language', 6),
(7, 'b-indo', 'language', 7);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int UNSIGNED NOT NULL,
  `name` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(190) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `bio` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `role` enum('member','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'member',
  `suspended` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `bio`, `role`, `suspended`, `created_at`) VALUES
(1, 'irawan', 'irawan@gmail.com', '$2y$10$5Mfioo4utE18WBsDnRhKhefRuxRgpdw.6LxA4yN7tDqbwZRn7guXW', '', 'admin', 0, '2026-11-20 04:51:29'),
(2, 'qwqwqwqw', 'qwqw@qw.com', '$2y$10$u3CpH3aZzpgKDFl0RO6Ws.MsZ6yHouqPvCkqhpndDLK6vS2QyvZyu', 'sisisi', 'member', 0, '2026-11-20 05:16:35'),
(3, 'Yusuf', 'yusufnarendra36@gmail.com', '$2y$10$d9tDQJtMsOO8o81pO.D/9eptIwZ4LJAXmn5ZUdey7gtjU.claxA6C', 'Bagong', 'member', 0, '2026-11-23 11:16:55'),
(4, 'raijan', 'raihanigb@gmail.com', '$2y$10$NSpnVfd96yGXo.l5GF/0gem45B7r69AJz144NTixqqDR1qfXcsvoK', '', 'member', 0, '2026-11-23 11:26:01'),
(5, 'Youzal', 'delayota35@gmail.com', '$2y$10$pCWSknpLa9XFX8Chu2ujmOBqqPWQk..C9QV.w0xuBZ8Vobg8qBP5q', '', 'member', 0, '2026-11-23 11:26:18'),
(6, 'Rama', 'patriarama07@gmail.com', '$2y$10$MPjtAuRmijSMQgZ0t6yWs.6sKLLIwf8ADmUKRBfrAH2HVj0IUHRXS', '', 'member', 0, '2026-11-23 12:14:19'),
(8, 'Admin', 'admin@gmail.com', '$2y$10$FH048a/JDHXKOALaerEik.hvBerTB7t4qlhY/ctmsCh0BLyU3d3Vi', 'admin kebab', 'admin', 0, '2026-12-06 01:48:55');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `discussions`
--
ALTER TABLE `discussions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `author_id` (`author_id`),
  ADD KEY `created_at` (`created_at`);

--
-- Indexes for table `discussion_tags`
--
ALTER TABLE `discussion_tags`
  ADD PRIMARY KEY (`discussion_id`,`tag_id`),
  ADD KEY `tag_id` (`tag_id`);

--
-- Indexes for table `login_attempts`
--
ALTER TABLE `login_attempts`
  ADD PRIMARY KEY (`fingerprint`);

--
-- Indexes for table `replies`
--
ALTER TABLE `replies`
  ADD PRIMARY KEY (`id`),
  ADD KEY `discussion_id` (`discussion_id`),
  ADD KEY `author_id` (`author_id`);

--
-- Indexes for table `reports`
--
ALTER TABLE `reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `reporter_id` (`reporter_id`),
  ADD KEY `discussion_id` (`discussion_id`),
  ADD KEY `reply_id` (`reply_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`token_hash`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `tags`
--
ALTER TABLE `tags`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `discussions`
--
ALTER TABLE `discussions`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `replies`
--
ALTER TABLE `replies`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `reports`
--
ALTER TABLE `reports`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `tags`
--
ALTER TABLE `tags`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `discussions`
--
ALTER TABLE `discussions`
  ADD CONSTRAINT `discussions_ibfk_1` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `discussion_tags`
--
ALTER TABLE `discussion_tags`
  ADD CONSTRAINT `discussion_tags_ibfk_1` FOREIGN KEY (`discussion_id`) REFERENCES `discussions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `discussion_tags_ibfk_2` FOREIGN KEY (`tag_id`) REFERENCES `tags` (`id`);

--
-- Constraints for table `replies`
--
ALTER TABLE `replies`
  ADD CONSTRAINT `replies_ibfk_1` FOREIGN KEY (`discussion_id`) REFERENCES `discussions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `replies_ibfk_2` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `reports`
--
ALTER TABLE `reports`
  ADD CONSTRAINT `reports_ibfk_1` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `reports_ibfk_2` FOREIGN KEY (`discussion_id`) REFERENCES `discussions` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `reports_ibfk_3` FOREIGN KEY (`reply_id`) REFERENCES `replies` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `sessions`
--
ALTER TABLE `sessions`
  ADD CONSTRAINT `sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
