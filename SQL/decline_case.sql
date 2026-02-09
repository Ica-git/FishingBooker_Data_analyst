-- decline case
SELECT
	*
FROM decline_booking_request dbr  
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL;
	


-- trip date
SELECT
    'case 4' AS slucaj,
    DATE_FORMAT(b.trip_date, '%Y-%m') AS trip_ym,
    COUNT(*) AS cancellations
FROM decline_booking_request dbr  
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY trip_ym, slucaj
ORDER BY trip_ym ASC;	
	

	
	
-- booking date
SELECT
	'case 4' AS slucaj,
	MONTH(b.date_created) AS date,
	COUNT(*)
FROM decline_booking_request dbr 
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY slucaj, MONTH(b.date_created)
ORDER BY date ASC;


-- trip date
SELECT
	'case 4' AS slucaj,
	MONTH(b.trip_date) AS date,
	COUNT(*)
FROM decline_booking_request dbr 
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY MONTH(b.trip_date), slucaj
ORDER BY date ASC;



-- cancel date
SELECT
	'case 4' AS slucaj,
	MONTH(dbr.date_created) AS date,
	COUNT(*)
FROM decline_booking_request dbr 
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY MONTH(dbr.date_created )
ORDER BY date ASC;



	
-- instantly booked
SELECT
	'case 4' AS slucaj,
	SUM(b.instantly_booked),
	COUNT(*),
	SUM(b.instantly_booked)/COUNT(*)
FROM decline_booking_request dbr 
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
	
	
-- provera u cenama
SELECT
	'case 4' AS slucaj,
  CASE
    WHEN d.commission < 100 THEN '0-99'
    WHEN d.commission < 200 THEN '100-199'
    WHEN d.commission < 400 THEN '200-399'
    WHEN d.commission < 700 THEN '400-699'
    WHEN d.commission < 1000 THEN '700-999'
    WHEN d.commission < 1500 THEN '1000-1499'
    ELSE '1000+'
  END AS commission_bucket,
  COUNT(*) AS cancellations
FROM (
    SELECT
        b.commission
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) d
GROUP BY commission_bucket
ORDER BY MIN(d.commission);

	

	
-- bookiranje i dan pecanja
SELECT
	'case 4' AS slucaj,
	'trip/booking' AS date,
  CASE
    WHEN d.date_diff_1 BETWEEN 0 AND 3 THEN '0-3 days'
    WHEN d.date_diff_1 BETWEEN 4 AND 7 THEN '4-7 days'
    WHEN d.date_diff_1 BETWEEN 8 AND 14 THEN '8-14 days'
    WHEN d.date_diff_1 BETWEEN 15 AND 30 THEN '15-30 days'
    WHEN d.date_diff_1 BETWEEN 31 AND 100 THEN '31-100 days'
    ELSE '100+ days'
  END AS lead_time_bucket,
  COUNT(*) AS cancellations
FROM (
    SELECT
        b.date_created,
        b.trip_date,
        DATEDIFF(b.trip_date, b.date_created) AS date_diff_1
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) d
GROUP BY lead_time_bucket, slucaj 
ORDER BY 
  MIN(d.date_diff_1);



-- dan pecanja i otkazivanja
SELECT
	'case 4' AS slucaj,
	'trip/canceled' AS date,
  CASE
    WHEN d.date_diff_2 BETWEEN 0 AND 3 THEN '0-3 days'
    WHEN d.date_diff_2 BETWEEN 4 AND 7 THEN '4-7 days'
    WHEN d.date_diff_2 BETWEEN 8 AND 14 THEN '8-14 days'
    WHEN d.date_diff_2 BETWEEN 15 AND 30 THEN '15-30 days'
    WHEN d.date_diff_2 BETWEEN 31 AND 100 THEN '31-100 days'
    ELSE '100+ days'
  END AS lead_time_bucket,
  COUNT(*) AS cancellations
