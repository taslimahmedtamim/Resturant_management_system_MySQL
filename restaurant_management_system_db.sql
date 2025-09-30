
DROP DATABASE IF EXISTS restaurant_management_system_db;
CREATE DATABASE restaurant_management_system_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE restaurant_management_system_db;




CREATE TABLE branches (
  branch_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_name VARCHAR(100) NOT NULL,
  address_line VARCHAR(200) NOT NULL,
  city VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(150),
  open_time TIME,
  close_time TIME
) ENGINE=InnoDB;


CREATE TABLE customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(150),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;


CREATE TABLE roles (
  role_id INT AUTO_INCREMENT PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;


CREATE TABLE employees (
  employee_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  first_name VARCHAR(80) NOT NULL,
  last_name VARCHAR(80) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(150),
  hire_date DATE NOT NULL,
  salary DECIMAL(10,2) NOT NULL,
  manager_id INT NULL,
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
  FOREIGN KEY (manager_id) REFERENCES employees(employee_id)
    ON DELETE SET NULL
) ENGINE=InnoDB;


CREATE TABLE employee_roles (
  employee_id INT NOT NULL,
  role_id INT NOT NULL,
  PRIMARY KEY (employee_id, role_id),
  FOREIGN KEY (employee_id) REFERENCES employees(employee_id) ON DELETE CASCADE,
  FOREIGN KEY (role_id) REFERENCES roles(role_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE dining_tables (
  table_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  table_number INT NOT NULL,
  seat_count INT NOT NULL,
  UNIQUE KEY uq_table (branch_id, table_number),
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE reservations (
  reservation_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  branch_id INT NOT NULL,
  table_id INT NOT NULL,
  reserved_at DATETIME NOT NULL,
  guest_count INT NOT NULL,
  note VARCHAR(255),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE,
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id) ON DELETE CASCADE,
  FOREIGN KEY (table_id) REFERENCES dining_tables(table_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE menu_categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;


CREATE TABLE menu_items (
  item_id INT AUTO_INCREMENT PRIMARY KEY,
  category_id INT NOT NULL,
  item_name VARCHAR(120) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  is_active TINYINT(1) DEFAULT 1,
  FOREIGN KEY (category_id) REFERENCES menu_categories(category_id)
) ENGINE=InnoDB;


CREATE TABLE units (
  unit_id INT AUTO_INCREMENT PRIMARY KEY,
  unit_name VARCHAR(30) NOT NULL UNIQUE -- e.g., kg, g, liter, ml, piece
) ENGINE=InnoDB;


CREATE TABLE ingredients (
  ingredient_id INT AUTO_INCREMENT PRIMARY KEY,
  ingredient_name VARCHAR(120) NOT NULL UNIQUE,
  unit_id INT NOT NULL,
  FOREIGN KEY (unit_id) REFERENCES units(unit_id)
) ENGINE=InnoDB;


CREATE TABLE menu_item_ingredients (
  item_id INT NOT NULL,
  ingredient_id INT NOT NULL,
  qty_per_item DECIMAL(10,3) NOT NULL,
  PRIMARY KEY (item_id, ingredient_id),
  FOREIGN KEY (item_id) REFERENCES menu_items(item_id) ON DELETE CASCADE,
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(ingredient_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE suppliers (
  supplier_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_name VARCHAR(150) NOT NULL,
  phone VARCHAR(20),
  email VARCHAR(150),
  city VARCHAR(100)
) ENGINE=InnoDB;


CREATE TABLE purchases (
  purchase_id INT AUTO_INCREMENT PRIMARY KEY,
  supplier_id INT NOT NULL,
  branch_id INT NOT NULL,
  purchase_date DATE NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
) ENGINE=InnoDB;


CREATE TABLE purchase_items (
  purchase_item_id INT AUTO_INCREMENT PRIMARY KEY,
  purchase_id INT NOT NULL,
  ingredient_id INT NOT NULL,
  qty DECIMAL(12,3) NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (purchase_id) REFERENCES purchases(purchase_id) ON DELETE CASCADE,
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(ingredient_id)
) ENGINE=InnoDB;


CREATE TABLE inventory_stock (
  branch_id INT NOT NULL,
  ingredient_id INT NOT NULL,
  qty_on_hand DECIMAL(12,3) NOT NULL DEFAULT 0,
  PRIMARY KEY (branch_id, ingredient_id),
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id) ON DELETE CASCADE,
  FOREIGN KEY (ingredient_id) REFERENCES ingredients(ingredient_id)
) ENGINE=InnoDB;

CREATE TABLE delivery_addresses (
  address_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  address_line VARCHAR(200) NOT NULL,
  city VARCHAR(100) NOT NULL,
  phone VARCHAR(20),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  branch_id INT NOT NULL,
  customer_id INT NULL,
  table_id INT NULL,
  address_id INT NULL,
  order_type ENUM('dine_in','takeaway','delivery') NOT NULL,
  order_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status ENUM('placed','preparing','served','completed','canceled') NOT NULL DEFAULT 'placed',
  FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (table_id) REFERENCES dining_tables(table_id),
  FOREIGN KEY (address_id) REFERENCES delivery_addresses(address_id)
) ENGINE=InnoDB;


CREATE TABLE order_items (
  order_item_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  item_id INT NOT NULL,
  qty INT NOT NULL,
  price_each DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
  FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
) ENGINE=InnoDB;


CREATE TABLE payments (
  payment_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  paid_amount DECIMAL(10,2) NOT NULL,
  paid_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  method ENUM('cash','card','bkash','nagad') NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_employees_email ON employees(email);
CREATE INDEX idx_menu_items_name ON menu_items(item_name);
CREATE INDEX idx_orders_time ON orders(order_time);



INSERT INTO branches (branch_name, address_line, city, phone, email, open_time, close_time) VALUES
('Dhanmondi Branch', 'House 12, Road 4, Dhanmondi', 'Dhaka', '+8801711001100', 'dhanmondi.branch@gmail.com', '10:00', '23:00'),
('GEC Branch', 'GEC Circle, Panchlaish', 'Chattogram', '+8801812001200', 'gec.branch@gmail.com', '10:00', '23:00'),
('Khulna Branch', 'KDA Avenue, Sonadanga', 'Khulna', '+8801913001300', 'khulna.branch@gmail.com', '10:00', '23:00');

INSERT INTO customers (first_name, last_name, phone, email) VALUES
('Rahim','Uddin','+8801711111111','rahim.uddin@gmail.com'),
('Karim','Hasan','+8801711222333','karim.hasan@gmail.com'),
('Tasnim','Akter','+8801811445566','tasnim.akter@gmail.com'),
('Sohel','Rana','+8801911667788','sohel.rana@gmail.com'),
('Nusrat','Jahan','+8801511888999','nusrat.jahan@gmail.com'),
('Fahim','Ahmed','+8801311223344','fahim.ahmed@gmail.com'),
('Mitu','Khatun','+8801711998877','mitu.khatun@gmail.com'),
('Samiul','Islam','+8801712333444','samiul.islam@gmail.com');

INSERT INTO roles (role_name) VALUES
('Manager'),('Chef'),('Waiter'),('Cashier'),('Delivery'),('Admin');

INSERT INTO employees (branch_id, first_name, last_name, phone, email, hire_date, salary, manager_id) VALUES
(1,'Md.','Jalal','+8801700000001','jalal.manager@gmail.com','2023-01-10',65000,NULL),
(1,'Rafiq','Mia','+8801700000002','rafiq.chef@gmail.com','2023-02-15',42000,1),
(1,'Selim','Hossain','+8801700000003','selim.waiter@gmail.com','2023-03-20',25000,1),
(2,'Shila','Akter','+8801800000004','shila.manager@gmail.com','2022-11-05',63000,NULL),
(2,'Kamal','Uddin','+8801800000005','kamal.chef@gmail.com','2023-04-12',41000,4),
(3,'Rupa','Sultana','+8801900000006','rupa.cashier@gmail.com','2023-05-30',28000,NULL);

INSERT INTO employee_roles (employee_id, role_id) VALUES
(1,1),(1,6),
(2,2),
(3,3),
(4,1),
(5,2),
(6,4);

INSERT INTO dining_tables (branch_id, table_number, seat_count) VALUES
(1,1,4),(1,2,4),(1,3,2),(1,4,6),(1,5,2),
(2,1,4),(2,2,6),(2,3,2),(2,4,4),
(3,1,4),(3,2,2),(3,3,6);

INSERT INTO menu_categories (category_name) VALUES
('Starter'),('Main Course'),('Biriyani'),('Set Menu'),('Beverage'),('Dessert');

INSERT INTO units (unit_name) VALUES
('kg'),('g'),('liter'),('ml'),('piece'),('pack');

INSERT INTO ingredients (ingredient_name, unit_id) VALUES
('Rice',1),
('Chicken',1),
('Beef',1),
('Onion',1),
('Garlic',1),
('Ginger',1),
('Oil',3),
('Spice Mix',6),
('Salt',6),
('Sugar',6),
('Milk',3),
('Tea',6),
('Bread',6),
('Egg',5),
('Potato',1),
('Tomato',1);

INSERT INTO suppliers (supplier_name, phone, email, city) VALUES
('Kazi Traders','+8801712340001','kazi.traders@gmail.com','Dhaka'),
('Chattogram Foods','+8801812340002','ctg.foods@gmail.com','Chattogram'),
('Khulna Agro','+8801912340003','khulna.agro@gmail.com','Khulna'),
('Desh Spice House','+8801712340004','desh.spice@gmail.com','Dhaka'),
('Prime Dairy','+8801712340005','prime.dairy@gmail.com','Narayanganj');

-- Purchases
INSERT INTO purchases (supplier_id, branch_id, purchase_date, total_amount) VALUES
(1,1,'2025-07-01',80000.00),
(2,2,'2025-07-02',60000.00),
(3,3,'2025-07-03',45000.00),
(4,1,'2025-07-05',20000.00),
(5,1,'2025-07-06',15000.00);

INSERT INTO purchase_items (purchase_id, ingredient_id, qty, unit_price) VALUES
(1,1,500,50.00),  
(1,4,100,40.00),  
(1,7,200,120.00),  
(2,2,300,180.00),  
(2,8,50,500.00),   
(3,3,200,600.00),
(4,8,30,550.00),   
(5,11,300,80.00);  


INSERT INTO inventory_stock (branch_id, ingredient_id, qty_on_hand) VALUES
(1,1,500),(1,4,100),(1,7,200),(1,8,80),(1,11,300),
(2,2,300),(2,8,50),
(3,3,200);


INSERT INTO menu_items (category_id, item_name, price, is_active) VALUES
(1,'Chicken Pakora',180.00,1),
(1,'French Fry',150.00,1),
(2,'Chicken Curry',320.00,1),
(2,'Beef Bhuna',450.00,1),
(3,'Chicken Biriyani',280.00,1),
(3,'Beef Biriyani',360.00,1),
(4,'Set Menu A',520.00,1),
(4,'Set Menu B',620.00,1),
(5,'Milk Tea',60.00,1),
(5,'Lemon Juice',90.00,1),
(6,'Firni',120.00,1),
(6,'Jilapi',100.00,1),
(2,'Veg Curry',220.00,1),
(5,'Mineral Water 500ml',25.00,1),
(1,'Vegetable Pakora',160.00,1),
(2,'Egg Curry',200.00,1),
(6,'Mishti Doi',140.00,1),
(5,'Cold Coffee',180.00,1),
(2,'Grilled Chicken',380.00,1),
(2,'Masala Tomato Curry',240.00,1);


INSERT INTO menu_item_ingredients (item_id, ingredient_id, qty_per_item) VALUES

(1,2,0.150),(1,7,0.030),(1,8,0.010),(1,9,0.005),

(2,15,0.200),(2,7,0.020),(2,9,0.005),

(3,2,0.250),(3,4,0.050),(3,5,0.010),(3,6,0.010),(3,7,0.030),(3,8,0.010),(3,9,0.005),

(4,3,0.300),(4,4,0.060),(4,5,0.012),(4,6,0.012),(4,7,0.035),(4,8,0.012),(4,9,0.005),

(5,1,0.300),(5,2,0.200),(5,4,0.050),(5,7,0.030),(5,8,0.015),(5,9,0.005),

(6,1,0.320),(6,3,0.220),(6,4,0.050),(6,7,0.030),(6,8,0.015),(6,9,0.005),

(7,1,0.250),(7,2,0.150),(7,14,1.000),(7,4,0.040),(7,7,0.015),(7,8,0.008),

(8,1,0.250),(8,3,0.150),(8,14,1.000),(8,4,0.040),(8,7,0.015),(8,8,0.008),

(9,11,0.200),(9,12,0.005),(9,10,0.010),

(10,10,0.020),

(11,1,0.080),(11,11,0.150),(11,10,0.020),

(12,10,0.080),(12,7,0.010),

(13,4,0.040),(13,5,0.010),(13,6,0.010),(13,7,0.020),(13,16,0.080),

(14,7,0.000),

(15,15,0.200),(15,7,0.020),(15,8,0.010),

(16,14,2.000),(16,4,0.030),(16,5,0.008),(16,7,0.015),(16,8,0.008),

(17,11,0.200),(17,10,0.030),

(18,11,0.200),(18,10,0.020),

(19,2,0.300),(19,7,0.015),(19,8,0.010),

(20,16,0.150),(20,4,0.040),(20,6,0.010),(20,7,0.015),(20,8,0.010);


INSERT INTO reservations (customer_id, branch_id, table_id, reserved_at, guest_count, note) VALUES
(1,1,1,'2025-08-15 19:30:00',4,'Birthday dinner'),
(2,1,4,'2025-08-16 13:00:00',6,'Family lunch'),
(3,2,7,'2025-08-17 20:00:00',2,'Anniversary'),
(4,3,11,'2025-08-18 18:45:00',2,'Window seat requested');


INSERT INTO delivery_addresses (customer_id, address_line, city, phone) VALUES
(1, 'Road 7, Mirpur 10', 'Dhaka', '+8801711111111'),
(2, 'Agrabad, CDA Ave', 'Chattogram', '+8801711222333'),
(3, 'Sonadanga, KDA', 'Khulna', '+8801911667788');


INSERT INTO orders (branch_id, customer_id, table_id, address_id, order_type, order_time, status) VALUES
(1,1,1,NULL,'dine_in','2025-08-10 12:15:00','completed'),
(1,2,NULL,NULL,'takeaway','2025-08-10 13:20:00','completed'),
(2,3,NULL,2,'delivery','2025-08-11 19:10:00','completed'),
(3,4,NULL,3,'delivery','2025-08-12 20:05:00','completed'),
(1,5,2,NULL,'dine_in','2025-08-12 21:00:00','served'),
(2,6,6,NULL,'dine_in','2025-08-13 14:30:00','preparing');

INSERT INTO order_items (order_id, item_id, qty, price_each) VALUES
(1,5,2,280.00),(1,9,2,60.00),(1,11,2,120.00),
(2,1,1,180.00),(2,5,1,280.00),
(3,6,2,360.00),(3,10,2,90.00),
(4,4,1,450.00),(4,18,2,180.00),
(5,7,2,520.00),(5,14,2,25.00),
(6,3,1,320.00),(6,2,1,150.00);

INSERT INTO payments (order_id, paid_amount, method) VALUES
(1, 860.00, 'cash'),
(2, 460.00, 'bkash'),
(3, 900.00, 'card'),
(4, 810.00, 'bkash'),
(5, 1090.00, 'cash'),
(6, 470.00, 'nagad');
