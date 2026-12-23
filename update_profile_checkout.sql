-- ============================================================
-- Обновление rc_object: профиль, оплата/доставка, обмен заказов
-- Выполнить ОДИН раз (phpMyAdmin -> SQL):
-- ============================================================
USE `rc_object`;

-- 1) Заказ: способ оплаты, способ получения, адрес, стоимость доставки
ALTER TABLE `order`
    ADD COLUMN IF NOT EXISTS `Payment_method`  VARCHAR(50)  NOT NULL DEFAULT 'Картой онлайн',
    ADD COLUMN IF NOT EXISTS `Delivery_method` VARCHAR(50)  NOT NULL DEFAULT 'Самовывоз',
    ADD COLUMN IF NOT EXISTS `Address`         VARCHAR(255) DEFAULT NULL,
    ADD COLUMN IF NOT EXISTS `Delivery_cost`   INT          NOT NULL DEFAULT 0;

-- 2) Заявки на обмен заказов (пользователь нажимает "Обменять заказ")
CREATE TABLE IF NOT EXISTS `exchange_requests` (
    `ID_Request` INT AUTO_INCREMENT PRIMARY KEY,
    `ID_Order`   INT  NOT NULL,
    `ID_Users`   INT  NOT NULL,
    `Reason`     TEXT DEFAULT NULL,
    `Status`     VARCHAR(30) NOT NULL DEFAULT 'Новая',
    `Date`       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`ID_Order`) REFERENCES `order` (`ID_Order`) ON DELETE CASCADE,
    FOREIGN KEY (`ID_Users`) REFERENCES `users`  (`ID_Users`) ON DELETE CASCADE
);

-- 3) Страховка для страницы редактирования товара
--    (product_save.php сам создаст колонку при необходимости, но лучше выполнить и это)
ALTER TABLE `products` ADD COLUMN IF NOT EXISTS `Full_description` TEXT;