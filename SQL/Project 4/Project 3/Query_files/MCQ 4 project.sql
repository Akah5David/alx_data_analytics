CREATE VIEW combined_analysis_table AS
-- This view assembles data from different tables into one to simplify analysis
	SELECT
		l.province_name AS province_name,
		l.town_name AS town_name,
		v.visit_count AS visit_count,
		v.location_id AS location_id,
		ws.type_of_water_source AS type_of_water_source,
		l.location_type AS location_type,
		ws.number_of_people_served AS number_of_people_served,
		v.time_in_queue,
		wp.results 
	FROM  
		visits v
	JOIN
		location l
	ON
		l.location_id = v.location_id
	JOIN
		water_source ws
	ON 
		ws.source_id = v.source_id
	LEFT JOIN
		well_pollution wp
	ON
		wp.source_id = v.source_id
	WHERE 
		v.visit_count = 1;



SELECT
	*
FROM
	combined_analysis_table
;
    
    
    
-- creatinng province_totals and town_totals CTE
WITH
	province_totals(province_name, total_ppl_serv) AS (-- This CTE calculates the population of each province
		SELECT
			province_name,
			SUM(number_of_people_served) AS total_ppl_serv
		FROM
			combined_analysis_table
		GROUP BY
			province_name
	),
    town_totals AS (-- This CTE calculates the population of each town
	-- Since there are two Harare towns, we have to group by province_name and town_name
		SELECT 
			province_name, 
			town_name, 
			SUM(number_of_people_served) AS total_ppl_serv
		FROM 
			combined_analysis_table
		GROUP BY 
			province_name,
			town_name
	)
    
-- outlining the total of number people served in each town
-- SELECT
-- 	*
-- FROM
-- 	town_totals;

-- outlining the total of number people served in each province
-- SELECT
-- 	*
-- FROM
-- 	province_totals;




