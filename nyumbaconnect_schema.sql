CREATE DATABASE nyumbaconnect CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE nyumbaconnect;

-- 1. USERS
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) UNIQUE NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  user_type ENUM('admin','landlord','tenant') NOT NULL,
  status ENUM('active','pending','suspended') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. PROPERTIES
CREATE TABLE properties (
  id INT AUTO_INCREMENT PRIMARY KEY,
  landlord_id INT NOT NULL,
  property_name VARCHAR(100) NOT NULL,
  property_type VARCHAR(50),
  address TEXT,
  city VARCHAR(50),
  state VARCHAR(50),
  zip_code VARCHAR(20),
  total_units INT DEFAULT 0,
  description TEXT,
  amenities JSON,
  images JSON,
  latitude DECIMAL(10,7),
  longitude DECIMAL(10,7),
  status ENUM('active','inactive') DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (landlord_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. UNITS
CREATE TABLE units (
  id INT AUTO_INCREMENT PRIMARY KEY,
  property_id INT NOT NULL,
  unit_number VARCHAR(20) NOT NULL,
  bedrooms INT,
  bathrooms DECIMAL(3,1),
  square_feet INT,
  rent_amount DECIMAL(10,2),
  status ENUM('vacant','occupied') DEFAULT 'vacant',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (property_id) REFERENCES properties(id) ON DELETE CASCADE
);

-- 4. TENANTS
CREATE TABLE tenants (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  unit_id INT NOT NULL,
  lease_start DATE,
  lease_end DATE,
  rent_amount DECIMAL(10,2),
  deposit_amount DECIMAL(10,2),
  status ENUM('active','terminated') DEFAULT 'active',
  paid_until DATE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE CASCADE
);

-- 5. PAYMENTS
-- NOTE: tenant_id now correctly references tenants(id) instead of users(id),
-- so a payment is tied to a specific lease rather than just a user account.
CREATE TABLE payments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tenant_id INT NOT NULL,
  property_id INT,
  unit_id INT,
  amount DECIMAL(10,2) NOT NULL,
  payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  due_date DATE,
  payment_method VARCHAR(50),
  transaction_id VARCHAR(100),
  status ENUM('paid','pending','failed') DEFAULT 'paid',
  receipt_url VARCHAR(255),
  months_paid INT,
  paid_until DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (tenant_id) REFERENCES tenants(id) ON DELETE CASCADE,
  FOREIGN KEY (property_id) REFERENCES properties(id) ON DELETE SET NULL,
  FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE SET NULL
);

-- 6. COMPLAINTS
CREATE TABLE complaints (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tenant_id INT NOT NULL,
  unit_id INT,
  category VARCHAR(50),
  title VARCHAR(200),
  description TEXT,
  priority ENUM('low','medium','high') DEFAULT 'medium',
  status ENUM('pending','in-progress','resolved') DEFAULT 'pending',
  images JSON,
  resolution_notes TEXT,
  resolved_date DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (tenant_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE SET NULL
);

-- 7. MAINTENANCE_REQUESTS
CREATE TABLE maintenance_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tenant_id INT NOT NULL,
  unit_id INT,
  category VARCHAR(50),
  title VARCHAR(200),
  description TEXT,
  priority ENUM('low','medium','high') DEFAULT 'medium',
  status ENUM('pending','in-progress','completed') DEFAULT 'pending',
  images JSON,
  estimated_cost DECIMAL(10,2),
  scheduled_date DATE,
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (tenant_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE SET NULL
);

-- 8. NOTIFICATIONS
CREATE TABLE notifications (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  title VARCHAR(200),
  message TEXT,
  type VARCHAR(50),
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 9. ADMIN_LOGS
CREATE TABLE admin_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  admin_id INT NOT NULL,
  action VARCHAR(100),
  target_table VARCHAR(50),
  target_id INT,
  details TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 10. LANDLORD_DOCUMENTS
CREATE TABLE landlord_documents (
  id INT AUTO_INCREMENT PRIMARY KEY,
  landlord_id INT NOT NULL,
  document_type VARCHAR(50),
  file_url VARCHAR(255),
  verification_status ENUM('pending','verified','rejected') DEFAULT 'pending',
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (landlord_id) REFERENCES users(id) ON DELETE CASCADE
);
