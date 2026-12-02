use sakila;

-- 1) Find out how many films sakila database contains --
SELECT COUNT(*) AS 'Number_of_films'
FROM film;


-- 2) Identify 10 films with the longest titles, showing each title and its character count --
SELECT title, CHAR_LENGTH(title) AS title_length
FROM film
ORDER BY title_length DESC, title
LIMIT 10;


-- 3) Find the number of films in each rating category --
SELECT rating, COUNT(*)
FROM film 
GROUP BY rating;


-- 4) Identify films that are longer than the average film length --
SELECT title, length AS higher_than_average_length
FROM film
WHERE length > (SELECT AVG(length) FROM film);


-- 5) Find the 10 films with the highest replacement cost --
SELECT title AS films_with_highest_replacement_cost, replacement_cost
FROM film 
ORDER BY replacement_cost DESC
LIMIT 10;


-- 6) List films whose titles contain a word or phrase you choose --
SELECT title
FROM film
WHERE title LIKE '%ALONE%';


-- 7) Find the actors who appeared in the most films --

SELECT a.actor_id, a.first_name, a.last_name, COUNT(fa.film_id) AS film_count
FROM film_actor fa
INNER JOIN actor a ON fa.actor_id = a.actor_id
GROUP BY 1,2,3
ORDER BY film_count DESC
LIMIT 10;


-- 8)  Identify films with the largest casts -- 

SELECT f.film_id, f.title, COUNT(fa.actor_id) AS cast_size
FROM film_actor fa
INNER JOIN film f ON fa.film_id = f.film_id
GROUP BY 1,2
ORDER BY cast_size DESC LIMIT 10;



-- 9) Find actors who have not appeared in any films --

WITH no_film_actor AS 
    (SELECT actor_id, last_name, first_name
    FROM actor
    WHERE NOT EXISTS
        (SELECT 1
        FROM film_actor fa
        WHERE actor.actor_id = fa.actor_id)
        )
SELECT concat(actor_id, ': ', last_name, ' ', first_name) AS result
FROM no_film_actor

UNION ALL

SELECT 'No Related Actor Found'
WHERE NOT EXISTS
    (SELECT 1 
    FROM no_film_actor);


-- 10) Choose an actor and list all their films alphabetically --

SELECT fa.film_id, f.title, a.actor_id, a.first_name, a.last_name
FROM actor a
    INNER JOIN film_actor fa ON fa.actor_id = a.actor_id
    INNER JOIN film f ON f.film_id = fa.film_id
WHERE a.actor_id = 9
ORDER BY f.title;



-- 11) Count the films in each category --

SELECT c.category_id, c.name AS category_name, COUNT(fc.film_id) AS film_count
FROM film_category fc
INNER JOIN category c ON fc.category_id = c.category_id
GROUP BY 1, 2
ORDER BY film_count DESC;



-- 12) Find the most and least common categories --

WITH category_counts AS (
    SELECT
        c.category_id,
        c.name AS category_name,
        COUNT(fc.film_id) AS film_count
    FROM category c
    LEFT JOIN film_category fc
        ON fc.category_id = c.category_id
    GROUP BY c.category_id, c.name
)
SELECT
    category_id,
    category_name,
    film_count
FROM category_counts
WHERE film_count = (SELECT MAX(film_count) FROM category_counts)
   OR film_count = (SELECT MIN(film_count) FROM category_counts);



-- 13) For each category, calculate the average film length --

SELECT data.category_id, c.name AS category_name, data.avg_length
FROM category c
INNER JOIN
    (SELECT fc.category_id, AVG(f.length) AS avg_length
    FROM film_category fc
    INNER JOIN film f ON f.film_id = fc.film_id
    GROUP BY 1
    ) data
ON c.category_id = data.category_id;



-- 14) Identify the longest film in each category --

WITH ranked_films AS (
    SELECT c.category_id, c.name AS category_name, f.film_id, f.title, f.length,
    ROW_NUMBER() OVER (PARTITION BY c.category_id
                       ORDER BY f.length DESC, f.title ASC) as row_num
    FROM film f
        INNER JOIN film_category fc ON f.film_id = fc.film_id
        INNER JOIN category c ON fc.category_id = c.category_id
        )

