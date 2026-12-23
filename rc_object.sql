-- База данных интернет-магазина RC Object
CREATE DATABASE IF NOT EXISTS rc_object CHARACTER SET utf8mb4;
USE rc_object;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS `order`;
DROP TABLE IF EXISTS shopping_cart;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS modifications;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS `type`;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS access_rights;

CREATE TABLE access_rights (
    ID_Access_rights INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL
);

CREATE TABLE users (
    ID_Users INT AUTO_INCREMENT PRIMARY KEY,
    ID_Access_rights INT NOT NULL DEFAULT 2,
    Name VARCHAR(50) NOT NULL,
    Surname VARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Email VARCHAR(100),
    Password VARCHAR(255) NOT NULL,
    FOREIGN KEY (ID_Access_rights) REFERENCES access_rights(ID_Access_rights)
);

CREATE TABLE category (
    ID_Category INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL
);

CREATE TABLE `type` (
    ID_Type INT AUTO_INCREMENT PRIMARY KEY,
    Name VARCHAR(50) NOT NULL
);

CREATE TABLE products (
    ID_Product INT AUTO_INCREMENT PRIMARY KEY,
    ID_Category INT NOT NULL,
    ID_Type INT DEFAULT NULL,
    Name VARCHAR(100) NOT NULL,
    Brand VARCHAR(50) NOT NULL,
    Scale VARCHAR(20) NOT NULL DEFAULT '-',
    Description TEXT,
    Full_description TEXT,                    -- <-- ДОБАВЛЕНО (используется в product.php)
    Price INT NOT NULL,
    Image VARCHAR(100) NOT NULL,
    FOREIGN KEY (ID_Category) REFERENCES category(ID_Category),
    FOREIGN KEY (ID_Type) REFERENCES `type`(ID_Type)
);

-- Модификации (комплектации) товара                    -- <-- ДОБАВЛЕНА ТАБЛИЦА
CREATE TABLE modifications (
    ID_Modification INT AUTO_INCREMENT PRIMARY KEY,
    ID_Product INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Price INT NOT NULL,
    FOREIGN KEY (ID_Product) REFERENCES products(ID_Product)
);

-- Дополнительные фото товара                            -- <-- ДОБАВЛЕНА ТАБЛИЦА
CREATE TABLE product_images (
    ID_Image INT AUTO_INCREMENT PRIMARY KEY,
    ID_Product INT NOT NULL,
    Image VARCHAR(100) NOT NULL,
    FOREIGN KEY (ID_Product) REFERENCES products(ID_Product)
);

CREATE TABLE shopping_cart (
    ID_Shopping_cart INT AUTO_INCREMENT PRIMARY KEY,
    ID_Users INT NOT NULL,
    ID_Product INT NOT NULL,
    ID_Modification INT NOT NULL DEFAULT 0,   -- <-- ДОБАВЛЕНО
    Count INT NOT NULL DEFAULT 1,
    UNIQUE KEY uq_cart (ID_Users, ID_Product, ID_Modification),  -- <-- ДОБАВЛЕНО (нужен для ON DUPLICATE KEY UPDATE)
    FOREIGN KEY (ID_Users) REFERENCES users(ID_Users),
    FOREIGN KEY (ID_Product) REFERENCES products(ID_Product)
);

CREATE TABLE `order` (
    ID_Order INT AUTO_INCREMENT PRIMARY KEY,
    ID_Users INT NOT NULL,
    Total DECIMAL(10,2) NOT NULL,             -- <-- было INT, код считает float
    Order_status VARCHAR(50) NOT NULL DEFAULT 'Новый',
    Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ID_Users) REFERENCES users(ID_Users)
);

CREATE TABLE order_items (
    ID_Item INT AUTO_INCREMENT PRIMARY KEY,
    ID_Order INT NOT NULL,
    Product_name VARCHAR(100) NOT NULL,
    Type_name VARCHAR(50) NOT NULL,
    Modification_name VARCHAR(100) DEFAULT NULL,  -- <-- ДОБАВЛЕНО (используется в createOrder.php и account.php)
    Count INT NOT NULL,
    Price INT NOT NULL,
    FOREIGN KEY (ID_Order) REFERENCES `order`(ID_Order)
);

-- Наполнение (без изменений)
INSERT INTO access_rights (Name) VALUES ('Администратор'), ('Пользователь');
INSERT INTO category (Name) VALUES ('Транспорт'), ('Запчасти');
INSERT INTO `type` (Name) VALUES ('Танк'), ('Самолёт'), ('Машинка'), ('Вертолёт');

INSERT INTO products (ID_Category, ID_Type, Name, Brand, Scale, Description, Price, Image) VALUES
(1, 1, 'Leopard 2A6', 'Heng Long', '1/16', 'Металлический корпус, дым, звук, стрельба шарами', 38990, 'leopard.jpg'),
(1, 1, 'Т-90 «Владимир»', 'Heng Long', '1/16', 'ИК-боевая система, дым, металлическая ходовая', 29990, 't90.jpg'),
(1, 1, 'M1A2 Abrams', 'Heng Long', '1/16', 'Американский ОБТ, дым, звук, подсветка', 34500, 'abrams.jpg'),
(1, 1, 'Tiger I', 'Taigen', '1/16', 'Коллекционная модель, металлический корпус', 42000, 'tiger.jpg'),
(1, 1, 'Т-34-85', 'Torro', '1/10', 'Крупный масштаб, стальная ходовая часть', 56900, 't34.jpg'),
(1, 1, 'Sherman M4A3', 'Torro', '1/10', 'Металлические гусеницы, дым, звук', 52400, 'sherman.jpg'),
(1, 2, 'P-51 Mustang', 'Heng Long', '1/16', 'Самолёт ВВС США, управление по радио, шасси', 27990, 'mustang.jpg'),
(1, 3, 'Crawler 4WD Внедорожник', 'Torro', '1/10', 'Полный привод, металлический каркас, влагозащита', 34990, 'crawler.jpg'),
(1, 4, 'AH-64 Apache', 'Heng Long', '1/16', 'Вертолёт с гироскопом, световые эффекты', 22500, 'apache.jpg');

INSERT INTO products (ID_Category, ID_Type, Name, Brand, Scale, Description, Price, Image) VALUES
(2, NULL, 'Аккумулятор Li-ion 7.4V 1800 mAh', 'Heng Long', '-', 'Для танков Heng Long серии 1/16', 2490, 'battery.jpg'),
(2, NULL, 'Металлические гусеницы (пара)', 'Taigen', '-', 'Стальные гусеницы для танков Taigen', 4990, 'tracks.jpg'),
(2, NULL, 'Ствол пушки 6 мм', 'Torro', '-', 'Сменный ствол для танков Torro 1/16', 1290, 'barrel.jpg');