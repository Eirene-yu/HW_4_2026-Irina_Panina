--------------------- SQL и получение данных ---------------------
-- 1. Вывести список всех клиентов (customer)
SELECT first_name AS Имя, last_name AS Фамилия 
FROM customer;

-- 2. Вывести список имен и фамилий клиентов с именем Carolyn
SELECT first_name AS Имя, last_name AS Фамилия 
FROM customer
WHERE first_name = 'Carolyn';

-- 3. Вывести полные имена клиентов (имя + фамилия), имя или фамилия которых содержит “ary” (например: Mary, Geary), в одной колонке
SELECT concat(first_name, ' ', last_name) AS ФИО 
FROM customer
WHERE (last_name like '%ary%') or (first_name like '%ary%');

-- 4. Вывести 20 самых крупных транзакций (payment)
SELECT * 
FROM payment
ORDER BY amount DESC
LIMIT 20;

-- 5. Вывести адреса всех магазинов (подзапрос)
SELECT address
FROM address
WHERE address_id IN (SELECT address_id FROM store);

-- 6. Вывести число, месяц и день недели в числовом эквиваленте (Понедельник - 1, Вторник - 2 ..) для каждой оплаты
SELECT 
    payment_id, 
    DATE_PART('day', payment_date) AS day, 
    DATE_PART('month', payment_date) AS month,
    DATE_PART('isodow', payment_date) AS weekday
FROM payment;

-- 7. Вывести кто (customer_id), когда (rental_date) (привести к типу date) и у кого   (staff_id) брал диски в аренду в Июне 2005 года
SELECT 
    customer_id,
    DATE(rental_date),
    staff_id
FROM rental r 
WHERE 
    DATE_TRUNC('month', r.rental_date) = '2005-06-01'::date;

-- 8. Вывести название, описание и длительность фильмов (film), выпущенных после 2000 года. 
-- Включить только фильмы длительностью в интервале от 60 до 120 минут (включительно). 
-- Показать первые 20 фильмов по длительности (самые длинные).
WITH films_2000_plus AS (
    SELECT 
        title AS Название,
        description AS Описание,
        length AS Длительность
    FROM film
    WHERE 
        release_year >= 2000
        AND length BETWEEN 60 AND 120
)
SELECT *
FROM films_2000_plus
ORDER BY Длительность DESC
LIMIT 20;

-- 9. Найти все платежи (payment), совершенные в апреле 2007 года, чья стоимость не превышает 4 долларов. 
-- Показать идентификатор, дату (без времени) и стоимость платежа. Платежи отобразить в порядке убывания стоимости. 
-- При совпадении стоимости, отдать предпочтение более раннему платежу
SELECT 
    payment_id, 
    payment_date::date, 
    amount 
FROM payment 
WHERE 
    TO_CHAR(payment_date, 'YYYY-MM') = '2007-04' AND amount <= 4 
ORDER BY 
    amount DESC, 
    payment_date ASC;

-- 10.	Показать имена, фамилии и идентификаторы всех клиентов с именами “Jack”, “Bob”, или “Sara”, чья фамилия содержит букву “p”. 
-- Переименовать колонку с именем в “Имя”, с идентификатором в “Идентификатор”, с фамилией в “Фамилия”. 
-- Клиентов отобразить в порядке возрастания их идентификатора.
SELECT 
    first_name AS Имя, 
    last_name AS Фамилия, 
    customer_id AS Идентификатор
FROM customer 
WHERE 
    first_name IN ('Jack', 'Bob', 'Sara')
    AND last_name ILIKE '%p%'
ORDER BY customer_id ASC;

-- 11. *Создать таблицу студентов с полями: имя, фамилия, возраст, дата рождения и адрес. 
-- Все поля закрыты от внесения пустых данных. 
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    age INT NOT NULL,
    birth_date DATE NOT NULL,
    address TEXT NOT NULL
);

-- Внести в таблицу 1 студента с id > 50. 
INSERT INTO students (student_id, first_name, last_name, age, birth_date, address) 
VALUES (51, 'Petr', 'Petrov', 21, '2005-09-27', 'street New');