SELECT category_name, film_id, title, length
FROM ranked_films 
WHERE row_num = 1
ORDER BY category_name;




-- 15) Find the 10-most rented films --

SELECT i.film_id, f.title, COUNT(r.rental_id) AS rental_count
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN film f ON i.film_id = f.film_id
GROUP by 1,2
ORDER by rental_count DESC LIMIT 10;




-- 16) Find the 10 least-rented films that have been rented at least once --

SELECT f.film_id, f.title, COUNT(r.rental_id) AS rental_count
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN film f ON i.film_id = f.film_id
GROUP by 1,2
ORDER by rental_count ASC, f.film_id
LIMIT 10;




-- 17) Compare rental counts by month -- 

SELECT YEAR(rental_date) AS year, MONTHNAME(rental_date) AS month, COUNT(rental_id) AS number_of_rentals
FROM rental 
GROUP BY 1, 2;


-- 18) Find customers with the most rentals --

SELECT c.customer_id, c.first_name, c.last_name, COUNT(rental_id) AS number_of_rentals
FROM rental r
INNER JOIN customer c ON c.customer_id = r.customer_id
GROUP BY 1,2,3
ORDER BY number_of_rentals DESC 
LIMIT 10;


-- 19) Find customers who spent the most --

SELECT c.customer_id, c.last_name, c.first_name, SUM(amount) as payment_amount
FROM customer c
INNER JOIN payment p ON c.customer_id = p.customer_id
GROUP BY 1,2,3
ORDER BY payment_amount DESC
LIMIT 10;



-- 20) Compare average payment amounts across customers --

SELECT c.customer_id, c.last_name, c.first_name, AVG(amount) as payment_amount
FROM customer c
INNER JOIN payment p ON c.customer_id = p.customer_id
GROUP BY 1,2,3
ORDER BY payment_amount DESC;


-- 21) Find the customers who have never rented a film --

WITH never_rented AS
    (SELECT c.customer_id, c.first_name, c.last_name
    FROM customer c
    WHERE NOT EXISTS 
        (SELECT 1
        FROM rental r
        WHERE r.customer_id = c.customer_id)
        )
SELECT CONCAT(customer_id, ': ', last_name, ' ', first_name) AS result
FROM never_rented

UNION ALL

SELECT 'No customers have never rented'
WHERE NOT EXISTS 
    (SELECT 1
    FROM never_rented);



-- 22) Compare customer counts across cities --

SELECT ct.city_id, ct.city, COUNT(customer_id) AS customer_count
FROM customer c 
    INNER JOIN address a ON c.address_id = a.address_id
    INNER JOIN city ct ON a.city_id = ct.city_id
GROUP BY 1,2
ORDER BY customer_count DESC;



-- 23) Compare the number of customers served by each store --

SELECT store_id, COUNT(customer_id) AS customer_count
FROM customer 
GROUP BY store_id;



-- 24) Compare total rental and payment activity across stores --

WITH rentals_by_store AS (
    SELECT s.store_id, COUNT(r.rental_id) AS rental_count
    FROM rental AS r
    JOIN staff AS s ON s.staff_id = r.staff_id
    GROUP BY s.store_id
),
payments_by_store AS (
    SELECT s.store_id, SUM(p.amount) AS payment_amount
    FROM payment AS p
    JOIN staff AS s ON s.staff_id = p.staff_id
    GROUP BY s.store_id
)
SELECT
    st.store_id,
    COALESCE(r.rental_count, 0) AS rental_count,
    COALESCE(p.payment_amount, 0) AS payment_amount
FROM store AS st
    INNER JOIN rentals_by_store AS r ON r.store_id = st.store_id
    INNER JOIN payments_by_store AS p ON p.store_id = st.store_id
ORDER BY st.store_id;



-- 25) Find which staff member handled the most rentals --

SELECT r.staff_id, s.first_name, s.last_name, COUNT(r.rental_id) AS rental_count
FROM rental r
INNER JOIN staff s ON r.staff_id = s.staff_id
GROUP BY 1,2,3
ORDER BY rental_count DESC;



