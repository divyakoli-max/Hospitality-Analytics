create database hospitality_project;
use hospitality_project;

select * from dim_date;
DESC dim_date;

select date from dim_date limit 10;

/* ALTER TABLE dim_date
ADD clean_date DATE; */

/* UPDATE dim_date
SET clean_date = STR_TO_DATE(date, '%d-%b-%y'); */

select * from dim_hotels;
select * from dim_rooms;
select * from fact_aggregated_bookings;
select * from fact_bookings;
desc fact_bookings;

select distinct room_category from fact_bookings;

/* 1. KPI */
select sum(revenue_realized)/1000000 as REVENUE
from fact_bookings;  

/* 2. KPI */
SELECT COUNT(distinct booking_id) AS 'Total Bookings'
FROM fact_bookings;


SELECT COUNT(*)
FROM fact_bookings
WHERE booking_status = 'Checked Out';

/* 3. KPI */
SELECT SUM(capacity) AS 'Total Capacity'
FROM fact_aggregated_bookings;

/* 4. KPI */
select sum(successful_bookings) as 'Successful Bookings' 
from fact_aggregated_bookings;

SELECT COUNT(*)
FROM fact_bookings
WHERE booking_status IN ('Checked Out','No Show');

/* 5. KPI */
SELECT 
    ROUND(
        SUM(successful_bookings) * 100.0 / SUM(capacity), 2) AS 'Occupancy Percentage'
FROM fact_aggregated_bookings;

/* 6. KPI */
select 
ROUND(avg(ratings_given),2) as 'Average Ratings'
from fact_bookings;

/* 7. KPI */
SELECT COUNT(DISTINCT date) AS 'Number of Days'
FROM dim_date;

/* 8. KPI */
SELECT COUNT(*) as 'Total Cancelled Bookings'
FROM fact_bookings
WHERE booking_status = 'Cancelled';

/* 9. KPI */
SELECT 
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM fact_bookings), 2) AS 'Cancellation %'
FROM fact_bookings
WHERE booking_status = 'Cancelled';

/* 10. KPI */
SELECT COUNT(*) as 'Total Checked Out'
FROM fact_bookings
WHERE booking_status = 'Checked Out';

/* 11. KPI */
SELECT COUNT(*) AS 'Total No Show Bookings'
FROM fact_bookings
WHERE booking_status = 'No Show';

/* 12. KPI */
SELECT 
ROUND(
    COUNT(*) * 100.0 / (SELECT COUNT(*) FROM fact_bookings), 2) AS 'No Show %'
FROM fact_bookings
WHERE booking_status = 'No Show';

/* 13. KPI */
SELECT 
    booking_platform,
    COUNT(*) AS total_bookings,
    ROUND(COUNT(*) * 100.0 / 
          (SELECT COUNT(*) FROM fact_bookings), 2) AS Booking_Percentage
FROM fact_bookings
GROUP BY booking_platform
ORDER BY Booking_Percentage DESC;

/* 14. KPI */
SELECT
    dr.room_class,
    COUNT(*) AS total_bookings,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM fact_bookings), 2) AS booking_pct
FROM fact_bookings fb
JOIN dim_rooms dr
    ON fb.room_category = dr.room_id
GROUP BY dr.room_class
ORDER BY booking_pct DESC;

/* 15. KPI- ADR */
SELECT
    ROUND(
        (SELECT SUM(revenue_realized) FROM fact_bookings)
        /
        (SELECT SUM(successful_bookings) FROM fact_aggregated_bookings),
        2
    ) AS ADR;
    
/* 16. KPI - Realisation*/
    SELECT
ROUND(
    SUM(CASE WHEN booking_status = 'Checked Out' THEN 1 ELSE 0 END) * 100.0
    / COUNT(*),
    2
) AS 'Realisation %'
FROM fact_bookings;

/* 17. KPI - RevPAR */
SELECT
ROUND(
    SUM(revenue_realized) /
    (SELECT SUM(capacity) FROM fact_aggregated_bookings), 2) AS RevPAR
FROM fact_bookings;

/* 18. KPI - DBRN */
SELECT
    ROUND(
        SUM(successful_bookings) / 92, 2) AS DBRN
