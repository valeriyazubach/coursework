DROP DATABASE IF EXISTS lite_company;
CREATE DATABASE lite_company;
USE lite_company;

CREATE TABLE IF NOT EXISTS department (
  department_id INT NOT NULL AUTO_INCREMENT,
  department_name VARCHAR(100) NOT NULL UNIQUE,
  city VARCHAR(50) NOT NULL DEFAULT 'Lviv',
  street VARCHAR(100),                  
  building_no VARCHAR(20) NOT NULL,                    
  PRIMARY KEY (department_id)
);

CREATE TABLE IF NOT EXISTS employee (
  employee_id INT NOT NULL AUTO_INCREMENT,
  user_name VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL, 
  first_name VARCHAR(30) NOT NULL,
  last_name VARCHAR(30) NOT NULL,
  position VARCHAR(100),
  employment_date DATE,
  department_id INT,          
  manager_id INT,
  email VARCHAR(100) NOT NULL UNIQUE,
  phone_number VARCHAR(20),
  PRIMARY KEY (employee_id)
);


CREATE TABLE IF NOT EXISTS supplier (
  supplier_id INT NOT NULL AUTO_INCREMENT,
  company_name VARCHAR(100) NOT NULL UNIQUE,
  contact_person VARCHAR(100),
  phone_number VARCHAR(20) NOT NULL,
  email VARCHAR(100),
  contract_number VARCHAR(50),
  PRIMARY KEY (supplier_id)
);

CREATE TABLE IF NOT EXISTS customer (
  customer_id INT NOT NULL AUTO_INCREMENT,
  customer_username VARCHAR(50) UNIQUE,
  customer_password VARCHAR(255),
  first_name VARCHAR(30) NOT NULL,
  last_name VARCHAR(30) NOT NULL,
  gender CHAR(1), 
  birth_date DATE,
  phone_number VARCHAR(20) UNIQUE, 
  email VARCHAR(100) UNIQUE,
  address VARCHAR(255),
  discount DECIMAL(4,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (customer_id)
);

CREATE TABLE IF NOT EXISTS product (
  product_id INT NOT NULL AUTO_INCREMENT,
  supplier_id INT NOT NULL,
  name VARCHAR(100) NOT NULL,
  purchase_price DECIMAL(10,2) NOT NULL, 
  retail_price DECIMAL(10,2) NOT NULL,   
  category VARCHAR(50),                  
  subcategory VARCHAR(100),
  description VARCHAR(255),
  stock INT NOT NULL DEFAULT 0,
  color VARCHAR(50),
  dimensions VARCHAR(100),            
  material VARCHAR(100),                
  warranty VARCHAR(50),
  PRIMARY KEY (product_id)
);

CREATE TABLE IF NOT EXISTS characteristics (
  characteristic_id INT NOT NULL AUTO_INCREMENT,
  product_id INT NOT NULL,
  characteristic_name VARCHAR(100) NOT NULL,
  characteristic_value VARCHAR(255) NOT NULL,
  PRIMARY KEY (characteristic_id)
);

CREATE TABLE IF NOT EXISTS images (
  image_id INT NOT NULL AUTO_INCREMENT,
  product_id INT NOT NULL,
  image_url VARCHAR(255) NOT NULL,
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (image_id)
);

CREATE TABLE IF NOT EXISTS orders ( 
  orders_id INT NOT NULL AUTO_INCREMENT,
  customer_id INT,
  employee_id INT,                
  orders_date DATETIME NOT NULL,   
  orders_status VARCHAR(50) NOT NULL DEFAULT 'Нове',  
  delivery_type VARCHAR(50) NOT NULL DEFAULT 'Самовивіз',
  PRIMARY KEY (orders_id)
);

CREATE TABLE IF NOT EXISTS invoice (
  invoice_id INT NOT NULL AUTO_INCREMENT,
  orders_id INT NOT NULL UNIQUE,      
  total DECIMAL(10,2) NOT NULL,
  payment_status VARCHAR(50) NOT NULL DEFAULT 'Не оплачено', 
  invoice_date DATETIME NOT NULL,
  PRIMARY KEY (invoice_id)
);

CREATE TABLE IF NOT EXISTS order_details (
  order_details_id INT NOT NULL AUTO_INCREMENT,
  orders_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  purchase_price_at_sale DECIMAL(10,2) NOT NULL, 
  retail_price_at_sale DECIMAL(10,2) NOT NULL,  
  PRIMARY KEY (order_details_id)
);

CREATE TABLE IF NOT EXISTS wishlist (
  wishlist_id INT NOT NULL AUTO_INCREMENT,
  customer_id INT NOT NULL,
  product_id INT NOT NULL,
  added_date DATETIME NOT NULL,
  PRIMARY KEY (wishlist_id)
);

CREATE TABLE IF NOT EXISTS cart (
  cart_id INT NOT NULL AUTO_INCREMENT,
  customer_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  added_date DATETIME NOT NULL,
  PRIMARY KEY (cart_id)
);

CREATE TABLE IF NOT EXISTS reviews (
  review_id INT NOT NULL AUTO_INCREMENT,
  product_id INT NOT NULL,
  customer_id INT NOT NULL,
  rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  review_date DATETIME NOT NULL,
  PRIMARY KEY (review_id)
);

CREATE TABLE IF NOT EXISTS support (
  support_id INT NOT NULL AUTO_INCREMENT,
  customer_id INT NOT NULL,
  employee_id INT,                  
  subject VARCHAR(100) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Open',
  submitted_date DATETIME NOT NULL,
  PRIMARY KEY (support_id)
);


ALTER TABLE employee
  ADD CONSTRAINT fk_employee_department FOREIGN KEY (department_id) REFERENCES department(department_id) ON DELETE RESTRICT,
  ADD CONSTRAINT fk_employee_manager FOREIGN KEY (manager_id) REFERENCES employee(employee_id) ON DELETE SET NULL;

ALTER TABLE product
  ADD CONSTRAINT fk_product_supplier FOREIGN KEY (supplier_id) REFERENCES supplier(supplier_id) ON DELETE RESTRICT;

ALTER TABLE characteristics
  ADD CONSTRAINT fk_characteristics_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE;

ALTER TABLE images
  ADD CONSTRAINT fk_images_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE;

ALTER TABLE orders
  ADD CONSTRAINT fk_order_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE SET NULL,
  ADD CONSTRAINT fk_order_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE SET NULL;

ALTER TABLE invoice
  ADD CONSTRAINT fk_invoice_order FOREIGN KEY (orders_id) REFERENCES orders(orders_id) ON DELETE CASCADE;

ALTER TABLE order_details
  ADD CONSTRAINT fk_details_order FOREIGN KEY (orders_id) REFERENCES orders(orders_id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_details_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE;

ALTER TABLE wishlist
  ADD CONSTRAINT fk_wishlist_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_wishlist_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE;

ALTER TABLE cart
  ADD CONSTRAINT fk_cart_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_cart_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE;

ALTER TABLE reviews
  ADD CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES product(product_id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_reviews_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE;

ALTER TABLE support
  ADD CONSTRAINT fk_support_customer FOREIGN KEY (customer_id) REFERENCES customer(customer_id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_support_employee FOREIGN KEY (employee_id) REFERENCES employee(employee_id) ON DELETE SET NULL;