-- 26) Identify the busiest months for each store --

WITH monthly_rentals AS (
    SELECT s.store_id, YEAR(r.rental_date) as year, MONTH(r.rental_date) as month_number, MONTHNAME(r.rental_date) as month, COUNT(*) as rental_count
    FROM rental r
    INNER JOIN staff s ON r.staff_id = s.staff_id
    GROUP BY 1,2,3,4
), 

monthly_rankings AS (
    SELECT *, 
    ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY rental_count DESC) as month_rank
    FROM monthly_rentals
)
SELECT store_id, year, month_number, month, rental_count
FROM monthly_rankings
WHERE month_rank = 1
ORDER BY store_id;


-- 27) Identify the busiest days for each store --


WITH daily_rentals AS (
    SELECT s.store_id, YEAR(r.rental_date) as year, MONTH(r.rental_date) as month_number, MONTHNAME(r.rental_date) as month, DAY(r.rental_date) as day, COUNT(*) as rental_count
    FROM rental r
    INNER JOIN staff s ON r.staff_id = s.staff_id
    GROUP BY s.store_id, YEAR(r.rental_date), MONTH(r.rental_date), MONTHNAME(r.rental_date), DAY(r.rental_date)
), 

daily_rankings AS (
    SELECT *, 
    ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY rental_count DESC) as daily_rank
    FROM daily_rentals
)
SELECT store_id, year, month_number, month, day, rental_count
FROM daily_rankings
WHERE daily_rank = 1
ORDER BY store_id;




-- 28) Compare rental activity across film categories --

SELECT c.category_id, c.name, COUNT(r.rental_id) AS rental_count
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN film_category fc ON i.film_id = fc.film_id
    INNER JOIN category c ON fc.category_id = c.category_id
GROUP BY 1,2
ORDER BY rental_count;



-- 29) Investigate whether film rating is associated with rental frequency --

WITH rating_rental AS 
    (SELECT f.rating, 
    COUNT(r.rental_id) AS rental_count
    FROM film f
        INNER JOIN inventory i ON f.film_id = i.film_id
        INNER JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY 1)

SELECT rating,
    CASE rating
        WHEN 'G' THEN 'General Audiences: All ages may watch'

        WHEN 'PG' THEN 'Parental Guidance Suggested: Some material may not be suitable for young children' 

        WHEN 'PG-13' THEN 'Parents Strongly Cautioned: Some material may be inappropriate for children under 13' 

        WHEN 'R' THEN 'Restricted: Viewers under 17 need an accompanying parent or adult guardian' 

        WHEN 'NC-17' THEN 'Adults Only: No one 17 or younger is admitted'
    END AS description, 
    rental_count
FROM rating_rental;



-- 30) Compare customer spending across cities or countries --

SELECT co.country_id, co.country, SUM(p.amount) AS payment_amount
FROM payment p
    INNER JOIN customer c ON p.customer_id = c.customer_id
    INNER JOIN address a ON c.address_id = a.address_id
    INNER JOIN city ct ON a.city_id = ct.city_id
    INNER JOIN country co ON ct.country_id = co.country_id
GROUP BY 1,2
ORDER BY payment_amount DESC;



-- 31) Find 10 customers whose rental returnal took longer --

SELECT c.customer_id, c.first_name, c.last_name, MAX(DATEDIFF(r.return_date, r.rental_date)) AS max_returnal
FROM rental r
INNER JOIN customer c ON r.customer_id = c.customer_id
WHERE r.return_date IS NOT NULL
GROUP BY  1,2,3
ORDER BY max_returnal DESC 
LIMIT 10;



-- 32) Repeat rentals by customer and film --
-- Find customer–film pairs where the customer rented the same film more than once. --
-- Show the customer’s name, film title, rental count, and most recent rental date. Return the 15 pairs with the highest repeat counts --


SELECT c.customer_id, c.last_name, c.first_name, i.film_id, f.title, COUNT(*) as film_count, MAX(r.rental_date) as recent_rental_date
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN customer c ON r.customer_id = c.customer_id
    INNER JOIN film f ON i.film_id = f.film_id