FROM fact_aggregated_bookings;

/* 19. KPI- DSRN */
SELECT
    ROUND(
        SUM(capacity) / 92, 2) AS DSRN
FROM fact_aggregated_bookings;

/* 20. KPI- DURN */
SELECT
    ROUND(
        COUNT(*) / 92, 2) AS DURN
FROM fact_bookings
WHERE booking_status = 'Checked Out';

/* 21. KPI */
SELECT
    dd.`week no` AS week_no,
    SUM(fb.revenue_realized) AS revenue,
    ROUND(
        (
            SUM(fb.revenue_realized)
            - LAG(SUM(fb.revenue_realized))
              OVER (ORDER BY dd.`week no`)
        ) * 100.0
        /
        LAG(SUM(fb.revenue_realized))
        OVER (ORDER BY dd.`week no`), 2) AS revenue_wow_pct
FROM fact_bookings fb
JOIN dim_date dd
    ON STR_TO_DATE(dd.date, '%d-%b-%y') = STR_TO_DATE(fb.check_in_date, '%Y-%m-%d')
GROUP BY dd.`week no`
ORDER BY dd.`week no`;

/* 22. KPI */
SELECT
    week_no,
    occupancy_pct,
    prev_week_occupancy,

    ROUND(
        (occupancy_pct - prev_week_occupancy)
        / prev_week_occupancy * 100,
        2
    ) AS occupancy_wow_pct

FROM (
    SELECT
        dd.`week no` AS week_no,

        ROUND(
            SUM(fb.successful_bookings) * 100.0
            / SUM(fb.capacity),
            2
        ) AS occupancy_pct,

        LAG(
            ROUND(
                SUM(fb.successful_bookings) * 100.0
                / SUM(fb.capacity),
                2
            )
) OVER (ORDER BY dd.`week no`) AS prev_week_occupancy

    FROM fact_aggregated_bookings fb
    JOIN dim_date dd
        ON fb.check_in_date = dd.clean_date

    GROUP BY dd.`week no`
) t
ORDER BY week_no;

WITH OCCUPANCY_CTE AS (
SELECT
DD.`week no`,
SUM(FA.SUCCESSFUL_BOOKINGS)*100/SUM(FA.CAPACITY)
AS OCCUPANCY

FROM FACT_AGGREGATED_BOOKINGS FA
JOIN DIM_DATE DD
ON FA.CHECK_IN_DATE=DD.DATE

group by DD.`week no`)

SELECT
`week no`,
OCCUPANCY,

LAG(OCCUPANCY)OVER(order by `week no`) AS PREVIOUS_WEEK_OCC,

ROUND((OCCUPANCY - LAG(OCCUPANCY) OVER (ORDER BY `week no`))
*100/LAG(OCCUPANCY) OVER (ORDER BY `week no`),2)
AS OCCUPANCY_WOW_CHANGE_PERCENT
FROM OCCUPANCY_CTE;


SELECT COUNT(*)
FROM fact_aggregated_bookings fb
JOIN dim_date dd
    ON fb.check_in_date = dd.clean_date;
    
    
    
    
    
    
    
    
    
    SELECT
    ROUND(
        SUM(fb.successful_bookings) * 100.0 / SUM(fb.capacity),
        2
    ) AS occupancy_pct
FROM fact_aggregated_bookings fb
JOIN dim_date dd
    ON fb.check_in_date = dd.clean_date;

SELECT
    dd.`week no` AS week_no,
    ROUND(
        SUM(fb.successful_bookings) * 100.0 / SUM(fb.capacity),
        2
    ) AS occupancy_pct
FROM fact_aggregated_bookings fb
JOIN dim_date dd
    ON fb.check_in_date = dd.clean_date
GROUP BY dd.`week no`
ORDER BY dd.`week no`;

SELECT
    week_no,
    occupancy_pct,
    LAG(occupancy_pct) OVER (ORDER BY week_no) AS prev_week,

    ROUND(
        (occupancy_pct - LAG(occupancy_pct) OVER (ORDER BY week_no))
        / LAG(occupancy_pct) OVER (ORDER BY week_no) * 100,
        2
    ) AS occupancy_wow_pct
