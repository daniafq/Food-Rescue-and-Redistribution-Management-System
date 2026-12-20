-- =====================================================================
-- Food Rescue and Redistribution Management System (Group 11)
-- Phase 6: Physical Database (DDL), MySQL
-- Contains table definitions and integrity constraints only.
-- No views, triggers, procedures, analytical queries, or explicit indexes.
-- =====================================================================

DROP DATABASE IF EXISTS food_rescue;
CREATE DATABASE food_rescue;
USE food_rescue;

CREATE TABLE `System_User` (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(10) NOT NULL CHECK (role IN ('Admin', 'Inspector')),
    is_active BOOLEAN NOT NULL DEFAULT 1
);

CREATE TABLE Organization (
    org_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    org_type VARCHAR(10) NOT NULL CHECK (org_type IN ('Donor', 'NGO', 'Shelter')),
    donor_kind VARCHAR(15) NULL CHECK (donor_kind IN ('Restaurant', 'Bakery', 'Grocery')),
    street VARCHAR(150) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    approval_status VARCHAR(10) NOT NULL DEFAULT 'Pending' CHECK (approval_status IN ('Pending', 'Approved', 'Rejected')),
    approved_by INT NULL,
    registered_on DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (approved_by) REFERENCES `System_User`(user_id) ON DELETE SET NULL,
    CONSTRAINT chk_donor_kind CHECK ((org_type = 'Donor' AND donor_kind IS NOT NULL) OR (org_type <> 'Donor' AND donor_kind IS NULL))
);

CREATE TABLE Food_Category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    parent_category_id INT NULL,
    FOREIGN KEY (parent_category_id) REFERENCES Food_Category(category_id) ON DELETE RESTRICT
);

CREATE TABLE Donation (
    donation_id INT AUTO_INCREMENT PRIMARY KEY,
    donor_org_id INT NOT NULL,
    posted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (donor_org_id) REFERENCES Organization(org_id) ON DELETE RESTRICT
);

