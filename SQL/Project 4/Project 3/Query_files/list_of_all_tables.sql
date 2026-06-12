-- SELECT
-- 	 *
-- FROM
-- 	water_quality;

SELECT
	 *
FROM
	visits
WHERE visit_count = 1;
    

-- SELECT
-- 	 *
-- FROM
-- 	Auditor_report;

-- SELECT
-- 	 *
-- FROM
-- 	employee;

-- SELECT
-- 	 *
-- FROM
-- 	location;

SELECT
	 *
FROM
	well_pollution;

SELECT
	 *
FROM
	water_source;

-- show tables;

SELECT
	 *
FROM
	location
    ;


SELECT *
FROM visits
WHERE visit_count = 1;




-- Check the number of wells excluded due to Null
SELECT
	COUNT(*)
FROM 
	water_source ws
LEFT JOIN
	well_pollution wp 
 ON 
	ws.source_id = wp.source_id
JOIN 
	visits v 
ON 
	ws.source_id = v.source_id
WHERE 
	v.visit_count = 1
	AND ws.type_of_water_source = 'well'
	AND wp.results IS NULL;
    
-- Check dropped rows due to joins
SELECT
	l.town_name as province_name,
	SUM(number_of_people_served)
FROM 
	water_source ws
LEFT JOIN 
	visits v 
ON 
	ws.source_id = v.source_id
JOIN
	location l
ON v.location_id = l.location_id
WHERE type_of_water_source = 'shared_tap' and v.time_in_queue >= 30
group by l.town_name
order by SUM(number_of_people_served) desc;
    
    
    
SELECT *
FROM  md_water_services.well_pollution;

drop table  md_water_services.well_pollution;

-- copy structure of a table (e.g primary key, foreign key, other contraints) from one database to another
CREATE TABLE md_water_services.well_pollution LIKE md_water_services_copy.well_pollution;
-- copy data of a table from one database to another
INSERT INTO md_water_services.well_pollution
	SELECT
		*
	FROM 
		md_water_services_copy.well_pollution;


SELECT count(*)
FROM md_water_services.well_pollution
where  results = "clean";

UPDATE md_water_services.well_pollution
SET results = 
	CASE
		WHEN
			description IN ('Clean Bacteria: Giardia Lamblia', 'Clean Bacteria: E. coli', 'Bacteria: E. coli')
			THEN 'Contaminated: Biological'
		ELSE results
	END
WHERE source_id IS NOT NULL;
	
SELECT
	province_name,
	COUNT(DISTINCT town_name)
FROM
	location
group by province_name;