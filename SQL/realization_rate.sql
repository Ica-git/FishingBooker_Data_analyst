-- Realization rate 
SELECT
    done_count,
    total_count,
    done_count * 1.0 / total_count AS realization_rate
FROM (
    SELECT
        SUM(CASE WHEN status = 'done' THEN 1 ELSE 0 END) AS done_count,
        COUNT(*) AS total_count
    FROM booking
) t;

-- godisnji realization rate
SELECT
	YEAR(b.date_created),
	SUM(CASE WHEN b.status = 'done' THEN 1 ELSE 0 END) AS done_count,
	COUNT(*),
	SUM(CASE WHEN b.status = 'done' THEN 1 ELSE 0 END) / COUNT(*) AS realization_rate
FROM booking b
GROUP BY YEAR(b.date_created);



-- mesecni realization rate
SELECT
	DATE_FORMAT(b.date_created, '%Y-%m') AS month_year,
	SUM(CASE WHEN b.status = 'done' THEN 1 ELSE 0 END) AS done_count,
	COUNT(*),
	SUM(CASE WHEN b.status = 'done' THEN 1 ELSE 0 END) / COUNT(*) AS realization_rate
FROM booking b
GROUP BY DATE_FORMAT(b.date_created, '%Y-%m');


-- broj statusa
SELECT
	b.status,
	COUNT(*)
FROM booking b 
GROUP BY b.status 



-- broj bookinga po mesecu
SELECT
	DATE_FORMAT(b.date_created, '%Y-%m') AS month_year,
	COUNT(*)
FROM booking b
GROUP BY DATE_FORMAT(b.date_created, '%Y-%m');


-- broj uspesnih realizacija po mesecu
SELECT
	DATE_FORMAT(b.date_created, '%Y-%m') AS month_year,
	COUNT(*)
FROM booking b
WHERE b.status = 'done'
GROUP BY DATE_FORMAT(b.date_created, '%Y-%m');


-- canceled
SELECT
	DATE_FORMAT(b.date_created, '%Y-%m') AS month_year,
	COUNT(*)
FROM booking b
WHERE b.status = 'canceled'
GROUP BY DATE_FORMAT(b.date_created, '%Y-%m');


-- declined
SELECT
	DATE_FORMAT(b.date_created, '%Y-%m') AS month_year,
	COUNT(*)
FROM booking b
WHERE b.status = 'declined'
GROUP BY DATE_FORMAT(b.date_created, '%Y-%m');


-- trip date
SELECT
	DATE_FORMAT(b.trip_date, '%Y-%m') AS month_year,
	COUNT(*)
FROM booking b
GROUP BY DATE_FORMAT(b.trip_date, '%Y-%m');


-- broj korisnika
SELECT
	COUNT(*)
FROM customer_profile cp 


-- broj aktivnih korisnika
SELECT
	COUNT(DISTINCT b.user_id)
FROM booking b 


-- broj brodova
SELECT
	COUNT(*)
FROM charter c;


-- broj aktivnih brodova
SELECT
	COUNT(DISTINCT b.charter_id )
FROM booking b;


-- life jackets
SELECT
	c.life_jackets,
	COUNT(*)
FROM charter c
GROUP BY c.life_jackets; 



-- bookings
SELECT
	COUNT(*)
FROM booking b 

-- reviews
SELECT
	COUNT(*)
FROM review r 



-- upit za najveci broj izgubljenih bookinga
SELECT
    request_type,
    reason,
    sub_reason,
    initiator,
    responsible,
    COUNT(*) AS cnt
FROM (
    SELECT 'cancel' AS request_type, reason, sub_reason, initiator, responsible
    FROM cancel_booking_request
    UNION ALL
    SELECT 'decline' AS request_type, reason, sub_reason, initiator, responsible
    FROM decline_booking_request
) t
GROUP BY request_type, reason, sub_reason, initiator, responsible
ORDER BY cnt DESC;