-- Посмотреть текущие записи таблицы. 
SELECT *
FROM students;

-- Внести несколько записей 1 запросом, используя автоинкремент id. 
INSERT INTO students (first_name, last_name, age, birth_date, address)
VALUES 
    ('Olivia', 'Efremova', 24, '2002-04-12', '567 Elovas'),
    ('Alexander', 'Smirnov', 23, '2003-08-22', '890 Popova'),
    ('Diana', 'Denisova', 21, '2005-02-28', '432 Novosibirsky');

-- Посмотреть текущие записи таблицы. 
SELECT *
FROM students;

-- Удалить 1 студента на выбор. 
DELETE FROM students 
WHERE student_id = 2;

-- Вывести полный список студентов. 
SELECT *
FROM students;

-- Удалить таблицу. 
DROP TABLE students;

-- Вывести результат запроса на выборку из таблицы студентов.
SELECT *
FROM students;


--------------------- JOIN и агрегатные функции ---------------------
-- 12. Вывести количество уникальных имен клиентов
SELECT 
    COUNT(DISTINCT c.first_name) AS count_unique_names
FROM customer c;

-- 13. Вывести 5 самых частых сумм оплаты, их даты, количество и сумму платежей одинакового номинала
SELECT
    amount AS "Сумма платежа",
    ARRAY_AGG(DISTINCT payment_date::date ORDER BY payment_date::date) AS "Все даты",
    MIN(payment_date::date) AS "Первая дата",
    MAX(payment_date::date) AS "Последняя дата",
    COUNT(DISTINCT payment_date::date) AS "Количество дней",
    COUNT(*) AS "Всего платежей",
    SUM(amount) AS "Общая сумма"
FROM payment
GROUP BY amount
ORDER BY "Всего платежей" DESC, amount DESC
LIMIT 5;

-- 14. Вывести число ячеек в инвентаре каждого магазина
SELECT 
    store_id, 
    COUNT(inventory_id) AS inventory_items
FROM inventory 
GROUP BY store_id
ORDER BY store_id;

-- 15. Вывести адреса всех магазинов (JOIN)
SELECT 
    s.address_id, 
    a.address 
FROM address a 
JOIN store s ON s.address_id = a.address_id
ORDER BY s.address_id;

-- 16. Вывести полные имена всех клиентов и сотрудников в одну колонку
SELECT 
    CONCAT(first_name, ' ', last_name) AS full_name
FROM customer

UNION ALL

SELECT 
    CONCAT(first_name, ' ', last_name) AS full_name
FROM staff
ORDER BY full_name;


-- 17.Вывести имена клиентов, которые не совпадают с именами сотрудников (except)
SELECT first_name FROM customer
EXCEPT
SELECT first_name FROM staff
ORDER BY first_name;

-- 18. Вывести кто (customer_id), когда (rental_date) (привести к типу date) и у кого (staff_id) брал диски в аренду в Июне 2005 года
SELECT 
    r.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    r.rental_date::date AS rental_date,
    r.staff_id,
    s.first_name || ' ' || s.last_name AS staff_name,
    s.email AS staff_email
FROM rental r
INNER JOIN customer c ON r.customer_id = c.customer_id
INNER JOIN staff s ON r.staff_id = s.staff_id
WHERE DATE_TRUNC('month', r.rental_date) = '2005-06-01'::date
ORDER BY r.rental_date, r.customer_id;

-- 19.	Вывести id всех клиентов, которые имеют 40+ оплат. Посчитать средний
-- размер транзакции для всех клиентов и округлить до 2 знаков, вывести в отдельный столбец
SELECT 
    customer_id, 
    ROUND(AVG(amount), 2) AS avg_transaction
FROM payment 
GROUP BY customer_id 
HAVING COUNT(*) >= 40 
ORDER BY avg_transaction DESC;

-- 20.	Вывести id, полное имя актера и посчитать в скольких фильмах снялся. 
-- (Подсказка: подумать по какому полю сгруппировать: по имени или по id). 
SELECT 
    a.actor_id,
    a.first_name || ' ' || a.last_name AS full_name,
    COUNT(fa.film_id) AS films_count
