-- Дополнение БД rc_object для редактирования товаров
USE `rc_object`;

-- Полное описание товара (если колонки ещё нет)
ALTER TABLE `products`
    ADD COLUMN IF NOT EXISTS `Full_description` TEXT;

-- Дополнительные фотографии товара
CREATE TABLE IF NOT EXISTS `product_images` (
    `ID_Image`   INT AUTO_INCREMENT PRIMARY KEY,
    `ID_Product` INT NOT NULL,
    `Image`      VARCHAR(150) NOT NULL,
    FOREIGN KEY (`ID_Product`) REFERENCES `products` (`ID_Product`) ON DELETE CASCADE
);

-- Комплектации (модификации) товара
CREATE TABLE IF NOT EXISTS `modifications` (
    `ID_Modification` INT AUTO_INCREMENT PRIMARY KEY,
    `ID_Product`      INT NOT NULL,
    `Name`            VARCHAR(100) NOT NULL,
    `Price`           INT NOT NULL,
    FOREIGN KEY (`ID_Product`) REFERENCES `products` (`ID_Product`) ON DELETE CASCADE
);

-- Администратор (логин: 80000000000, пароль: admin123 — смените после входа!)
INSERT INTO `users` (`ID_Access_rights`, `Name`, `Surname`, `Phone`, `Email`, `Password`)
VALUES (1, 'Админ', 'RC Object', '80000000000', NULL, '$2b$10$0MSU73p14fHaC4Lo5zowI.A.8SgeInA1UXVSE9zPLaOreLH1ht/be')
ON DUPLICATE KEY UPDATE `ID_Access_rights` = 1;