GROUP BY 1,2,3,4,5
HAVING COUNT(*) > 1
ORDER BY film_count DESC, recent_rental_date DESC
LIMIT 15;



-- 33) Rental performance by category and month --
-- For each film category and rental month, calculate the number of rentals and the total payment amount. --
-- Show only category-month combinations with at least 50 rentals, and sort by rental count --


SELECT c.name AS category_name, YEAR(r.rental_date) AS year, MONTHNAME(r.rental_date) AS month, COUNT(DISTINCT r.rental_id) as rental_count, SUM(p.amount) AS payment_amount
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN film_category fc ON i.film_id = fc.film_id
    INNER JOIN category c ON fc.category_id = c.category_id
    INNER JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 1, 2, 3
HAVING COUNT(DISTINCT r.rental_id) >= 50
ORDER BY rental_count DESC;



-- 34) Customers who rent widely --
-- Find customers who rented films from at least 12 different categories. --
-- Show each customer's name, number of distinct categories, and total rentals --

SELECT cu.customer_id, cu.last_name, cu.first_name, COUNT(DISTINCT fc.category_id) as dcategory_count, COUNT(r.rental_id) AS rental_count
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN film_category fc ON i.film_id = fc.film_id
    INNER JOIN category ca ON ca.category_id = fc.category_id
    INNER JOIN customer cu ON r.customer_id = cu.customer_id
GROUP BY 1,2,3
HAVING COUNT(DISTINCT fc.category_id) >= 12;



-- 35) Store comparison by film rating --
-- For each store and film rating, show the number of rentals and the average payment per rental. --
-- Include only combinations with at least 100 rentals, and compare the results across stores. --


SELECT s.store_id, f.rating, COUNT(DISTINCT r.rental_id) as rental_count, AVG(p.amount) as avg_payment
FROM rental r
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN store s ON i.store_id = s.store_id
    INNER JOIN film f ON i.film_id = f.film_id
    INNER JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 1,2
HAVING COUNT(DISTINCT r.rental_id) >= 100
ORDER BY store_id, rental_count DESC;



-- 36) Late returns by film category --
-- For each category, calculate the average number of days between rental and return, and count rentals returned more than the rental's allowed rental period --
-- Exclude rentals that have not yet been returned. Show the categories with the highest average return time --

SELECT c.category_id, c.name, AVG(DATEDIFF(return_date, rental_date)) AS avg_days_to_return, 
SUM(CASE WHEN DATEDIFF(return_date, rental_date) > f.rental_duration THEN 1 ELSE 0 END) AS spec_rental_count
FROM film f
    INNER JOIN film_category fc ON f.film_id = fc.film_id
    INNER JOIN category c ON fc.category_id = c.category_id
    INNER JOIN inventory i ON i.film_id = f.film_id
    INNER JOIN rental r ON r.inventory_id = i.inventory_id
WHERE r.return_date IS NOT NULL
GROUP BY 1,2
ORDER BY 2 DESC;




-- 37) Category popularity over time --
-- For each category, compare its rental count in each month with the previous month. --
-- Show the category, month, rental count, previous month's count, and percentage change. --
-- Use year and month together, and handle cases where the previous month had no rentals. -- 


WITH grouped_data AS (
    SELECT c.category_id, c.name AS category_name, YEAR(r.rental_date) AS year, MONTH(r.rental_date) AS month, COUNT(r.rental_id) AS rental_count
    FROM rental r 
    INNER JOIN inventory i ON r.inventory_id = i.inventory_id
    INNER JOIN film f ON i.film_id = f.film_id
    INNER JOIN film_category fc ON f.film_id = fc.film_id
    INNER JOIN category c ON fc.category_id = c.category_id
GROUP BY 1, 2, 3, 4
)

SELECT *, LAG(rental_count, 1) OVER (PARTITION BY category_id ORDER BY year, month) AS prev_rental_count,