FROM actor a
LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name
ORDER BY films_count DESC, full_name;

-- Выяснить, какой актер снялся в бОльшем количестве фильмов
WITH actor_film_counts AS (
    SELECT 
	    a.actor_id,
	    a.first_name || ' ' || a.last_name AS full_name,
	    COUNT(fa.film_id) AS films_count
	FROM actor a
	LEFT JOIN film_actor fa ON a.actor_id = fa.actor_id
	GROUP BY a.actor_id, a.first_name, a.last_name
	ORDER BY films_count DESC, full_name
)
SELECT 
    actor_id,
    full_name,
    films_count
FROM actor_film_counts
LIMIT 1;

-- 21.	Посчитать выручку в каждом месяце работы проката. 
-- Месяц должен рассчитываться по rental_date, а не по payment_date. 
-- Округлить выручку до одного знака после запятой. Отсортировать строки в хронологическом порядке. 
-- ( Подсказка: есть месяц проката, где выручки не было (нет данных о платежах) – он должен присутствовать в отчете)
WITH rental_dates AS (
    SELECT 
        rental_id, 
        DATE_TRUNC('month', rental_date) AS month_start
    FROM rental
)
SELECT 
    TO_CHAR(rd.month_start, 'YYYY-MM') AS month,
    ROUND(COALESCE(SUM(p.amount), 0), 1) AS total_revenue
FROM rental_dates rd
LEFT JOIN payment p ON p.rental_id = rd.rental_id
GROUP BY rd.month_start
ORDER BY rd.month_start;

-- 22.	Найти средний платеж по каждому жанру фильма. 
-- Отобразить только те жанры, к которым относится более 60 различных фильмов. 
-- Округлить средний платеж до двух знаков после запятой. 
-- Дать названия столбцам. Отобразить жанры в порядке убывания среднего платежа
WITH categories_with_many_films AS (
    SELECT category_id
    FROM film_category
    GROUP BY category_id
    HAVING COUNT(DISTINCT film_id) > 60  -- Учитываем только различные фильмы
),
category_films AS (
    SELECT 
        fc.film_id, 
        fc.category_id, 
        c.name AS category_name
    FROM film_category fc
    INNER JOIN category c ON c.category_id = fc.category_id
    WHERE fc.category_id IN (SELECT category_id FROM categories_with_many_films)
)
SELECT 
    cf.category_id AS "ID категории",
    cf.category_name AS "Название жанра",
    ROUND(AVG(f.rental_rate), 2) AS "Средний платеж",
    COUNT(DISTINCT cf.film_id) AS "Количество фильмов"
FROM category_films cf
INNER JOIN film f ON f.film_id = cf.film_id
GROUP BY cf.category_id, cf.category_name
ORDER BY "Средний платеж" DESC;

-- 23. Какие фильмы чаще всего берут напрокат по субботам? 
-- Показать названия первых 5 по популярности фильмов. 
-- Если у фильмов одинаковая популярность, отдать предпочтение первому по алфавиту.
SELECT 
    f.title AS film_title,
    COUNT(*) AS rental_count
FROM rental r
INNER JOIN inventory i ON r.inventory_id = i.inventory_id
INNER JOIN film f ON i.film_id = f.film_id
WHERE EXTRACT(DOW FROM r.rental_date) = 6
GROUP BY f.title
ORDER BY rental_count DESC, f.title ASC
LIMIT 5;


--------------------- Оконные функции, простые запросы, накопление --------------------- 
-- 24.	Вывести сумму, дату и день недели для каждой оплаты (текстом)
SELECT 
    p.amount AS "Сумма",
    TO_CHAR(p.payment_date, 'DD.MM.YYYY') AS "Дата",
    TO_CHAR(p.payment_date, 'Day') AS "День недели"
FROM payment p 
ORDER BY p.payment_date;


