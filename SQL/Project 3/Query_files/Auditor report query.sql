use md_water_services;
show tables;


-- SELECT
-- 	*
-- FROM
-- 	Auditor_report;
    


-- SELECT DISTINCT
-- 	ar.location_id AS audit_location_id,
-- 	ar.true_water_source_score AS true_water_source_score,
--     visit_location_id,
--     record_id,
--     subject_quality_score
-- FROM
-- 	Auditor_report ar
-- JOIN
-- 	(
-- 		SELECT 
-- 			v.location_id AS visit_location_id,
-- 			v.record_id AS record_id,
--             wq.subjective_quality_score AS subject_quality_score
-- 		FROM
-- 			visits v
-- 		JOIN
-- 			water_quality AS wq
-- 		ON
-- 			v.record_id = wq.record_id
-- 	) AS joined_table
-- ON
-- 	ar.location_id = visit_location_id
-- ORDER BY ar.location_id ASC;


-- SELECT
-- 	*
-- FROM
-- 	visits;

-- Checking the number of rows that exist in a table where (source_id = auditor_id), and visit_count = 1
-- SELECT
-- 	COUNT(*) AS NO_of_rows
-- FROM(
-- 	SELECT 
-- 	ar.location_id AS audit_location_id,
-- 	record_id,
-- 	ar.true_water_source_score AS auditor_score,
--     surveyor_score,
--     (ar.true_water_source_score - surveyor_score) AS score_difference
-- FROM
-- 	Auditor_report ar
-- JOIN
-- 	(
-- 		SELECT 
-- 			v.location_id AS visit_location_id,
-- 			v.record_id AS record_id,
--             wq.subjective_quality_score AS surveyor_score
-- 		FROM
-- 			visits v
-- 		JOIN
-- 			water_quality AS wq
-- 		ON
-- 			v.record_id = wq.record_id
-- 		WHERE
--              v.visit_count = 1
-- 	) AS joined_table
-- ON
-- 	ar.location_id = visit_location_id
-- WHERE
--     surveyor_score = ar.true_water_source_score
-- ORDER BY auditor_score DESC
-- ) AS subtable-- 



-- Checking the number of rows that exist in a table wher (source_id = auditor_id), and visit_count = 1 
-- SELECT
-- 	*
-- FROM(
-- 	SELECT 
-- 	ar.location_id AS audit_location_id,
-- 	record_id,
-- 	ar.true_water_source_score AS auditor_score,
--     surveyor_score,
--     (ar.true_water_source_score - surveyor_score) AS score_difference
-- FROM
-- 	Auditor_report ar
-- JOIN(
-- 		SELECT 
-- 			v.location_id AS visit_location_id,
-- 			v.record_id AS record_id,
--             wq.subjective_quality_score AS surveyor_score
-- 		FROM
-- 			visits v
-- 		JOIN
-- 			water_quality AS wq
-- 		ON
-- 			v.record_id = wq.record_id
-- 		WHERE
--              v.visit_count = 1
-- 	) AS joined_table
-- ON
-- 	ar.location_id = visit_location_id
-- WHERE
--     surveyor_score = ar.true_water_source_score
-- ORDER BY auditor_score DESC
-- ) AS subtable;


-- Add auditor_source and survey_source to an already existing table where (source_id = auditor_id), and visit_count = 1 ws.source_id = visit_source_id
-- SELECT
-- 	audit_location_id AS location_id,
--     auditor_source,
-- 	ws.type_of_water_source AS survey_source,
--     auditor_score,
--     record_id,
--     auditor_score,
--     surveyor_score
-- FROM(
-- 	SELECT
-- 		*
-- 	FROM(
-- 		SELECT 
-- 			ar.location_id AS audit_location_id,
-- 			record_id,
--             visit_source_id,
-- 			ar.true_water_source_score AS auditor_score,
--             ar.type_of_water_source AS auditor_source,
-- 			surveyor_score,
-- 			(ar.true_water_source_score - surveyor_score) AS score_difference
-- 		FROM
-- 			Auditor_report ar
-- 		JOIN(
-- 				SELECT 
-- 					v.location_id AS visit_location_id,
-- 					v.record_id AS record_id,
--                     v.source_id AS visit_source_id,
-- 					wq.subjective_quality_score AS surveyor_score
-- 				FROM
-- 					visits v
-- 				JOIN
-- 					water_quality AS wq
-- 				ON
-- 					v.record_id = wq.record_id
-- 				WHERE
-- 					 v.visit_count = 1
-- 			) AS joined_table
-- 		ON
-- 			ar.location_id = visit_location_id
-- 		WHERE
-- 			surveyor_score <> ar.true_water_source_score
-- 		ORDER BY auditor_score DESC
-- 	) AS vs_ar_wq_combined
-- )AS subtable
-- JOIN
-- 	water_source ws
-- ON
-- 	ws.source_id = visit_source_id
-- ORDER BY surveyor_score DESC;
    
    
-- Add employee_name col to the previously existing table where (source_id = auditor_id), and visit_count = 1 ws.source_id = visit_source_id
-- SELECT 
-- 	ar.location_id AS audit_location_id,
-- 	visit_record_id AS record_id,
-- 	visited_employeed_name AS employee_name,
-- 	ar.true_water_source_score AS auditor_score,
--     surveyor_score
-- FROM
-- 	Auditor_report ar
-- JOIN(
-- 		SELECT 
-- 			visit_location_id ,
-- 			visit_record_id,
--             wq.subjective_quality_score AS surveyor_score,
--             visited_employeed_name
-- 		FROM(
-- 			SELECT
-- 				e.employee_name AS visited_employeed_name,
--                 v.location_id AS visit_location_id,
--                 v.record_id AS visit_record_id,
--                 v.visit_count AS visit_count
-- 			FROM
-- 				employee e
-- 			JOIN
-- 				visits v
-- 			ON
-- 				e.assigned_employee_id = v.assigned_employee_id
-- 		) As e_v_combined
-- 		JOIN
-- 			water_quality AS wq
-- 		ON
-- 			visit_record_id = wq.record_id
-- 		WHERE
--              e_v_combined.visit_count  = 1
-- 	) AS joined_table
-- ON
-- 	ar.location_id = visit_location_id
-- WHERE
--     surveyor_score <> ar.true_water_source_score;
    




