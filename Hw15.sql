
-- HW15: профилирование

SHOW CREATE TABLE nyc_taxi.trips;


-- Запрос 1: WHERE НЕ использует колонки PRIMARY KEY
-- Выполнение с query_id:
--   clickhouse-client --query_id hw15_non_pk --query "SELECT count() FROM nyc_taxi.trips WHERE passenger_count = 2"
-- В логах искать: query_id = hw15_non_pk

EXPLAIN indexes = 1 SELECT count() FROM nyc_taxi.trips WHERE passenger_count = 2

-- Строка завершения запроса в system.query_log
SELECT
    query_id,
    type,
    query_start_time,
    query_duration_ms,
    read_rows,
    read_bytes,
    query
FROM system.query_log
WHERE query_id = 'hw15_non_pk'
  AND type = 'QueryFinish'
ORDER BY query_start_time DESC
LIMIT 1;

-- Счётчики, связанные с использованием первичного индекса (после QueryFinish)
SELECT
    ProfileEvents['SelectQueriesWithPrimaryKeyUsage']           AS SelectQueriesWithPrimaryKeyUsage,
    ProfileEvents['FilteringMarksWithPrimaryKeyMicroseconds'] AS FilteringMarksWithPrimaryKeyMicroseconds
FROM system.query_log
WHERE query_id = 'hw15_non_pk'
  AND type = 'QueryFinish'
ORDER BY query_start_time DESC
LIMIT 1;

-- Запрос 2: WHERE по колонкам PRIMARY KEY (pickup_datetime, dropoff_datetime)
-- clickhouse-client:
--   clickhouse-client --query_id hw15_pk --query "SELECT count() FROM nyc_taxi.trips WHERE pickup_datetime >= toDateTime('2015-07-01 00:00:00') AND pickup_datetime < toDateTime('2015-07-02 00:00:00') AND dropoff_datetime >= toDateTime('2015-07-01 00:00:00') AND dropoff_datetime < toDateTime('2015-07-02 00:00:00')"
-- В логах искать: query_id = hw15_pk

EXPLAIN indexes = 1
SELECT count()
FROM nyc_taxi.trips
WHERE pickup_datetime >= toDateTime('2015-07-01 00:00:00')
  AND pickup_datetime < toDateTime('2015-07-02 00:00:00')
  AND dropoff_datetime >= toDateTime('2015-07-01 00:00:00')
  AND dropoff_datetime < toDateTime('2015-07-02 00:00:00');

SELECT
    query_id,
    type,
    query_start_time,
    query_duration_ms,
    read_rows,
    read_bytes,
    query
FROM system.query_log
WHERE query_id = 'hw15_pk'
  AND type = 'QueryFinish'
ORDER BY query_start_time DESC
LIMIT 1;

SELECT
    ProfileEvents['SelectQueriesWithPrimaryKeyUsage']           AS SelectQueriesWithPrimaryKeyUsage,
    ProfileEvents['FilteringMarksWithPrimaryKeyMicroseconds'] AS FilteringMarksWithPrimaryKeyMicroseconds
FROM system.query_log
WHERE query_id = 'hw15_pk'
  AND type = 'QueryFinish'
ORDER BY query_start_time DESC
LIMIT 1;

select *
FROM system.query_log
WHERE query_id = 'hw15_pk'