FROM (
    SELECT
        dd.`week no` AS week_no,
        ROUND(
            SUM(fb.successful_bookings) * 100.0 / SUM(fb.capacity),
            2
        ) AS occupancy_pct
    FROM fact_aggregated_bookings fb
    JOIN dim_date dd
        ON fb.check_in_date = dd.clean_date
    GROUP BY dd.`week no`
) t;

SELECT
    COUNT(*) AS matched_rows
FROM fact_aggregated_bookings fb
JOIN dim_date dd
    ON fb.check_in_date = dd.clean_date;
    
    SELECT
    COUNT(*) AS matched_rows
FROM fact_aggregated_bookings fb
JOIN dim_date dd
    ON STR_TO_DATE(fb.check_in_date, '%Y-%m-%d')
       = dd.clean_date;



/* 23. KPI */

WITH ADR_CTE AS (
SELECT
DD.`week no`,
SUM(FB.REVENUE_REALIZED)/count(FB.Booking_id)
AS ADR

FROM FACT_BOOKINGS FB
JOIN DIM_DATE DD
ON FB.CHECK_IN_DATE=DD.DATE

group by DD.`week no`)

SELECT
`week no`,
ADR,

LAG(ADR)OVER(order by `week no`) AS PREVIOUS_WEEK_OCC,

ROUND((ADR - LAG(ADR) OVER (ORDER BY `week no`))
*100/LAG(ADR) OVER (ORDER BY `week no`),2)
AS ADR_WOW_CHANGE_PERCENT
FROM ADR_CTE;


update dim_date
set date = str_to_date(date,'%d-%b-%y');

alter table dim_date
modify date date;

/* 24. KPI */

WITH RevPAR_CTE AS (
SELECT DD.`WEEK NO`, 
sum(FB.REVENUE_REALIZED)/COUNT(FA.CAPACITY)
 AS RevPAR
 
 FROM FACT_BOOKINGS FB
 JOIN fact_aggregated_bookings FA
 ON FB.property_id = FA.property_id
 AND FB.CHECK_IN_DATE = FA.check_in_date
 
 JOIN dim_date DD
 ON FB.check_in_date = DD.date
 
 group by DD.`WEEK NO`)
 
 SELECT
 `WEEK NO`,
 RevPAR,
 
 LAG(RevPAR) OVER(ORDER BY `WEEK NO`) AS PREV_WEEK_RevPAR,
 
 ROUND(
 (RevPAR-LAG(RevPAR)OVER(ORDER BY `WEEK NO`))
 *100/LAG(RevPAR)OVER(ORDER BY `WEEK NO`),
 2)
 AS RevPAR_WOW_CHANGE_PERCENT
 
 FROM RevPAR_CTE; 
 
 update dim_date
set date = str_to_date(date,'%d-%b-%y');

alter table dim_date
modify date date;
 
 /* 25. KPI */
 
 WITH DSRN_CTE AS (
SELECT DD.`WEEK NO`,
sum(FA.CAPACITY)/
COUNT(distinct FA.check_in_date)
 AS DSRN
 
 FROM fact_aggregated_bookings FA
 JOIN DIM_DATE DD
 ON FA.check_in_date = DD.DATE
 
 group by DD.`WEEK NO`)
 
 SELECT
 `WEEK NO`,
 DSRN,
 
 LAG(DSRN) OVER(ORDER BY `WEEK NO`) AS PREV_WEEK_DSRN,
 
 ROUND(
 (DSRN-LAG(DSRN)OVER(ORDER BY `WEEK NO`))
 *100/LAG(DSRN)OVER(ORDER BY `WEEK NO`),
 2)
 AS DSRN_WOW_CHANGE_PERCENT
 
 FROM DSRN_CTE;
 
 
 
 SELECT check_in_date
FROM fact_aggregated_bookings
LIMIT 5;

update fact_aggregated_bookings
set check_in_date = str_to_date(check_in_date,'%d-%b-%y');

SELECT date
FROM dim_date
LIMIT 5;

update dim_date
set date = str_to_date(date,'%d-%b-%y');

alter table dim_date
modify date date;