-- 25.	Распределить фильмы в три категории по длительности: "Короткие": менее 70 мин, Средние": 70 (вкл) - 130 (не вкл), 
-- "Длинные": больше или равно 130 мин. Рассчитать количество прокатов и количество фильмов в каждой такой категории. 
-- Если прокатов у фильма не было, не включать его в расчеты количества фильмов в категории (подумать над типом джоина). 
-- (Подсказка: количество фильмов и количество прокатов не будут одинаковыми, ведь фильм берут на прокат много раз). 
SELECT 
    CASE 
        WHEN f.length < 70 THEN 'Короткие (<70)'
        WHEN f.length >= 70 AND f.length < 130 THEN 'Средние (70-129)'
        WHEN f.length >= 130 THEN 'Длинные (≥130)'
    END AS category,
    COUNT(DISTINCT f.film_id) AS films_count,
    COUNT(r.rental_id) AS rentals_count
FROM film f
INNER JOIN inventory i ON f.film_id = i.film_id
INNER JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY category
ORDER BY MIN(f.length);

-- Для последующих запросов создадим таблицу с выручкой по неделям:
CREATE TABLE weekly_revenue AS
SELECT
    EXTRACT(YEAR FROM r.rental_date) AS r_year,
    EXTRACT(WEEK FROM r.rental_date) AS r_week,
    SUM(p.amount) AS revenue
FROM rental r
LEFT JOIN payment p ON p.rental_id = r.rental_id
group by 1, 2
ORDER BY 1, 2;

-- Проверяем созданную таблицу
SELECT * FROM weekly_revenue;

-- 26. Рассчитать накопленную сумму недельной выручки бизнеса. 
-- Вывести всю таблицу weekly_revenue с дополнительным столбцом с накопленной суммой. 
-- Округлить накопленную выручку до целого числа
SELECT 
    r_year AS "Год",
    r_week AS "Неделя",
    COALESCE(ROUND(revenue, 2), 0) AS "Выручка за неделю",
    ROUND(COALESCE(SUM(revenue) OVER (ORDER BY r_year, r_week), 0), 0) AS "Накопленная выручка"
FROM weekly_revenue
ORDER BY r_year, r_week;

-- 27. Рассчитать скользящую среднюю недельной выручки бизнеса. 
-- Использовать неделю до, текущую неделю, и неделю после для расчета среднего значения. 
-- Вывести всю таблицу weekly_revenue с дополнительными столбцами с накопленной суммой и скользящей средней. 
-- Округлить скользящую среднюю до целого числа
SELECT 
    r_year AS "Год",
    r_week AS "Неделя",
    COALESCE(ROUND(revenue, 2), 0) AS "Выручка за неделю",
    ROUND(SUM(COALESCE(revenue, 0)) OVER (ORDER BY r_year, r_week), 0) AS "Накопленная выручка",
    ROUND(AVG(COALESCE(revenue, 0)) OVER (ORDER BY r_year, r_week 
          ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING), 0) AS "Скользящая средняя"
FROM weekly_revenue
ORDER BY r_year, r_week;


-- 	28. Посчитать прирост недельной выручки бизнеса в %.
-- 	Прирост в % =((Текущаявыручка – Предшествующая выручка))/(Предшествующая выручка)  * 100%
-- 	Вывести всю таблицу weekly_revenue с дополнительными столбцами с накопленной суммой, скользящей средней и приростом. 
-- 	Округлить прирост в процентах до 2 знаков после запятой
SELECT 
    r_year AS "Год",
    r_week AS "Неделя",
    COALESCE(ROUND(revenue, 2), 0) AS "Выручка за неделю",
    ROUND(SUM(COALESCE(revenue, 0)) OVER (ORDER BY r_year, r_week), 0) AS "Накопленная выручка",
    ROUND(AVG(COALESCE(revenue, 0)) OVER (ORDER BY r_year, r_week 
          ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING), 0) AS "Скользящая средняя (3 недели)",
    ROUND(
        (COALESCE(revenue, 0) - LAG(COALESCE(revenue, 0), 1) OVER (ORDER BY r_year, r_week)) 
        / NULLIF(LAG(COALESCE(revenue, 0), 1) OVER (ORDER BY r_year, r_week), 0) * 100, 
        2
    ) AS "Прирост (%)"
FROM weekly_revenue
ORDER BY r_year, r_week;