-- assign previously existing table where (source_id = auditor_id), and visit_count = 1 ws.source_id = visit_source_id as a value to CTE
WITH
	Incorrect_records(audit_location_id, record_id, employee_name, auditor_score, surveyor_score) AS (
		SELECT 
			ar.location_id AS audit_location_id,
			visit_record_id AS record_id,
			visited_employeed_name AS employee_name,
			ar.true_water_source_score AS auditor_score,
			surveyor_score
		FROM
			Auditor_report ar
		JOIN(
				SELECT 
					visit_location_id ,
					visit_record_id,
					wq.subjective_quality_score AS surveyor_score,
					visited_employeed_name
				FROM(
					SELECT
						e.employee_name AS visited_employeed_name,
						v.location_id AS visit_location_id,
						v.record_id AS visit_record_id,
						v.visit_count AS visit_count
					FROM
						employee e
					JOIN
						visits v
					ON
						e.assigned_employee_id = v.assigned_employee_id
				) As e_v_combined
				JOIN
					water_quality AS wq
				ON
					visit_record_id = wq.record_id
				WHERE
					 e_v_combined.visit_count  = 1
			) AS joined_table
		ON
			ar.location_id = visit_location_id
		WHERE
			surveyor_score <> ar.true_water_source_score
	),
-- Main query is that query that uses calls CTE. This query fetches the number of error each employee made during the recording of data
	error_count(employee_name, number_of_mistakes) AS (
		SELECT
			employee_name,
			count(*) AS number_of_mistakes
		FROM 
			Incorrect_records
		GROUP BY employee_name
	),
-- calculate the average of number_of_mistakes made by the employees
	avg_error_count_per_empl(Avg_no_of_errors) AS (
		SELECT 
			AVG(number_of_mistakes) AS Avg_no_of_errors
		FROM 
			error_count
	),
-- creating a suspect list
	suspect_list(employee_name, number_of_mistakes) AS (
		SELECT
			employee_name,
            number_of_mistakes
		FROM 
			error_count
		WHERE
			number_of_mistakes > (
				SELECT 
					Avg_no_of_errors
				FROM
					avg_error_count_per_empl
			)
	)
 
-- Finding out the list of corrupt employees.
SELECT
	employee_name,
    number_of_mistakes
FROM
	suspect_list;
    
-- Converting incorrect_record CTE to a view
CREATE VIEW Incorrect_records AS
		SELECT 
			ar.location_id AS audit_location_id,
			visit_record_id AS record_id,
			visited_employeed_name AS employee_name,
			ar.true_water_source_score AS auditor_score,
			surveyor_score
		FROM
			Auditor_report ar
		JOIN(
				SELECT 
					visit_location_id ,
					visit_record_id,
					wq.subjective_quality_score AS surveyor_score,
					visited_employeed_name
				FROM(
					SELECT
						e.employee_name AS visited_employeed_name,
						v.location_id AS visit_location_id,
						v.record_id AS visit_record_id,
						v.visit_count AS visit_count
					FROM
						employee e
					JOIN
						visits v
					ON
						e.assigned_employee_id = v.assigned_employee_id
				) As e_v_combined
				JOIN
					water_quality AS wq
				ON
					visit_record_id = wq.record_id
				WHERE
					 e_v_combined.visit_count  = 1
			) AS joined_table
		ON
			ar.location_id = visit_location_id
		WHERE
			surveyor_score <> ar.true_water_source_score

	