ROUND((rental_count - LAG(rental_count, 1) OVER (PARTITION BY category_id ORDER BY year, month))
/ LAG(rental_count, 1) OVER (PARTITION BY category_id ORDER BY year, month) * 100, 1) AS prct_change

FROM grouped_data
ORDER BY 1, 2, 3, 4;




-- 38) Customer activity by quarter --
-- For each customer, calculate their rental count and total payments by calendar quarter. --
-- Show the quarter and year, and include only customer-quarters with at least five rentals. --


SELECT c.customer_id, c.last_name, c.first_name, YEAR(r.rental_date) AS year, QUARTER(r.rental_date) AS quarter, 
COUNT(DISTINCT r.rental_id) AS rental_count, 
SUM(p.amount) AS payment_amount
FROM rental r 
    INNER JOIN customer c ON r.customer_id = c.customer_id
    INNER JOIN payment p ON r.rental_id = p.rental_id
GROUP BY 1,2,3,4,5 
HAVING COUNT(DISTINCT r.rental_id) >= 5
ORDER BY year, quarter, c.customer_id;




-- 39) Film rental rank within category --
-- For each category, rank films by their total rental count. --
-- Show the film title, category, rental count, and rank. --
-- Return the top five films per category, including ties. --


WITH ranked_data AS (
    SELECT fc.category_id, c.name AS category_name, f.film_id, f.title, COUNT(r.rental_id) AS rental_count,
    RANK() OVER (PARTITION BY fc.category_id ORDER BY COUNT(r.rental_id) DESC) AS ranking
    FROM rental r
        INNER JOIN inventory i ON r.inventory_id = i.inventory_id
        INNER JOIN film f ON i.film_id = f.film_id
        INNER JOIN film_category fc ON f.film_id = fc.film_id
        INNER JOIN category c ON fc.category_id = c.category_id
    GROUP BY 1,2,3,4)

SELECT *
FROM ranked_data
WHERE ranking <=5;




-- 40) Rental gaps by customer --
-- For each customer with at least five rentals, find the longest number of days between two consecutive rentals. --
-- Show the customer, the two rental dates, and the gap in days. --

WITH rental_gaps AS (
    SELECT c.customer_id, c.last_name, c.first_name, r.rental_date,

    LAG(r.rental_date) OVER (PARTITION BY c.customer_id ORDER BY r.rental_date) AS prev_rental_date,

    DATEDIFF(r.rental_date, LAG(r.rental_date) OVER (PARTITION BY c.customer_id ORDER BY r.rental_date)) AS date_diff,

    COUNT(*) OVER (PARTITION BY c.customer_id) AS rental_count

    FROM rental r 
    INNER JOIN customer c ON r.customer_id = c.customer_id
),

ranked_gaps AS (
SELECT *, RANK() OVER (PARTITION BY customer_id ORDER BY date_diff DESC) as gap_rank
FROM rental_gaps
WHERE prev_rental_date IS NOT NULL 
    AND rental_count >=5
)

SELECT customer_id, last_name, first_name, rental_date, prev_rental_date, date_diff
FROM ranked_gaps
WHERE gap_rank = 1
ORDER BY date_diff DESC;



-- 41) Staff monthly performance --
-- For each staff member and month, calculate the number of rentals handled and total payments collected. --
-- Compare each month's rental count with that staff member's previous active month. --


WITH grouped_data AS (
    SELECT s.staff_id, s.last_name, s.first_name, YEAR(r.rental_date) AS year, MONTH(r.rental_date) AS month, 
    COUNT(DISTINCT r.rental_id) AS rental_count, SUM(p.amount) AS payment_amount 
    FROM staff s 
        INNER JOIN rental r ON s.staff_id = r.staff_id
        INNER JOIN payment p ON r.rental_id = p.rental_id
    GROUP BY 1,2,3,4,5
)

SELECT *,
LAG(year) OVER (PARTITION BY staff_id ORDER BY year) AS prev_year,
LAG(month) OVER (PARTITION BY staff_id ORDER BY year, month) AS prev_month,
LAG(rental_count) OVER (PARTITION BY staff_id ORDER BY year, month) AS prev_rental_count
FROM grouped_data;




