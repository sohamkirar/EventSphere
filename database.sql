-- =============================================================================
-- EventSphere - Online Event Management System
-- Complete Database Schema Definition & Sample Seed Data
-- Target Database: MySQL 8.0+ / MariaDB 10.5+
-- =============================================================================

CREATE DATABASE IF NOT EXISTS `eventsphere_db`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE `eventsphere_db`;

SET FOREIGN_KEY_CHECKS = 0;

-- -----------------------------------------------------------------------------
-- 1. Table: users
-- Core identity and credentials storage. Passwords are encrypted hashes (PBKDF2).
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `email` VARCHAR(150) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `role` ENUM('ADMIN', 'EVENT_ORGANIZER', 'ATTENDEE') NOT NULL,
    `status` ENUM('ACTIVE', 'SUSPENDED', 'PENDING') NOT NULL DEFAULT 'ACTIVE',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `uq_users_email` UNIQUE (`email`),
    INDEX `idx_users_role` (`role`),
    INDEX `idx_users_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 2. Table: events
-- Main event catalog created by Event Organizers and governed by Administrators.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `events`;
CREATE TABLE `events` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(200) NOT NULL,
    `description` TEXT NULL,
    `date` DATE NOT NULL,
    `time` TIME NOT NULL,
    `venue` VARCHAR(255) NOT NULL,
    `organizer_id` BIGINT NOT NULL,
    `status` ENUM('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_events_organizer`
        FOREIGN KEY (`organizer_id`) REFERENCES `users` (`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX `idx_events_status` (`status`),
    INDEX `idx_events_date` (`date`),
    INDEX `idx_events_organizer` (`organizer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 3. Table: tickets
-- Ticket tiers, capacities, and live inventory per event.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `tickets`;
CREATE TABLE `tickets` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `event_id` BIGINT NOT NULL,
    `ticket_type` VARCHAR(80) NOT NULL,
    `price` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `quantity` INT NOT NULL DEFAULT 0,
    `available_quantity` INT NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_tickets_event`
        FOREIGN KEY (`event_id`) REFERENCES `events` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `chk_ticket_available` CHECK (`available_quantity` >= 0 AND `available_quantity` <= `quantity`),
    INDEX `idx_tickets_event` (`event_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 4. Table: registrations
-- Attendee ticket reservations and registration states.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `registrations`;
CREATE TABLE `registrations` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `event_id` BIGINT NOT NULL,
    `attendee_id` BIGINT NOT NULL,
    `ticket_id` BIGINT NOT NULL,
    `registration_date` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status` ENUM('CONFIRMED', 'CANCELLED', 'WAITLISTED') NOT NULL DEFAULT 'CONFIRMED',
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `fk_registrations_event`
        FOREIGN KEY (`event_id`) REFERENCES `events` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_registrations_attendee`
        FOREIGN KEY (`attendee_id`) REFERENCES `users` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_registrations_ticket`
        FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT `uq_registrations_event_attendee`
        UNIQUE (`event_id`, `attendee_id`),
    INDEX `idx_reg_event` (`event_id`),
    INDEX `idx_reg_attendee` (`attendee_id`),
    INDEX `idx_reg_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 5. Table: ticket_purchases
-- Payment audit records and transaction tracking tied to registrations.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `ticket_purchases`;
CREATE TABLE `ticket_purchases` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `registration_id` BIGINT NOT NULL,
    `attendee_id` BIGINT NOT NULL,
    `amount` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    `payment_status` ENUM('COMPLETED', 'PENDING', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'COMPLETED',
    `payment_method` VARCHAR(50) NOT NULL DEFAULT 'CREDIT_CARD',
    `transaction_id` VARCHAR(100) NOT NULL,
    `purchase_date` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `uq_purchases_txn` UNIQUE (`transaction_id`),
    CONSTRAINT `fk_purchases_registration`
        FOREIGN KEY (`registration_id`) REFERENCES `registrations` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_purchases_attendee`
        FOREIGN KEY (`attendee_id`) REFERENCES `users` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX `idx_purchase_status` (`payment_status`),
    INDEX `idx_purchase_date` (`purchase_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 6. Table: notifications
-- In-app alert dispatch history for users.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `notifications`;
CREATE TABLE `notifications` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT NOT NULL,
    `event_id` BIGINT NULL,
    `message` TEXT NOT NULL,
    `is_read` BOOLEAN NOT NULL DEFAULT FALSE,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_notifications_user`
        FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_notifications_event`
        FOREIGN KEY (`event_id`) REFERENCES `events` (`id`)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX `idx_notifications_user_read` (`user_id`, `is_read`),
    INDEX `idx_notifications_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 7. Table: activity_logs
-- Centralized audit trail for security and academic tracking.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `activity_logs`;
CREATE TABLE `activity_logs` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `user_id` BIGINT NULL,
    `action` VARCHAR(100) NOT NULL,
    `description` TEXT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_logs_user`
        FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX `idx_logs_action` (`action`),
    INDEX `idx_logs_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- -----------------------------------------------------------------------------
-- 8. Table: system_settings
-- System-wide key-value configurations managed by Administrators.
-- -----------------------------------------------------------------------------
DROP TABLE IF EXISTS `system_settings`;
CREATE TABLE `system_settings` (
    `id` BIGINT AUTO_INCREMENT PRIMARY KEY,
    `setting_key` VARCHAR(100) NOT NULL,
    `setting_value` TEXT NOT NULL,
    `description` VARCHAR(255) NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `uq_settings_key` UNIQUE (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- Safe Initial Development Seed Data
-- Passwords are cryptographically hashed using PBKDF2 with HMAC-SHA256:
-- Admin:        admin@eventsphere.edu      / Admin@123
-- Organizer:    organizer@eventsphere.edu  / Organizer@123
-- Attendee:     attendee@eventsphere.edu   / Attendee@123
-- =============================================================================

INSERT INTO `users` (`id`, `name`, `email`, `password`, `role`, `status`) VALUES
(1, 'Amit Sharma', 'admin@eventsphere.edu', '65536:TgNYK92VzP7RuN7w0QKJIA==:NLRbNSHoDCbjQFjs4mx2Wp95BBnwF4gfsSYF0Ft/550=', 'ADMIN', 'ACTIVE'),
(2, 'Rahul Mehta', 'organizer@eventsphere.edu', '65536:6Yx7IjNgGGWqpDfepQ5DVg==:KV62jmRsu/o+dmVp99jagveqZgKzxbZ3sSdK8lBzOAM=', 'EVENT_ORGANIZER', 'ACTIVE'),
(3, 'Ananya Patel', 'attendee@eventsphere.edu', '65536:6DY6V/xemi0kcZ3rv/4kfA==:ko2lUg9No+5sL06VJev6LSRhaoiCNLl8nV4meIpojVE=', 'ATTENDEE', 'ACTIVE');

INSERT INTO `events` (`id`, `title`, `description`, `date`, `time`, `venue`, `organizer_id`, `status`) VALUES
(1, 'Annual University Tech Symposium 2026', 'A premier gathering of computer science scholars, AI researchers, and engineering leaders discussing future systems.', '2026-11-15', '09:30:00', 'Grand Auditorium Hall A', 2, 'APPROVED'),
(2, 'Campus Hackathon & AI Sprint', '48-hour student hackathon focusing on autonomous agents, web systems, and cloud architectures.', '2026-11-20', '10:00:00', 'Innovation Lab Complex', 2, 'PENDING');

INSERT INTO `tickets` (`id`, `event_id`, `ticket_type`, `price`, `quantity`, `available_quantity`) VALUES
(1, 1, 'VIP Full-Access Pass', 500.00, 50, 49),
(2, 1, 'Standard Attendee Pass', 15.00, 200, 200),
(3, 2, 'General Participant Pass', 0.00, 100, 100);

INSERT INTO `registrations` (`id`, `event_id`, `attendee_id`, `ticket_id`, `status`) VALUES
(1, 1, 3, 1, 'CONFIRMED');

INSERT INTO `ticket_purchases` (`id`, `registration_id`, `attendee_id`, `amount`, `payment_status`, `payment_method`, `transaction_id`) VALUES
(1, 1, 3, 500.00, 'COMPLETED', 'CREDIT_CARD', 'TXN-2026-0001-A9F2');

INSERT INTO `notifications` (`id`, `user_id`, `event_id`, `message`, `is_read`) VALUES
(1, 3, 1, 'Welcome to EventSphere! Your VIP registration for the Annual University Tech Symposium 2026 is confirmed.', FALSE);

INSERT INTO `activity_logs` (`id`, `user_id`, `action`, `description`) VALUES
(1, 1, 'SYSTEM_INIT', 'Initial database schema and system parameters verified.');

INSERT INTO `system_settings` (`setting_key`, `setting_value`, `description`) VALUES
('system_name', 'EventSphere', 'Official name of the event management application'),
('allow_user_registration', 'true', 'Controls whether public attendee self-registration is enabled'),
('event_auto_approval', 'false', 'Require admin review before publishing submitted events'),
('currency', 'INR', 'Default currency used across ticket sales and checkout'),
('max_tickets_per_user', '5', 'Maximum tickets an attendee can book per event');
