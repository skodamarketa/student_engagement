##############################################################################
# Student conversion funnel preprocessing
# --------------------------------------
# This script builds an analysis table that tracks, per student:
#   - registration date
#   - first engagement (first date they watched content)
#   - first purchase date (if any)
#   - time deltas between these events
# It also computes basic conversion and timing metrics for reporting/export.
##############################################################################

USE db_course_conversions; 

SELECT *
FROM student_engagement;
SELECT *
FROM student_info;
SELECT *
FROM student_purchases;

# Re-create the analysis table from scratch to keep the script idempotent
DROP TABLE IF EXISTS student_analysis;

CREATE TABLE student_analysis(
student_id INT NOT NULL,
date_registered date,
first_date_watched date,
first_date_purchased date,
date_diff_reg_watch int,
date_diff_watch_purch int 
);
# Inspect empty structure after creation (useful while developing/debugging)
SELECT * FROM student_analysis;

INSERT INTO student_analysis(
	student_id, 
    date_registered, 
    first_date_watched, 
    first_date_purchased, 
    date_diff_reg_watch, 
    date_diff_watch_purch)
(SELECT 
i.student_id,
i.date_registered,
MIN(e.date_watched) AS first_date_watched,
MIN(p.date_purchased)  AS first_date_purchased, 
DATEDIFF(MIN(e.date_watched),i.date_registered) AS date_diff_reg_watch,
DATEDIFF(MIN(p.date_purchased), MIN(e.date_watched)) AS date_diff_watch_purch
FROM student_info i
JOIN student_engagement e ON e.student_id = i.student_id # inner join ensures we only keep students with at least one engagement
LEFT JOIN student_purchases p ON p.student_id = i.student_id # left join keeps non-purchasers with NULL purchase date
GROUP BY i.student_id
HAVING first_date_purchased IS NULL # not purchased at all
    OR first_date_watched <= first_date_purchased # typical funnel: watch happens on/before purchase
    # first_date_watched > first_date_purchase would be an anomaly (purchase before watch)
ORDER BY i.student_id);

# Register -> Watch -> Purchase => both time differences should be non‑negative
SELECT MIN(date_diff_reg_watch), MIN(date_diff_watch_purch) FROM student_analysis; 

# Key funnel metrics:
#   - conversion_rate  : share of engaged students who eventually purchase
#   - avg_reg_watch    : average days from registration to first engagement
#   - avg_reg_purch    : average days from first engagement to first purchase
SELECT
(SELECT COUNT(date_diff_watch_purch)/COUNT(first_date_watched) FROM student_analysis)*100 AS conversion_rate,
(SELECT SUM(date_diff_reg_watch)/COUNT(date_diff_reg_watch) FROM student_analysis) AS avg_reg_watch,
(SELECT SUM(date_diff_watch_purch)/COUNT(date_diff_watch_purch) FROM student_analysis) AS avg_reg_purch;
;

# Final detail view per student; typically exported to CSV for deeper analysis
SELECT student_id,date_diff_reg_watch, date_diff_watch_purch 
FROM student_analysis;#csv export LIMIT ROWS Don't limit

