-- =========================================================
-- CSDL WEBSITE BAN HANG TONG HOP: SHOPNHANH
-- He quan tri CSDL: MySQL 8.0+
-- =========================================================

CREATE DATABASE IF NOT EXISTS shopnhanh
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE shopnhanh;

-- 1. BANG DANH MUC SAN PHAM
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(500),
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. BANG SAN PHAM
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(12,2) NOT NULL,
    original_price DECIMAL(12,2),
    stock_quantity INT NOT NULL DEFAULT 0,
    image_url VARCHAR(500),
    sku VARCHAR(50) UNIQUE,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_categories
        FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT chk_products_price CHECK (price >= 0),
    CONSTRAINT chk_products_original_price CHECK (original_price IS NULL OR original_price >= price),
    CONSTRAINT chk_products_stock CHECK (stock_quantity >= 0),
    INDEX idx_products_name (product_name),
    INDEX idx_products_category (category_id)
) ENGINE=InnoDB;

-- 3. BANG KHACH HANG
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    password_hash VARCHAR(255),
    address VARCHAR(300),
    ward VARCHAR(100),
    district VARCHAR(100),
    city VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- 4. BANG HOA DON / DON HANG
CREATE TABLE orders (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    recipient_name VARCHAR(150) NOT NULL,
    recipient_phone VARCHAR(20) NOT NULL,
    shipping_address VARCHAR(500) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    shipping_fee DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    payment_method ENUM('COD','BANK_TRANSFER','E_WALLET','CARD') NOT NULL DEFAULT 'COD',
    payment_status ENUM('UNPAID','PAID','REFUNDED') NOT NULL DEFAULT 'UNPAID',
    order_status ENUM('PENDING','CONFIRMED','SHIPPING','COMPLETED','CANCELLED') NOT NULL DEFAULT 'PENDING',
    customer_note VARCHAR(1000),
    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT chk_orders_amounts CHECK (
        subtotal >= 0 AND shipping_fee >= 0 AND discount_amount >= 0 AND total_amount >= 0
    ),
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_date (order_date),
    INDEX idx_orders_status (order_status)
) ENGINE=InnoDB;

-- 5. BANG CHI TIET HOA DON
-- Luu don gia tai thoi diem mua hang, khong phu thuoc gia hien tai cua san pham.
CREATE TABLE order_details (
    order_detail_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id BIGINT NOT NULL,
    product_id INT NOT NULL,
    product_name_snapshot VARCHAR(200) NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    quantity INT NOT NULL,
    line_total DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_order_details_orders
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_order_details_products
        FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT chk_order_details_price CHECK (unit_price >= 0),
    CONSTRAINT chk_order_details_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_details_total CHECK (line_total >= 0),
    INDEX idx_order_details_order (order_id),
    INDEX idx_order_details_product (product_id)
) ENGINE=InnoDB;

-- =========================================================
-- DU LIEU MAU
-- =========================================================
INSERT INTO categories (category_name, description) VALUES
('Điện thoại', 'Điện thoại và phụ kiện'),
('Laptop', 'Laptop và máy tính'),
('Thời trang', 'Quần áo và phụ kiện thời trang'),
('Giày dép', 'Giày thể thao và giày thời trang'),
('Gia dụng', 'Đồ dùng trong gia đình'),
('Mỹ phẩm', 'Sản phẩm làm đẹp và chăm sóc cá nhân'),
('Đồ chơi', 'Đồ chơi trẻ em và quà tặng'),
('Sách', 'Sách và văn phòng phẩm');

INSERT INTO products
(category_id, product_name, description, price, original_price, stock_quantity, image_url, sku)
VALUES
(1, 'Điện thoại Nova X', 'Điện thoại thông minh mẫu', 5990000, 6990000, 25, NULL, 'PHONE-NOVA-X'),
(2, 'Laptop AirBook 14', 'Laptop dùng cho học tập và văn phòng', 13490000, 15990000, 12, NULL, 'LAP-AIR-14'),
(3, 'Áo khoác basic unisex', 'Áo khoác phong cách đơn giản', 329000, 459000, 40, NULL, 'FASH-JACKET-01'),
(4, 'Giày thể thao năng động', 'Giày thể thao sử dụng hằng ngày', 799000, 999000, 30, NULL, 'SHOE-SPORT-01'),
(5, 'Nồi chiên không dầu', 'Thiết bị gia dụng nhà bếp', 1199000, 1599000, 18, NULL, 'HOME-AIRFRYER'),
(6, 'Bộ dưỡng da dịu nhẹ', 'Bộ sản phẩm chăm sóc da', 499000, 650000, 22, NULL, 'BEAUTY-SKIN-01');

-- =========================================================
-- MO TA QUAN HE
-- categories 1 - N products
-- customers 1 - N orders
-- orders 1 - N order_details
-- products 1 - N order_details
--
-- Ghi chu:
-- * Mat khau trong password_hash phai duoc bam an toan o ung dung,
--   khong luu mat khau dang van ban.
-- * Khi tao don hang, ung dung can tinh subtotal/total_amount,
--   kiem tra ton kho va cap nhat stock trong mot transaction.
-- * Day la script tao CSDL; website HTML/CSS/JS hien tai chua ket noi
--   truc tiep toi MySQL. Can backend (vi du Python Flask) de ket noi.
-- =========================================================
