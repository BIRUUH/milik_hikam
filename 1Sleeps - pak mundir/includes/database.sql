-- Create Database
CREATE DATABASE IF NOT EXISTS sleeps;
USE sleeps;

-- Drop existing tables if they exist
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS wishlist;
DROP TABLE IF EXISTS cart;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS admins;

-- Create admins table
CREATE TABLE admins (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(20),
  password VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Create users table
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(20),
  email VARCHAR(50) UNIQUE,
  password VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Create products table
CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  details VARCHAR(500),
  price INT,
  image_01 VARCHAR(100),
  image_02 VARCHAR(100),
  image_03 VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Create cart table
CREATE TABLE cart (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  pid INT,
  name VARCHAR(100),
  price INT,
  quantity INT,
  image VARCHAR(100),
  added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (pid) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Create wishlist table
CREATE TABLE wishlist (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  pid INT,
  name VARCHAR(100),
  price INT,
  image VARCHAR(100),
  added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (pid) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Create orders table
CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  name VARCHAR(20),
  number VARCHAR(10),
  email VARCHAR(50),
  method VARCHAR(50),
  address VARCHAR(500),
  total_products VARCHAR(1000),
  total_price INT,
  placed_on DATE,
  payment_status VARCHAR(20),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Create messages table
CREATE TABLE messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  name VARCHAR(100),
  email VARCHAR(100),
  number VARCHAR(12),
  message VARCHAR(500),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert sample admin
INSERT INTO admins (name, password) VALUES ('admin', '21232f297a57a5a743894a0e4a801fc3'); -- password: admin

-- Insert sample products (Alat Tidur)
INSERT INTO products (name, details, price, image_01) VALUES 
('Bantal Premium 5kg', 'Bantal premium berkualitas tinggi, butiran panjang dan putih bersih', 75000, 'Bantal.jpg'),
('Selimut Goreng 2L', 'Selimut goreng murni, cocok untuk menggoreng dan memasak', 35000, 'Selimut.jpg'),
('Guling Putih 1kg', 'Guling putih premium dengan kemasan rapi dan higienis', 14000, 'Guling.jpg'),
('Telur Ayam 1kg (10 butir)', 'Telur segar dari peternakan terpilih, berstandar SNI', 28000, 'telur.jpg'),
('Mie Instan Kuah 5 pcs', 'Mie instan lezat dengan berbagai pilihan rasa kuah', 12000, 'mie.jpg'),
('Garam Halus 1kg', 'Garam halus berkualitas untuk bumbu masakan', 8000, 'garam.jpg'),
('Mentega 500g', 'Mentega segar untuk roti dan berbagai keperluan masak', 45000, 'mentega.jpg'),
('Tepung Terigu 1kg', 'Tepung terigu berkualitas baik untuk membuat kue dan roti', 12000, 'tepung.jpg'),
('Susu Cair 1L', 'Susu segar cair dengan kandungan gizi lengkap', 22000, 'susu.jpg'),
('Kopi Bubuk 500g', 'Kopi bubuk premium dengan aroma khas yang nikmat', 38000, 'kopi.jpg');
