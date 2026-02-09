from connector_db import create_db_connection

QUERY = """
SELECT
    SUM(CASE WHEN b.status = 'done' THEN 1 ELSE 0 END) AS done_count,
    COUNT(*) AS total_count,
    SUM(CASE WHEN b.status = 'done' THEN 1 ELSE 0 END) / COUNT(*) AS realization_rate
FROM booking b;
"""

conn = create_db_connection()
if conn:
    cur = conn.cursor()
    cur.execute(QUERY)
    row = cur.fetchone()
    print("done_count:", row[0])
    print("total_count:", row[1])
    print("realization_rate:", row[2])
    cur.close()
    conn.close()
