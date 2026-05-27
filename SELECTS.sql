USE lite_company;

SELECT * FROM department;
SELECT * FROM employee;
SELECT * FROM supplier;
SELECT * FROM customer;
SELECT * FROM product;
SELECT * FROM characteristics;
SELECT * FROM images;
SELECT * FROM orders;
SELECT * FROM invoice;
SELECT * FROM order_details;
SELECT * FROM wishlist;
SELECT * FROM cart;
SELECT * FROM reviews;
SELECT * FROM support;

-- Інформація по клієнтах
SELECT 
    c.customer_id AS 'ID Клієнта',
    CONCAT(c.last_name, ' ', c.first_name) AS 'Покупець',
    c.email AS 'Електронна пошта',
    c.phone_number AS 'Телефон',
    c.address AS 'Адреса доставки',
    ROUND(c.discount * 100, 0) AS 'Поточна знижка (%)',
    COUNT(DISTINCT o.orders_id) AS 'Всього замовлень (шт)',
    IFNULL(ROUND(SUM(od.quantity * od.retail_price_at_sale), 2), 0.00) AS 'Загалом витрачено (грн)'
FROM customer c
LEFT JOIN `orders` o ON c.customer_id = o.customer_id
LEFT JOIN order_details od ON o.orders_id = od.orders_id
GROUP BY c.customer_id, c.last_name, c.first_name, c.email, c.phone_number, c.address, c.discount
ORDER BY `Загалом витрачено (грн)` DESC;

-- вся інформація по кожному товару
SELECT 
    p.product_id AS 'ID Товару',
    p.name AS 'Назва товару',
    p.category AS 'Категорія',
    p.purchase_price AS 'Ціна закупівлі',
    p.retail_price AS 'Роздрібна ціна',
    p.stock AS 'Залишок на складі',
    s.company_name AS 'Постачальник',
    s.phone_number AS 'Телефон постачальника'
FROM 
    product p
LEFT JOIN 
    supplier s ON p.supplier_id = s.supplier_id;
    
-- список працівників магазину
SELECT 
    employee_id AS 'ID Працівника',
    CONCAT(last_name, ' ', first_name) AS 'Співробітник',
    position AS 'Посада',
    phone_number AS 'Контактний телефон',
    email AS 'Електронна пошта'
FROM employee
ORDER BY last_name ASC;

-- ТОП-5 за кількістю оформлених замовлень
SELECT 
    c.customer_id AS 'ID Клієнта',
    CONCAT(c.last_name, ' ', c.first_name) AS 'Покупець',
    c.phone_number AS 'Телефон',
    COUNT(o.orders_id) AS 'Кількість замовлень'
FROM customer c
JOIN `orders` o ON c.customer_id = o.customer_id 
WHERE c.customer_id <> 99 
GROUP BY c.customer_id, c.last_name, c.first_name, c.phone_number
ORDER BY COUNT(o.orders_id) DESC 
LIMIT 5;

-- Аналіз попиту: меблі, які найчастіше додають у списки бажань
SELECT 
    p.product_id AS 'ID Товару',
    p.name AS 'Назва меблів',
    p.category AS 'Категорія',
    p.retail_price AS 'Ціна (грн)',
    COUNT(w.wishlist_id) AS 'Додано в обране (раз)'
FROM product p
JOIN wishlist w ON p.product_id = w.product_id
GROUP BY p.product_id, p.name, p.category, p.retail_price
ORDER BY COUNT(w.wishlist_id) DESC;

-- Зміна статусу замовлення
UPDATE `orders`
SET orders_status = 'Виконано'
WHERE orders_id = 8; 

-- Список клієнтів, які мають товари у кошику, але ще не оформили замовлення
SELECT 
    c.customer_id AS 'ID Клієнта',
    CONCAT(c.last_name, ' ', c.first_name) AS 'Клієнт',
    c.email AS 'Електронна пошта',
    p.name AS 'Залишений товар',
    cart.quantity AS 'Кількість',
    cart.added_date AS 'Дата додавання'
FROM customer c
JOIN cart ON c.customer_id = cart.customer_id
JOIN product p ON cart.product_id = p.product_id
ORDER BY cart.added_date DESC;

-- Розрахунок загальних фінансових підсумків магазину
SELECT 
    SUM(od.quantity * od.retail_price_at_sale) AS 'Загальна виручка (грн)',
    SUM(od.quantity * od.purchase_price_at_sale) AS 'Сплачено фабрикам (грн)',
    SUM(od.quantity * (od.retail_price_at_sale - od.purchase_price_at_sale)) AS 'Чистий прибуток (грн)'
FROM order_details od
JOIN `orders` o ON od.orders_id = o.orders_id;