FROM (
    SELECT
        b.trip_date,
        dbr.date_created,
        DATEDIFF(b.trip_date, dbr.date_created) AS date_diff_2
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) d
GROUP BY lead_time_bucket
ORDER BY 
  MIN(d.date_diff_2);



-- bookiranje i otkazivanje
SELECT
    'case 4' AS slucaj,
    'canceled/booking' AS date,
    CASE
        WHEN d.date_diff_3 BETWEEN 0 AND 3 THEN '0-3 days'
        WHEN d.date_diff_3 BETWEEN 4 AND 7 THEN '4-7 days'
        WHEN d.date_diff_3 BETWEEN 8 AND 14 THEN '8-14 days'
        WHEN d.date_diff_3 BETWEEN 15 AND 30 THEN '15-30 days'
        WHEN d.date_diff_3 BETWEEN 31 AND 100 THEN '31-100 days'
        ELSE '100+ days'
    END AS lead_time_bucket,
    COUNT(*) AS cancellations
FROM (
    SELECT
        b.date_created AS booking_created,
        dbr.date_created AS decline_created,
        b.trip_date,
        DATEDIFF(dbr.date_created, b.date_created) AS date_diff_3
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id 
    WHERE dbr.reason = 'bookingRequestExpired'
        AND dbr.initiator = 'system'
        AND dbr.responsible = 'captain'
        AND dbr.sub_reason IS NULL
) d
GROUP BY lead_time_bucket
ORDER BY MIN(d.date_diff_3);
	






-- provera u ljudima
SELECT
	'case 4' AS slucaj,
  CASE
    WHEN d.person_count = 1 THEN '1 (solo)'
    WHEN d.person_count = 2 THEN '2 (pair)'
    WHEN d.person_count BETWEEN 3 AND 4 THEN '3-4 small group'
    WHEN d.person_count BETWEEN 5 AND 7 THEN '5-7 medium group'
    WHEN d.person_count BETWEEN 8 AND 12 THEN '8-12 large group'
    WHEN d.person_count BETWEEN 13 AND 25 THEN '13-25 very large'
    ELSE '25+ extreme'
  END AS person_bucket,
  COUNT(*) AS cancellations
FROM (
    SELECT
        b.person_count
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) d
GROUP BY person_bucket
ORDER BY MIN(d.person_count);


	
	
	
-- provera u deci, nema nepravilnosti ni ovde
SELECT
	'case 4' AS slucaj,
  CASE
    WHEN d.children_count = 0 THEN '0 (no children)'
    WHEN d.children_count = 1 THEN '1 child'
    WHEN d.children_count = 2 THEN '2 children'
    WHEN d.children_count BETWEEN 3 AND 4 THEN '3-4 children'
    WHEN d.children_count BETWEEN 5 AND 7 THEN '5-7 children'
    ELSE '8+ children'
  END AS children_bucket,
  COUNT(*) AS cancellations
FROM (
    SELECT
        b.children_count
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) d
GROUP BY children_bucket
ORDER BY MIN(d.children_count);



-- provera ocena equipment za case 1
SELECT
	'case 4' AS slucaj,
	'per case' AS sample,
	'equipment' AS type,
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
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id
    JOIN review r 
        ON b.id = r.booking_id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);



-- provera ocena equipment overall
SELECT
	'case 4' AS slucaj,
	'overall' AS sample,
	'equipment' AS type,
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
        SELECT DISTINCT r2.charter_id
        FROM decline_booking_request dbr 
        JOIN booking b ON dbr.booking_id = b.id
        JOIN review r2 ON b.id = r2.booking_id 
        WHERE dbr.reason = 'bookingRequestExpired'
			AND dbr.initiator = 'system'
			AND dbr.responsible = 'captain'
			AND dbr.sub_reason IS NULL
    )
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);



-- provera ocena captain case 1
SELECT
	'case 4' AS slucaj,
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
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id
    JOIN review r 
        ON b.id = r.booking_id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);


