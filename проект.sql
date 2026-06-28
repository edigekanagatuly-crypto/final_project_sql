#список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, 
#средний чек за период с 01.06.2015 по 01.06.2016, средняя сумма покупок за месяц, количество всех операций по клиенту за период;
#информацию в разрезе месяцев:

SELECT
    ID_client,
    AVG(check_sum) AS avg_check,
    SUM(check_sum) / 12 AS avg_sum_month
FROM (
    SELECT
        ID_client,
        ID_check,
        SUM(Sum_payment) AS check_sum
    FROM transactions
    WHERE data_new >= '2015-06-01'
      AND data_new < '2016-05-01'
    GROUP BY ID_client, ID_check
) t
GROUP BY ID_client;
#средняя сумма чека в месяц;
SELECT
    DATE_FORMAT(data_new, '%Y-%m') AS month,
    AVG(Sum_payment) AS avg_check
FROM transactions
GROUP BY DATE_FORMAT(data_new, '%Y-%m');
#среднее количество операций в месяц;
SELECT
    DATE_FORMAT(data_new, '%Y-%m') AS month,
    COUNT(*) AS operations
FROM transactions
GROUP BY DATE_FORMAT(data_new, '%Y-%m')
ORDER BY month;
#среднее количество клиентов, которые совершали операции;
SELECT AVG(client_count) AS avg_clients_month
FROM (
    SELECT
        DATE_FORMAT(data_new, '%Y-%m') AS month,
        COUNT(DISTINCT ID_client) AS client_count
    FROM transactions
    WHERE data_new >= '2015-06-01'
      AND data_new < '2016-06-01'
    GROUP BY DATE_FORMAT(data_new, '%Y-%m')
) t;

#долю от общего количества операций за год и долю в месяц от общей суммы операций;
SELECT
    DATE_FORMAT(data_new, '%Y-%m') AS month,
    COUNT(*) AS operations,
    COUNT(*) /
    (SELECT COUNT(*)
     FROM transactions
     WHERE data_new >= '2015-06-01'
       AND data_new < '2016-06-01') AS operation_share
FROM transactions
WHERE data_new >= '2015-06-01'
  AND data_new < '2016-06-01'
GROUP BY DATE_FORMAT(data_new, '%Y-%m')
ORDER BY month;

SELECT
    DATE_FORMAT(data_new, '%Y-%m') AS month,
    SUM(sum_payment) AS month_sum,
    SUM(sum_payment) /
    (SELECT SUM(sum_payment)
     FROM transactions
     WHERE data_new >= '2015-06-01'
       AND data_new < '2016-06-01') AS sum_share
FROM transactions
WHERE data_new >= '2015-06-01'
  AND data_new < '2016-06-01'
GROUP BY DATE_FORMAT(data_new, '%Y-%m')
ORDER BY month;

#вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
SELECT
    DATE_FORMAT(t.data_new, '%Y-%m') AS month,
    c.Gender,
    COUNT(*) AS operations,
    ROUND(
        COUNT(*) * 100 /
        SUM(COUNT(*)) OVER(PARTITION BY DATE_FORMAT(t.data_new, '%Y-%m')),
        2
    ) AS operations_pct,
    SUM(t.sum_payment) AS total_sum,
    ROUND(
        SUM(t.sum_payment) * 100 /
        SUM(SUM(t.sum_payment)) OVER(PARTITION BY DATE_FORMAT(t.data_new, '%Y-%m')),
        2
    ) AS spending_pct
FROM transactions t
JOIN customer c
    ON t.ID_client = c.ID_client
GROUP BY DATE_FORMAT(t.data_new, '%Y-%m'), c.Gender
ORDER BY month, c.Gender;

#возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, с параметрами сумма и 
#количество операций за весь период, и поквартально - средние показатели и %.
SELECT
    age_group,
    quarter,
    COUNT(*) AS operations,
    SUM(sum_payment) AS total_sum,
    AVG(sum_payment) AS avg_operation
FROM (
    SELECT
        t.sum_payment,
        CONCAT(YEAR(t.data_new), '-Q', QUARTER(t.data_new)) AS quarter,
        CASE
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age BETWEEN 0 AND 9 THEN '0-9'
            WHEN c.Age BETWEEN 10 AND 19 THEN '10-19'
            WHEN c.Age BETWEEN 20 AND 29 THEN '20-29'
            WHEN c.Age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.Age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.Age BETWEEN 50 AND 59 THEN '50-59'
            ELSE '60+'
        END AS age_group
    FROM transactions t
    JOIN customer c
        ON t.ID_client = c.ID_client
) q
GROUP BY age_group, quarter;