CREATE TABLE Donation_Item (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    donation_id INT NOT NULL,
    line_no TINYINT NOT NULL,
    category_id INT NOT NULL,
    item_name VARCHAR(100) NOT NULL,
    quantity DECIMAL(8,2) NOT NULL CHECK (quantity > 0),
    unit VARCHAR(10) NOT NULL CHECK (unit IN ('kg', 'litre', 'pack', 'piece')),
    expiry_datetime DATETIME NOT NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'Available' CHECK (status IN ('Available', 'Inspected', 'Claimed', 'Expired', 'Rejected', 'Cancelled')),
    UNIQUE (donation_id, line_no),
    FOREIGN KEY (donation_id) REFERENCES Donation(donation_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES Food_Category(category_id) ON DELETE RESTRICT
);

CREATE TABLE Inspection (
    inspection_id INT AUTO_INCREMENT PRIMARY KEY,
    item_id INT NOT NULL UNIQUE,
    inspector_id INT NOT NULL,
    inspected_at DATETIME NOT NULL,
    approved_qty DECIMAL(8,2) NOT NULL CHECK (approved_qty >= 0),
    rejected_qty DECIMAL(8,2) NOT NULL CHECK (rejected_qty >= 0),
    reject_reason VARCHAR(200) NULL,
    FOREIGN KEY (item_id) REFERENCES Donation_Item(item_id) ON DELETE CASCADE,
    FOREIGN KEY (inspector_id) REFERENCES `System_User`(user_id) ON DELETE RESTRICT,
    CONSTRAINT chk_reject_reason CHECK (rejected_qty = 0 OR reject_reason IS NOT NULL)
);

CREATE TABLE Claim (
    claim_id INT AUTO_INCREMENT PRIMARY KEY,
    recipient_org_id INT NOT NULL,
    claimed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(15) NOT NULL CHECK (status IN ('Accepted', 'Declined', 'Cancelled', 'Completed')),
    FOREIGN KEY (recipient_org_id) REFERENCES Organization(org_id) ON DELETE RESTRICT
);

CREATE TABLE Claim_Item (
    claim_id INT NOT NULL,
    item_id INT NOT NULL,
    claimed_qty DECIMAL(8,2) NOT NULL CHECK (claimed_qty > 0),
    collected_qty DECIMAL(8,2) NULL,
    received_qty DECIMAL(8,2) NULL,
    status VARCHAR(15) NOT NULL DEFAULT 'Claimed' CHECK (status IN ('Claimed', 'Picked Up', 'Delivered', 'Distributed', 'Failed')),
    PRIMARY KEY (claim_id, item_id),
    FOREIGN KEY (claim_id) REFERENCES Claim(claim_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES Donation_Item(item_id) ON DELETE RESTRICT,
    CONSTRAINT chk_collected CHECK (collected_qty IS NULL OR collected_qty <= claimed_qty),
    CONSTRAINT chk_received CHECK (received_qty IS NULL OR (collected_qty IS NOT NULL AND received_qty <= collected_qty))
);

CREATE TABLE Volunteer (
    volunteer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    availability_status VARCHAR(15) NOT NULL DEFAULT 'Available' CHECK (availability_status IN ('Available', 'Busy', 'Unavailable'))
);

CREATE TABLE Vehicle (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    plate_no VARCHAR(15) NOT NULL UNIQUE,
    vehicle_type VARCHAR(30) NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT 1
);

CREATE TABLE Pickup (
    pickup_id INT AUTO_INCREMENT PRIMARY KEY,
    claim_id INT NOT NULL,
    volunteer_id INT NULL,
    vehicle_id INT NULL,
    assigned_at DATETIME NULL,
    picked_at DATETIME NULL,
    status VARCHAR(10) NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'Completed', 'Failed')),
    fail_reason VARCHAR(200) NULL,
    FOREIGN KEY (claim_id) REFERENCES Claim(claim_id) ON DELETE RESTRICT,
    FOREIGN KEY (volunteer_id) REFERENCES Volunteer(volunteer_id) ON DELETE SET NULL,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id) ON DELETE SET NULL,
    CONSTRAINT chk_pickup_fail CHECK (status <> 'Failed' OR fail_reason IS NOT NULL)
);

CREATE TABLE Delivery (
    delivery_id INT AUTO_INCREMENT PRIMARY KEY,
    pickup_id INT NOT NULL UNIQUE,
    volunteer_id INT NOT NULL,
    vehicle_id INT NULL,
    delivered_at DATETIME NULL,
    status VARCHAR(10) NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'Delivered', 'Failed')),
    fail_reason VARCHAR(200) NULL,
    retry_count INT NOT NULL DEFAULT 0 CHECK (retry_count >= 0),
    FOREIGN KEY (pickup_id) REFERENCES Pickup(pickup_id) ON DELETE RESTRICT,
    FOREIGN KEY (volunteer_id) REFERENCES Volunteer(volunteer_id) ON DELETE RESTRICT,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id) ON DELETE SET NULL,
    CONSTRAINT chk_delivery_fail CHECK (status <> 'Failed' OR fail_reason IS NOT NULL)
);

CREATE TABLE Distribution (
    distribution_id INT AUTO_INCREMENT PRIMARY KEY,
    delivery_id INT NOT NULL UNIQUE,
    received_at DATETIME NOT NULL,
    received_by VARCHAR(100) NOT NULL,
    remarks VARCHAR(200) NULL,
    FOREIGN KEY (delivery_id) REFERENCES Delivery(delivery_id) ON DELETE RESTRICT
);

-- No foreign keys on purpose, so audit history can remain independent.
CREATE TABLE Audit_Log (
    log_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(30) NOT NULL,
    record_id INT NOT NULL,
    action VARCHAR(10) NOT NULL CHECK (action IN ('INSERT', 'UPDATE', 'DELETE')),
    old_value TEXT NULL,
    new_value TEXT NULL,
    changed_by VARCHAR(100) NULL,
    changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