-- provera ocena captain overall
SELECT
	'case 4' AS slucaj,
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
        AVG(r.rating_captain) AS avg_rating
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT r2.charter_id
        FROM decline_booking_request dbr 
        JOIN booking b ON dbr.booking_id = b.id
        JOIN review r2 ON b.id = r2.booking_id 
        WHERE dbr.reason = 'bookingRequestExpired'
			AND dbr.initiator = 'system'
			AND dbr.responsible = 'captain'
			AND dbr.sub_reason IS NULL
    )
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);




-- provera ocena overall case 1
SELECT
	'case 4' AS slucaj,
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
        AVG(r.rating_overall) AS avg_rating
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id
    JOIN review r 
        ON b.id = r.booking_id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);


-- provera ocena overall overall
SELECT
	'case 4' AS slucaj,
	'overall' AS sample,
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
        AVG(r.rating_overall) AS avg_rating
    FROM review r
    WHERE r.charter_id IN (
        SELECT DISTINCT r2.charter_id
        FROM decline_booking_request dbr 
        JOIN booking b ON dbr.booking_id = b.id
        JOIN review r2 ON b.id = r2.booking_id 
        WHERE dbr.reason = 'bookingRequestExpired'
			AND dbr.initiator = 'system'
			AND dbr.responsible = 'captain'
			AND dbr.sub_reason IS NULL
    )
    GROUP BY r.charter_id
) br
GROUP BY rating_bucket
ORDER BY MIN(br.avg_rating);
	
	

	

-- acounts created
SELECT
	'case 4' AS slucaj,
    CASE
        WHEN u.date_created < '2020-01-01' THEN 'before 2020'
        WHEN u.date_created < '2022-01-01' THEN '2020–2021'
        WHEN u.date_created < '2024-01-01' THEN '2022–2023'
        WHEN u.date_created < '2026-01-01' THEN '2024–2025'
        ELSE '2026+'
    END AS account_bucket,
    COUNT(*) AS users
FROM (
    SELECT DISTINCT cp.user_id, cp.date_created
    FROM decline_booking_request dbr 
    JOIN booking b ON dbr.booking_id = b.id
    JOIN customer_profile cp ON b.user_id = cp.user_id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) u
GROUP BY account_bucket;

	

-- boats with recomendation rates case 1
SELECT
	'case 4' AS slucaj,
	'per case' AS sample,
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
        c.id AS charter_id,
        AVG(r.recommends) AS recommend_rate
    FROM decline_booking_request dbr 
    JOIN booking b 
        ON dbr.booking_id = b.id
    JOIN charter c 
        ON c.id = b.charter_id
    JOIN review r 
        ON b.id = r.booking_id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
    GROUP BY c.id
) br
GROUP BY rate_bucket;



-- boats with recomendation rates overall
SELECT
    'case 4' AS slucaj,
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
        -- Only boats that have a review in this case
        SELECT DISTINCT r2.charter_id
        FROM decline_booking_request dbr
        JOIN booking b ON dbr.booking_id = b.id
        JOIN review r2 ON b.id = r2.booking_id
        WHERE dbr.reason = 'bookingRequestExpired'
			AND dbr.initiator = 'system'
			AND dbr.responsible = 'captain'
			AND dbr.sub_reason IS NULL
    )
    GROUP BY r.charter_id
) br
GROUP BY rate_bucket
ORDER BY MIN(br.recommend_rate);





	
	
	
-- provera u trajanju puta
SELECT
	'case 4' AS slucaj,
	b.days ,
	COUNT(*)
FROM decline_booking_request dbr 
	JOIN booking b 
		ON dbr.booking_id = b.id 
WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
GROUP BY b.days 
ORDER BY COUNT(*) DESC


	








