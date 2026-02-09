-- successful realizations
SELECT
	*
FROM booking b 
WHERE b.status = 'done';
	
	
SELECT
    'case done' AS slucaj,
    DATE_FORMAT(b.trip_date, '%Y-%m') AS trip_ym,
    COUNT(*) AS cancellations
FROM booking b 
WHERE b.status = 'done'
GROUP BY trip_ym, slucaj
ORDER BY trip_ym ASC;	
	

	
	
	
-- booking date
SELECT
	'case done' AS slucaj,
	MONTH(b.date_created) AS date,
	COUNT(*)
FROM booking b 
WHERE b.status = 'done'
GROUP BY MONTH(b.date_created), slucaj
ORDER BY date ASC;


-- trip date
SELECT
	'case done' AS slucaj,
	MONTH(b.trip_date) AS date,
	COUNT(*)
FROM booking b 
WHERE b.status = 'done'
GROUP BY MONTH(b.trip_date), slucaj
ORDER BY date ASC;

	
-- instantly booked
SELECT
	'case done' AS slucaj,
	SUM(b.instantly_booked),
	COUNT(*),
	SUM(b.instantly_booked)/COUNT(*)
FROM booking b 
WHERE b.status = 'done';
	
	
-- provera u cenama
SELECT
    'case done' AS slucaj,
    CASE
        WHEN b.commission < 100 THEN '0-99'
        WHEN b.commission < 200 THEN '100-199'
        WHEN b.commission < 400 THEN '200-399'
        WHEN b.commission < 700 THEN '400-699'
        WHEN b.commission < 1000 THEN '700-999'
        WHEN b.commission < 1500 THEN '1000-1499'
        ELSE '1500+'
    END AS commission_bucket,
    COUNT(*) AS bookings
FROM booking b
WHERE b.status = 'done'
GROUP BY commission_bucket
ORDER BY MIN(b.commission);

	

	
-- bookiranje i dan pecanja
SELECT
    'case done' AS slucaj,
    'trip/booking' AS date,
    CASE
        WHEN DATEDIFF(b.trip_date, b.date_created) BETWEEN 0 AND 3 THEN '0-3 days'
        WHEN DATEDIFF(b.trip_date, b.date_created) BETWEEN 4 AND 7 THEN '4-7 days'
        WHEN DATEDIFF(b.trip_date, b.date_created) BETWEEN 8 AND 14 THEN '8-14 days'
        WHEN DATEDIFF(b.trip_date, b.date_created) BETWEEN 15 AND 30 THEN '15-30 days'
        WHEN DATEDIFF(b.trip_date, b.date_created) BETWEEN 31 AND 100 THEN '31-100 days'
        ELSE '100+ days'
    END AS lead_time_bucket,
    COUNT(*) AS cancellations
FROM booking b
WHERE b.status = 'done'
GROUP BY lead_time_bucket
ORDER BY MIN(DATEDIFF(b.trip_date, b.date_created));





-- provera u ljudima
SELECT
    'case done' AS slucaj,
    CASE
        WHEN b.person_count = 1 THEN '1 (solo)'
        WHEN b.person_count = 2 THEN '2 (pair)'
        WHEN b.person_count BETWEEN 3 AND 4 THEN '3-4 small group'
        WHEN b.person_count BETWEEN 5 AND 7 THEN '5-7 medium group'
        WHEN b.person_count BETWEEN 8 AND 12 THEN '8-12 large group'
        WHEN b.person_count BETWEEN 13 AND 25 THEN '13-25 very large'
        ELSE '25+ extreme'
    END AS person_bucket,
    COUNT(*) AS bookings
FROM booking b
WHERE b.status = 'done'
GROUP BY person_bucket
ORDER BY MIN(b.person_count);


	
	
	
-- provera u deci, nema nepravilnosti ni ovde
SELECT
    'case done' AS slucaj,
    CASE
        WHEN b.children_count = 0 THEN '0 (no children)'
        WHEN b.children_count = 1 THEN '1 child'
        WHEN b.children_count = 2 THEN '2 children'
        WHEN b.children_count BETWEEN 3 AND 4 THEN '3-4 children'
        WHEN b.children_count BETWEEN 5 AND 7 THEN '5-7 children'
        ELSE '8+ children'
    END AS children_bucket,
    COUNT(*) AS bookings
FROM booking b
WHERE b.status = 'done'
GROUP BY children_bucket
ORDER BY MIN(b.children_count);



-- provera ocena equipment za case 1
SELECT
    'case done' AS slucaj,
    'per case' AS sample,
    'equipment' AS type,
    CASE
        WHEN t.avg_rating < 1.5 THEN '1.0–1.5'
        WHEN t.avg_rating < 2.5 THEN '1.5–2.5'
        WHEN t.avg_rating < 3.5 THEN '2.5–3.5'
        WHEN t.avg_rating < 4.5 THEN '3.5–4.5'
        ELSE '4.5–5.0'
    END AS rating_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.rating_equipment) AS avg_rating
    FROM booking b
    JOIN review r 
        ON b.id = r.booking_id 
    WHERE b.status = 'done'
    GROUP BY r.charter_id
) t
GROUP BY rating_bucket
ORDER BY MIN(t.avg_rating);