-- creating a pivot table that returns the aggregate percentage of each source river, grouped by "province_name" and "town_name"
SELECT
	ct.province_name,
	ct.town_name,
	ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home,
	ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home_broken'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home_broken,

	ROUND((SUM(CASE WHEN type_of_water_source = 'shared_tap'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS shared_tap,
	ROUND((SUM(CASE WHEN type_of_water_source = 'well'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS well,
	ROUND((SUM(CASE WHEN type_of_water_source = 'river'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS river
FROM
	combined_analysis_table ct
JOIN -- Since the town names are not unique, we have to join on a composite key
	town_totals tt 
ON 
	ct.province_name = tt.province_name AND ct.town_name = tt.town_name
GROUP BY -- We group by province first, then by town.
	ct.province_name,
	ct.town_name
ORDER BY
	ct.Province_name;

    
SELECT
	Count(*)
FROM
	combined_analysis_table;
    
    
-- Creating temporary table town_aggregated_water_access from CTEs that is pivoted
CREATE TEMPORARY TABLE town_aggregated_water_access	
-- This CTE calculates the population of each town
WITH 
	town_totals AS (
		-- Since there are two Harare towns, we have to group by province_name and town_name
		SELECT
			province_name, town_name, 
			SUM(number_of_people_served) AS total_ppl_serv
		FROM 
			combined_analysis_table
		GROUP BY
			province_name,
			town_name
	)
    
SELECT
	ct.province_name,
	ct.town_name,
	ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home,
	ROUND((SUM(CASE WHEN type_of_water_source = 'tap_in_home_broken'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS tap_in_home_broken,

	ROUND((SUM(CASE WHEN type_of_water_source = 'shared_tap'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS shared_tap,
	ROUND((SUM(CASE WHEN type_of_water_source = 'well'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS well,
	ROUND((SUM(CASE WHEN type_of_water_source = 'river'
		THEN number_of_people_served ELSE 0 END) * 100.0 / tt.total_ppl_serv), 0) AS river
FROM
	combined_analysis_table ct
JOIN -- Since the town names are not unique, we have to join on a composite key
	town_totals tt 
ON 
	ct.province_name = tt.province_name AND ct.town_name = tt.town_name
GROUP BY -- We group by province first, then by town.
	ct.province_name,
	ct.town_name
ORDER BY
	ct.Province_name;
    
-- drop temporary table town_aggregated_water_access
DROP TEMPORARY TABLE town_aggregated_water_access;


SELECT
	*
FROM
	town_aggregated_water_access;







-- running this code successfully ensures that the creation of TEMPORARY TABLE is executed  
-- select all columns from town_aggregated_water_access;
SELECT Count(*) 
FROM Town_aggregated_water_access;


-- which town has the highest ratio of people who have taps, but have no running water?
-- Running this:
SELECT
	province_name,
	town_name,
	ROUND(tap_in_home_broken / (tap_in_home_broken + tap_in_home) *	100,0) AS Pct_broken_taps
FROM
	Town_aggregated_water_access
ORDER BY
	ROUND(tap_in_home_broken / (tap_in_home_broken + tap_in_home) *	100,0) DESC;
    
    
    
    
    
-- Project_progress table
CREATE TABLE Project_progress (
    Project_id SERIAL PRIMARY KEY,
    source_id VARCHAR(20) NOT NULL 
        REFERENCES water_source(source_id) 
        ON DELETE CASCADE 
        ON UPDATE CASCADE,
    Address VARCHAR(50),
    Town VARCHAR(30),
    Province VARCHAR(30),
    Source_type VARCHAR(50),
    Improvement VARCHAR(50),
    Source_status VARCHAR(50) DEFAULT 'Backlog' 
        CHECK (Source_status IN ('Backlog', 'In progress', 'Complete')),
    Date_of_completion DATE,
    Comments TEXT
);




-- Project_progress_query. It joins the location, visits, and well_pollution tables to the water_source table, the type of improvement each water source got
CREATE VIEW Project_progress AS 
SELECT
	l.address,
	l.town_name,
	l.province_name,
	ws.source_id,
	ws.type_of_water_source,
	wp.results AS type_of_well_pollution,
    CASE -- Creeate Improvement column and update its rows according to the given conditions
		WHEN ws.type_of_water_source = "well" AND wp.results = "Contaminated: Biological"
			THEN "Install UV filter and RO filter"
		WHEN  ws.type_of_water_source = "well" AND wp.results = "Contaminated: Chemical"
			THEN "Install RO filter"
		WHEN  ws.type_of_water_source = "river"
			THEN "Drill wells"		
		WHEN  ws.type_of_water_source = "tap_in_home_broken"
			THEN "Diagnose local infrastructure"
		WHEN  ws.type_of_water_source = "shared_tap"
			THEN CONCAT("Install ", FLOOR(v.time_in_queue/30), " taps nearby")
		ELSE NULL
	END AS Improvement
FROM
	water_source ws
LEFT JOIN
	well_pollution wp
ON 
	ws.source_id = wp.source_id
INNER JOIN
	visits v
ON 
	ws.source_id = v.source_id
INNER JOIN
	location l
ON 
	l.location_id = v.location_id
WHERE
	v.visit_count = 1
    AND (
		(ws.type_of_water_source = 'shared_tap' AND v.time_in_queue >= 30)
		OR (ws.type_of_water_source = 'well' AND wp.results != "Clean")
		OR ws.type_of_water_source IN('tap_in_home_broken', 'river')
	);

-- drop a Project_progress view
 DROP VIEW Project_progress;
 
-- count the number of rows
SELECT 
	COUNT(*)
FROM Project_progress;

SELECT 
	*
FROM Project_progress;



-- select all from Project_progress table
SELECT province_name, town_name,
	COUNT(*)
FROM Project_progress
WHERE type_of_water_source = "shared_tap"
GROUP BY province_name, town_name
ORDER BY COUNT(*) DESC;



-- QUESTION 1
-- How many UV filters do we have to install in total?
SELECT 
	Count(*)
FROM Project_progress
WHERE
	Improvement = "Install RO filter";
    
    
    



