DROP TABLE IF EXISTS public.application_users_dm;

CREATE TABLE IF NOT EXISTS public.application_users_dm (
    id                              bigint GENERATED ALWAYS AS IDENTITY,
    login                           VARCHAR(32) NOT NULL,
    fullname                        TEXT not NULL,
    age                             SMALLINT NOT NULL CHECK (age > 14),
    created_date                    DATE NOT NULL,
    last_visit_date                 TIMESTAMPTZ NOT NULL,
    subscription                    boolean NOT NULL,
    avg_time_in_app_hh              NUMERIC(10,1) NOT NULL CHECK (avg_time_in_app_hh > 0),
    day_max_time_in_the_app         SMALLINT NOT NULL 
        CHECK (day_max_time_in_the_app >= 0 AND day_max_time_in_the_app <= 8),
    activity_percentage             NUMERIC(10,1) NOT NULL CHECK (activity_percentage > 0),
    CONSTRAINT application_users_dm_pk PRIMARY KEY (id)
);


Попробуйте переписать SQL-запрос в запрос в форме CTE.
Старый запрос:

SELECT AVG(B.salary) as avg_salary,
    B.department as department
FROM personal_data AS A 
INNER JOIN hr_data AS B ON A.employee_id = B.employee_id
WHERE A.age < 35 AND B.work_experience < 5
GROUP BY B.department; 

Разделите этот запрос на три части:

    Первая часть получает информацию только из таблицы hr_data с учётом опыта работы (work_experience).
    Вторая часть получает информацию только из таблицы personal_data с учётом возраста (age).
    Третья часть объединяет данные из двух предыдущих и выдаёт результат группировки по отделам (department) и агрегации среднего по зарплате (salary).

    WITH 
hr AS (
-- первая часть получает информацию только из таблицы hr_data с учётом опыта работы (work_experience)
), 
personal AS (
-- вторая часть получает информацию только из таблицы personal_data с учётом возраста (age)
)
-- третья часть объединяет данные из двух предыдущих и выдаёт результат группировки по отделам (department) и агрегации среднего по зарплате (salary)
;