-- provera ocena equipment overall
SELECT
    'case done' AS slucaj,
    'overall' AS sample,
    'equipment' AS type,
    CASE
        WHEN t.avg_rating < 1.5 THEN '1.0–1.5'
        WHEN t.avg_rating < 2.5 THEN '1.5–2.5'
        WHEN t.avg_rating < 3.5 THEN '2.5–3.5'
        WHEN t.avg_rating < 4.5 THEN '3.5–4.5'
        ELSE '4.5–5.0'
    END AS rating_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.rating_equipment) AS avg_rating
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT b.charter_id
        FROM booking b
        WHERE b.status = 'done'
    )
    GROUP BY r.charter_id
) t
GROUP BY rating_bucket
ORDER BY MIN(t.avg_rating);



-- provera ocena captain case 1
SELECT
	'case done' AS slucaj,
	'per case' AS sample,
	'captain' AS type,
    CASE
        WHEN br.avg_rating < 1.5 THEN '1.0–1.5'
        WHEN br.avg_rating < 2.5 THEN '1.5–2.5'
        WHEN br.avg_rating < 3.5 THEN '2.5–3.5'
        WHEN br.avg_rating < 4.5 THEN '3.5–4.5'
        ELSE '4.5–5.0'
    END AS rating_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.rating_captain) AS avg_rating
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT b.charter_id
        FROM booking b
        WHERE b.status = 'done'
    )
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);


-- provera ocena captain overall
SELECT
	'case done' AS slucaj,
	'overall' AS sample,
	'captain' AS type,
    CASE
        WHEN br.avg_rating < 1.5 THEN '1.0–1.5'
        WHEN br.avg_rating < 2.5 THEN '1.5–2.5'
        WHEN br.avg_rating < 3.5 THEN '2.5–3.5'
        WHEN br.avg_rating < 4.5 THEN '3.5–4.5'
        ELSE '4.5–5.0'
    END AS rating_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.rating_equipment) AS avg_rating
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT b.charter_id
        FROM booking b
        WHERE b.status = 'done'
    )
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);




-- provera ocena overall case 1
SELECT
	'case done' AS slucaj,
	'per case' AS sample,
	'overall' AS type,
    CASE
        WHEN br.avg_rating < 1.5 THEN '1.0–1.5'
        WHEN br.avg_rating < 2.5 THEN '1.5–2.5'
        WHEN br.avg_rating < 3.5 THEN '2.5–3.5'
        WHEN br.avg_rating < 4.5 THEN '3.5–4.5'
        ELSE '4.5–5.0'
    END AS rating_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.rating_overall ) AS avg_rating
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT b.charter_id
        FROM booking b
        WHERE b.status = 'done'
    )
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);


-- provera ocena overall overall
SELECT
    'case done' AS slucaj,
    'overall' AS sample,
    'overall' AS type,
    CASE
        WHEN t.avg_rating < 1.5 THEN '1.0–1.5'
        WHEN t.avg_rating < 2.5 THEN '1.5–2.5'
        WHEN t.avg_rating < 3.5 THEN '2.5–3.5'
        WHEN t.avg_rating < 4.5 THEN '3.5–4.5'
        ELSE '4.5–5.0'
    END AS rating_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.rating_overall) AS avg_rating
    FROM review r
    JOIN booking b 
        ON r.booking_id = b.id
    WHERE b.status = 'done'
    GROUP BY r.charter_id
) t
GROUP BY rating_bucket
ORDER BY MIN(t.avg_rating);
	
	
	

	
-- acounts created
SELECT
    'case done' AS slucaj,
    CASE
        WHEN cp.date_created < '2020-01-01' THEN 'before 2020'
        WHEN cp.date_created < '2022-01-01' THEN '2020–2021'
        WHEN cp.date_created < '2024-01-01' THEN '2022–2023'
        WHEN cp.date_created < '2026-01-01' THEN '2024–2025'
        ELSE '2026+'
    END AS account_bucket,
    COUNT(DISTINCT cp.user_id) AS users
FROM booking b
JOIN customer_profile cp
    ON b.user_id = cp.user_id
WHERE b.status = 'done'
GROUP BY account_bucket
ORDER BY MIN(cp.date_created);

	

