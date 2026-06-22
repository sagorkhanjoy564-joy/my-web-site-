-- =====================================
-- S.M Smart Technology 2.01
-- Complete Database — With Approval System
-- =====================================

CREATE DATABASE IF NOT EXISTS smsmarttech CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE smsmarttech;

-- ইউজার টেবিল
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    whatsapp VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    referral_code VARCHAR(20) UNIQUE,
    referred_by VARCHAR(20) DEFAULT NULL,
    register_ip VARCHAR(50) DEFAULT NULL,           -- ডিভাইস চেকের জন্য
    approval_status ENUM('pending','approved','rejected') DEFAULT 'pending',  -- Admin অনুমোদন
    approved_by INT DEFAULT NULL,                   -- কোন Admin অনুমোদন দিয়েছে
    approved_at TIMESTAMP NULL,
    rejection_reason TEXT DEFAULT NULL,             -- প্রত্যাখ্যানের কারণ
    main_balance DECIMAL(10,2) DEFAULT 0.00,
    offer_balance DECIMAL(10,2) DEFAULT 0.00,
    total_recharge DECIMAL(10,2) DEFAULT 0.00,
    total_spend DECIMAL(10,2) DEFAULT 0.00,
    total_profit_given DECIMAL(10,2) DEFAULT 0.00,
    status ENUM('active','suspended','deleted') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL
);

-- Admin টেবিল
CREATE TABLE IF NOT EXISTS admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- প্রোডাক্ট টেবিল
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    buy_price DECIMAL(10,2) NOT NULL,
    sell_price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT -1,
    category VARCHAR(100),
    api_enabled TINYINT(1) DEFAULT 0,
    api_url VARCHAR(255),
    api_key VARCHAR(255),
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- অর্ডার টেবিল
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT DEFAULT 1,
    buy_price DECIMAL(10,2) NOT NULL,
    sell_price DECIMAL(10,2) NOT NULL,
    total_cost DECIMAL(10,2) NOT NULL,
    profit DECIMAL(10,2) NOT NULL,
    balance_type ENUM('main','offer') DEFAULT 'main',
    status ENUM('pending','completed','delivered','cancelled') DEFAULT 'pending',
    delivery_type ENUM('text','pdf') DEFAULT NULL,
    delivery_text TEXT DEFAULT NULL,
    delivery_sent_at TIMESTAMP NULL,
    receipt_confirmed TINYINT(1) DEFAULT 0,
    receipt_confirmed_at TIMESTAMP NULL,
    cancel_reason TEXT DEFAULT NULL,
    refunded TINYINT(1) DEFAULT 0,
    refunded_amount DECIMAL(10,2) DEFAULT 0.00,
    note TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ট্রানজেকশন টেবিল
CREATE TABLE IF NOT EXISTS transactions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type ENUM('recharge','deduct','refund','bonus') NOT NULL,
    balance_type ENUM('main','offer') DEFAULT 'main',
    amount DECIMAL(10,2) NOT NULL,
    before_balance DECIMAL(10,2) NOT NULL,
    after_balance DECIMAL(10,2) NOT NULL,
    note TEXT,
    admin_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- অফার টেবিল
CREATE TABLE IF NOT EXISTS offers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    min_recharge DECIMAL(10,2) NOT NULL,
    bonus_percent DECIMAL(5,2) NOT NULL,
    bonus_type ENUM('offer_balance','main_balance') DEFAULT 'offer_balance',
    start_date DATE,
    end_date DATE,
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ডিসকাউন্ট হিস্টোরি
CREATE TABLE IF NOT EXISTS discount_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    offer_id INT NOT NULL,
    recharge_amount DECIMAL(10,2) NOT NULL,
    bonus_amount DECIMAL(10,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (offer_id) REFERENCES offers(id)
);

-- লগইন লগ
CREATE TABLE IF NOT EXISTS login_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    username_attempt VARCHAR(50),
    ip_address VARCHAR(50),
    status ENUM('success','failed') DEFAULT 'failed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Default Admin (password: admin123 — পরে বদলান!)
INSERT INTO admins (username, password, full_name) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Super Admin');

-- Demo Products
INSERT INTO products (name, description, buy_price, sell_price, category) VALUES
('1GB ডেটা প্যাক', '১ জিবি ইন্টারনেট প্যাকেজ', 20.00, 30.00, 'ডেটা'),
('5GB ডেটা প্যাক', '৫ জিবি ইন্টারনেট প্যাকেজ', 80.00, 120.00, 'ডেটা'),
('10GB ডেটা প্যাক', '১০ জিবি ইন্টারনেট প্যাকেজ', 150.00, 220.00, 'ডেটা');

-- Demo Offers
INSERT INTO offers (title, min_recharge, bonus_percent, bonus_type, status) VALUES
('১০০০ টাকায় ১০% বোনাস', 1000.00, 10.00, 'offer_balance', 'active'),
('৫০০ টাকায় ৫% বোনাস', 500.00, 5.00, 'offer_balance', 'active');

-- Admin Login Log টেবিল
CREATE TABLE IF NOT EXISTS admin_login_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT,
    username_attempt VARCHAR(50),
    ip_address VARCHAR(50),
    status ENUM('success','failed') DEFAULT 'failed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- সার্ভিস অর্ডার টেবিল
CREATE TABLE IF NOT EXISTS service_orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_ref VARCHAR(20) NOT NULL UNIQUE,
    service_id VARCHAR(50) NOT NULL,
    service_name VARCHAR(100) NOT NULL,
    package_id INT NOT NULL,
    package_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    balance_type ENUM('main','offer') DEFAULT 'main',
    status ENUM('pending','processing','completed','cancelled') DEFAULT 'pending',
    cancel_reason TEXT DEFAULT NULL,
    delivery_text TEXT DEFAULT NULL,
    delivery_sent_at TIMESTAMP NULL,
    receipt_confirmed TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- সার্ভিস প্যাকেজ টেবিল (Admin থেকে কন্ট্রোল)
CREATE TABLE IF NOT EXISTS service_packages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    service_id VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    popular TINYINT(1) DEFAULT 0,
    sort_order INT DEFAULT 0,
    status ENUM('active','inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
