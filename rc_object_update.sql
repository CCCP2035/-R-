USE `rc_object`;

-- 1. Досоздаём таблицы, которых не хватало
CREATE TABLE IF NOT EXISTS modifications (
    ID_Modification INT AUTO_INCREMENT PRIMARY KEY,
    ID_Product INT NOT NULL,
    Name VARCHAR(100) NOT NULL,
    Price INT NOT NULL,
    FOREIGN KEY (ID_Product) REFERENCES products(ID_Product)
);

CREATE TABLE IF NOT EXISTS product_images (
    ID_Image INT AUTO_INCREMENT PRIMARY KEY,
    ID_Product INT NOT NULL,
    Image VARCHAR(100) NOT NULL,
    FOREIGN KEY (ID_Product) REFERENCES products(ID_Product)
);

-- 2. Досоздаём колонки, которых не хватало
ALTER TABLE products ADD COLUMN IF NOT EXISTS Full_description TEXT;
ALTER TABLE `order`   MODIFY Total DECIMAL(10,2) NOT NULL;
ALTER TABLE order_items ADD COLUMN IF NOT EXISTS Modification_name VARCHAR(100) DEFAULT NULL;

-- 3. Чиним корзину: NULL -> 0, дедупликация, колонка и уникальный индекс
UPDATE `shopping_cart` SET `ID_Modification` = 0 WHERE `ID_Modification` IS NULL;

UPDATE `shopping_cart` sc
JOIN (
    SELECT MIN(`ID_Shopping_cart`) AS keep_id, `ID_Users`, `ID_Product`, `ID_Modification`, SUM(`Count`) AS total_count
    FROM `shopping_cart`
    GROUP BY `ID_Users`, `ID_Product`, `ID_Modification`
    HAVING COUNT(*) > 1
) dup ON sc.`ID_Shopping_cart` = dup.keep_id
SET sc.`Count` = dup.total_count;

DELETE sc FROM `shopping_cart` sc
JOIN (
    SELECT MIN(`ID_Shopping_cart`) AS keep_id, `ID_Users`, `ID_Product`, `ID_Modification`
    FROM `shopping_cart`
    GROUP BY `ID_Users`, `ID_Product`, `ID_Modification`
    HAVING COUNT(*) > 1
) dup ON sc.`ID_Users` = dup.`ID_Users`
   AND sc.`ID_Product` = dup.`ID_Product`
   AND sc.`ID_Modification` = dup.`ID_Modification`
   AND sc.`ID_Shopping_cart` > dup.keep_id;

ALTER TABLE `shopping_cart` MODIFY `ID_Modification` INT NOT NULL DEFAULT 0;
ALTER TABLE `shopping_cart` ADD UNIQUE KEY `uq_cart` (`ID_Users`, `ID_Product`, `ID_Modification`);