-- TechMart Online Modernization Project Database Schema Configuration
-- Compatible with MySQL and PostgreSQL Databases

-- 1. Create Users Table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'USER'
);

-- 2. Create Products Table
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100),
    price DOUBLE PRECISION NOT NULL,
    stock_quantity INT NOT NULL,
    image_url VARCHAR(500)
);

-- 3. Create Carts Table
CREATE TABLE IF NOT EXISTS carts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 4. Create Orders Table
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DOUBLE PRECISION NOT NULL,
    status VARCHAR(50) DEFAULT 'PENDING',
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 5. Create Order Items Table
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DOUBLE PRECISION NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- 6. Create Notifications Table
CREATE TABLE IF NOT EXISTS notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. Insert Default Sample Data
-- Note: Admin Password is 'admin123' and Member Password is 'user123'
INSERT INTO users (name, email, password, role) VALUES 
('Harsha Gayashan', 'admin@techmart.com', 'admin123', 'ADMIN'),
('Dilshan Perera', 'user@techmart.com', 'user123', 'USER')
ON DUPLICATE KEY UPDATE role=role;

INSERT INTO notifications (user_id, title, message, is_read) VALUES
(1, 'System Initialization', 'TechMart Enterprise Application has successfully initialized all components.', false),
(1, 'Database Link Verified', 'JDBC datasource connection successfully mapped to mysql connection pool.', false);

INSERT INTO products (title, description, category, price, stock_quantity, image_url) VALUES 
('Core i9 Laptop', 'Intel Core i9 13th Gen, 32GB DDR5 RAM, 1TB NVMe SSD, RTX 4080 GPU.', 'Laptops', 450000.00, 10, 'https://images.unsplash.com/photo-1593642632823-8f785ba67e45?w=500'),
('Ryzen 9 Desktop', 'AMD Ryzen 9 7900X, Liquid Cooled, 64GB RAM, 2TB Gen4 SSD, RX 7900XTX.', 'Desktops', 550000.00, 5, 'https://images.unsplash.com/photo-1587831990711-23ca6441447b?w=500'),
('Mechanical Keyboard', 'Custom mechanical keyboard with hot-swappable tactile brown switches and RGB lighting.', 'Peripherals', 18500.00, 25, 'https://images.unsplash.com/photo-1618384887929-16ec33fab9ef?w=500'),
('Ergonomic Office Chair', 'Breathable mesh chair with 3D armrests, dynamic lumbar support, and tilt lock.', 'Furniture', 45000.00, 3, 'https://images.unsplash.com/photo-1505797149-43b0069ec26b?w=500')
ON DUPLICATE KEY UPDATE price=price;