-- boats with recomendation rates case 1
SELECT
    'case done' AS slucaj,
    'per case' AS sample,
    CASE
        WHEN t.recommend_rate = 0 THEN '0%'
        WHEN t.recommend_rate <= 0.25 THEN '0–25%'
        WHEN t.recommend_rate <= 0.50 THEN '25–50%'
        WHEN t.recommend_rate <= 0.75 THEN '50–75%'
        ELSE '75%+'
    END AS rate_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        b.charter_id,
        AVG(r.recommends) AS recommend_rate
    FROM booking b 
    JOIN review r 
        ON b.id = r.booking_id 
    WHERE b.status = 'done'
    GROUP BY b.charter_id
) t
GROUP BY rate_bucket
ORDER BY MIN(t.recommend_rate);



-- boats with recomendation rates overall
SELECT
    'case done' AS slucaj,
    'overall' AS sample,
    CASE
        WHEN br.recommend_rate = 0 THEN '0%'
        WHEN br.recommend_rate > 0 AND br.recommend_rate <= 0.25 THEN '0–25%'
        WHEN br.recommend_rate > 0.25 AND br.recommend_rate <= 0.50 THEN '25–50%'
        WHEN br.recommend_rate > 0.50 AND br.recommend_rate <= 0.75 THEN '50–75%'
        ELSE '75%+'
    END AS rate_bucket,
    COUNT(*) AS boats
FROM (
    SELECT
        r.charter_id,
        AVG(r.recommends) AS recommend_rate
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT r2.charter_id
        FROM booking b 
        JOIN review r2 ON b.id = r2.booking_id
        WHERE b.status = 'done'
    )
    GROUP BY r.charter_id
) br
GROUP BY rate_bucket
ORDER BY MIN(br.recommend_rate);



	
-- provera u trajanju puta
SELECT
	'case done' AS slucaj,
	b.days ,
	COUNT(*)
FROM booking b 
WHERE b.status = 'done'
GROUP BY b.days 
ORDER BY COUNT(*) DESC


	
	



-- provera brodova





-- tip broda
SELECT
	'case done' AS slucaj,
    c.boat_type, 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.boat_type
    FROM booking b
    JOIN charter c ON c.id = b.charter_id
    WHERE b.status = 'done'
) c
GROUP BY c.boat_type;


-- capacity
SELECT
	'case done' AS slucaj,
  CASE
    WHEN d.capacity BETWEEN 1 AND 2 THEN '1-2 very small'
    WHEN d.capacity BETWEEN 3 AND 4 THEN '3-4 small'
    WHEN d.capacity BETWEEN 5 AND 6 THEN '5-6 standard'
    WHEN d.capacity BETWEEN 7 AND 9 THEN '7-9 medium'
    WHEN d.capacity BETWEEN 10 AND 12 THEN '10-12 large'
    WHEN d.capacity BETWEEN 13 AND 16 THEN '13-16 very large'
    ELSE '17+ extra large'
  END AS capacity_bucket,
  COUNT(*) AS unique_charters
FROM (
    SELECT DISTINCT c.id, c.capacity
    FROM booking b 
    JOIN charter c ON c.id = b.charter_id 
    WHERE b.status = 'done'
) d
GROUP BY capacity_bucket
ORDER BY MIN(d.capacity);





-- prsluci
SELECT
	'case done' AS slucaj,
    c.life_jackets, 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.life_jackets
    FROM booking b
    JOIN charter c ON c.id = b.charter_id
    WHERE b.status = 'done'
) c
GROUP BY c.life_jackets;





-- provera cancelation
SELECT
	'case done' AS slucaj,
    c.cancellation, 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.cancellation 
    FROM booking b
    JOIN charter c ON c.id = b.charter_id
    WHERE b.status = 'done'
) c
GROUP BY c.cancellation;


-- provera pickup
SELECT 
	'case done' AS slucaj,
    c.pickup , 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.pickup  
    FROM booking b
    JOIN charter c ON c.id = b.charter_id
    WHERE b.status = 'done'
) c
GROUP BY c.pickup;







-- provera lokacije
SELECT
	'case done' AS slucaj,
    c.country,
    c.state,
    c.location,
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.country, c.state, c.location 
    FROM booking b
    JOIN charter c ON c.id = b.charter_id
    WHERE b.status = 'done'
) c
GROUP BY c.country, c.state, c.location
ORDER BY COUNT(*) DESC
LIMIT 100;






  
  
-- provera paketa shared
SELECT
	'case done' AS slucaj,
    p.shared,
    COUNT(*)
FROM booking b 
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE b.status = 'done'
GROUP BY p.shared


-- provera paketa seasonal
SELECT
	'case done' AS slucaj,
    p.seasonal,
    COUNT(*)
FROM booking b 
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE b.status = 'done'
GROUP BY p.seasonal


-- provera paketa duration
SELECT
	'case done' AS slucaj,
    p.duration_category,
    COUNT(*)
FROM booking b 
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE b.status = 'done'
GROUP BY p.duration_category



-- provera paketa departure
SELECT
	'case done' AS slucaj,
    p.departure_time_category,
    COUNT(*)
FROM booking b 
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE b.status = 'done'
GROUP BY p.departure_time_category  