-- provera brodova
SELECT
	'case 4' AS slucaj,
  CASE
    WHEN d.cancel_cnt BETWEEN 1 AND 2 THEN '1-2 declines'
    WHEN d.cancel_cnt BETWEEN 3 AND 5 THEN '3-5 declines'
    WHEN d.cancel_cnt BETWEEN 6 AND 10 THEN '6-10 declines'
    WHEN d.cancel_cnt BETWEEN 11 AND 20 THEN '11-20 declines'
    ELSE '21+ declines'
  END AS charter_cancel_bucket,
  COUNT(*) AS charters_in_bucket
FROM (
    SELECT
        c.id AS charter_id,
        COUNT(*) AS cancel_cnt
    FROM decline_booking_request dbr 
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON b.charter_id = c.id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
    GROUP BY c.id
) d
GROUP BY charter_cancel_bucket
ORDER BY MIN(d.cancel_cnt);




-- tip broda
SELECT
	'case 4' AS slucaj,
    c.boat_type, 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.boat_type
    FROM decline_booking_request dbr
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON c.id = b.charter_id
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) c
GROUP BY c.boat_type;


-- capacity
SELECT
	'case 4' AS slucaj,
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
    FROM decline_booking_request dbr 
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON c.id = b.charter_id 
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) d
GROUP BY capacity_bucket
ORDER BY MIN(d.capacity);





-- prsluci
SELECT
	'case 4' AS slucaj,
    c.life_jackets, 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.life_jackets
    FROM decline_booking_request dbr
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON c.id = b.charter_id
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) c
GROUP BY c.life_jackets;





-- provera cancelation
SELECT
	'case 4' AS slucaj,
    c.cancellation, 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.cancellation 
    FROM decline_booking_request dbr
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON c.id = b.charter_id
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) c
GROUP BY c.cancellation;


-- provera pickup
SELECT 
	'case 4' AS slucaj,
    c.pickup , 
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.pickup  
    FROM decline_booking_request dbr
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON c.id = b.charter_id
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) c
GROUP BY c.pickup;








-- provera lokacije
SELECT
	'case 4' AS slucaj,
    c.country,
    c.state,
    c.location,
    COUNT(*) AS unique_boats
FROM (
    SELECT DISTINCT c.id, c.country, c.state, c.location 
    FROM decline_booking_request dbr
    JOIN booking b ON dbr.booking_id = b.id
    JOIN charter c ON c.id = b.charter_id
    WHERE dbr.reason = 'bookingRequestExpired'
		AND dbr.initiator = 'system'
		AND dbr.responsible = 'captain'
		AND dbr.sub_reason IS NULL
) c
GROUP BY c.country, c.state, c.location
ORDER BY COUNT(*) DESC
LIMIT 100;








  
  
-- provera paketa shared
SELECT
	'case 4' AS slucaj,
    p.shared,
    COUNT(*)
FROM decline_booking_request dbr 
JOIN booking b ON dbr.booking_id = b.id
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY p.shared


-- provera paketa seasonal
SELECT
	'case 4' AS slucaj,
    p.seasonal,
    COUNT(*)
FROM decline_booking_request dbr 
JOIN booking b ON dbr.booking_id = b.id
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY p.seasonal


-- provera paketa duration
SELECT
	'case 4' AS slucaj,
    p.duration_category,
    COUNT(*)
FROM decline_booking_request dbr 
JOIN booking b ON dbr.booking_id = b.id
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY p.duration_category



-- provera paketa departure
SELECT
	'case 4' AS slucaj,
    p.departure_time_category,
    COUNT(*)
FROM decline_booking_request dbr 
JOIN booking b ON dbr.booking_id = b.id
JOIN charter c ON b.charter_id = c.id
JOIN package p ON b.package_id  = p.id 
WHERE dbr.reason = 'bookingRequestExpired'
	AND dbr.initiator = 'system'
	AND dbr.responsible = 'captain'
	AND dbr.sub_reason IS NULL
GROUP BY p.departure_time_category  