-- Рейтинг меблевих категорій за обсягом генерованого прибутку
SELECT 
    p.category AS 'Категорія меблів',
    SUM(od.quantity) AS 'Продано штук',
    SUM(od.quantity * od.retail_price_at_sale) AS 'Загальна виручка',
    SUM(od.quantity * (od.retail_price_at_sale - od.purchase_price_at_sale)) AS 'Згенерований прибуток'
FROM order_details od
JOIN product p ON od.product_id = p.product_id
GROUP BY p.category
ORDER BY `Згенерований прибуток` DESC;

-- Оцінка надійності та обсягів фабрик-постачальників
SELECT 
    s.supplier_id AS 'ID Фабрики',
    s.company_name AS 'Назва виробника',
    s.contact_person AS 'Представник',
    COUNT(DISTINCT od.orders_id) AS 'Оформлено замовлень',
    SUM(od.quantity) AS 'Закуплено одиниць меблів',
    SUM(od.quantity * od.purchase_price_at_sale) AS 'Сума виплат фабриці (грн)'
FROM supplier s
JOIN product p ON s.supplier_id = p.supplier_id
JOIN order_details od ON p.product_id = od.product_id
GROUP BY s.supplier_id, s.company_name, s.contact_person
ORDER BY `Сума виплат фабриці (грн)` DESC;

-- Складання критичного звіту: меблі, запаси яких на складі менше 5 одиниць
SELECT 
    p.product_id AS 'ID Товару',
    p.name AS 'Назва позиції',
    p.category AS 'Категорія',
    s.company_name AS 'Яка фабрика виготовляє',
    p.stock AS 'Залишок на складі (шт)'
FROM product p
JOIN supplier s ON p.supplier_id = s.supplier_id
WHERE p.stock < 5
ORDER BY p.stock ASC;

-- Рейтинг менеджерів за сумою успішно закритих замовлень
SELECT 
    e.employee_id AS 'ID Працівника',
    CONCAT(e.last_name, ' ', e.first_name) AS 'Менеджер',
    e.position AS 'Посада',
    COUNT(o.orders_id) AS 'Опрацьовано замовлень',
    SUM(od.quantity * od.retail_price_at_sale) AS 'Сума закритих продажів (грн)'
FROM employee e
JOIN `orders` o ON e.employee_id = o.employee_id
JOIN order_details od ON o.orders_id = od.orders_id
WHERE o.orders_status = 'Виконано'
GROUP BY e.employee_id, e.last_name, e.first_name, e.position
ORDER BY `Сума закритих продажів (грн)` DESC;

-- Звіт про проблемні замовлення та відкриті скарги у техпідтримку
SELECT 
    s.support_id AS 'ID Скарги',
    CONCAT(c.last_name, ' ', c.first_name) AS 'Покупець',
    s.subject AS 'Тема проблеми',
    s.status AS 'Статус розгляду',
    CONCAT(e.last_name, ' ', e.first_name) AS 'Відповідальний оператор'
FROM support s
JOIN customer c ON s.customer_id = c.customer_id
LEFT JOIN employee e ON s.employee_id = e.employee_id
WHERE s.status = 'Open'
ORDER BY s.submitted_date ASC;

-- Аналіз замовлень за типами доставки у поточному році
SELECT 
    delivery_type AS 'Тип доставки',
    COUNT(orders_id) AS 'Кількість замовлень',
    ROUND(COUNT(orders_id) * 100.0 / (SELECT COUNT(*) FROM orders), 2) AS 'Частка у загальному обсязі (%)'
FROM orders
GROUP BY delivery_type
ORDER BY `Кількість замовлень` DESC;

-- обсяг продажів меблів за місяцями
SELECT 
    DATE_FORMAT(o.orders_date, '%Y-%m') AS 'Місяць',
    COUNT(DISTINCT o.orders_id) AS 'Кількість угод',
    SUM(od.quantity) AS 'Продано предметів (шт)',
    ROUND(SUM(od.quantity * od.retail_price_at_sale), 2) AS 'Загальний обіг (грн)'
FROM orders o
JOIN order_details od ON o.orders_id = od.orders_id
WHERE o.orders_status = 'Виконано'
GROUP BY DATE_FORMAT(o.orders_date, '%Y-%m')
ORDER BY `Місяць` DESC;

-- Розрахунок середнього чека зареєстрованих покупців
SELECT 
    ROUND(AVG(orders_total), 2) AS 'Середній чек магазину "Lite" (грн)'
FROM (
    SELECT 
        o.orders_id,
        SUM(od.quantity * od.retail_price_at_sale) AS orders_total
    FROM orders o
    JOIN order_details od ON o.orders_id = od.orders_id
    WHERE o.orders_status = 'Виконано'
    GROUP BY o.orders_id
) AS subquery;