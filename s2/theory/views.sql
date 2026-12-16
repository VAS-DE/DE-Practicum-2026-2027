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

DROP TABLE IF EXISTS dwh.load_dates_craftsman_report_datamart;

CREATE TABLE IF NOT EXISTS dwh.load_dates_craftsman_report_datamart (
    id              bigint GENERATED ALWAYS as IDENTITY,
    load_dttm       date not null,
    CONSTRAINT      load_dates_craftsman_report_datamart_pk PRIMARY KEY (id)
);

