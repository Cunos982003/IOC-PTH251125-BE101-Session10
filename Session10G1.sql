set search_path to session9_3;
CREATE TABLE employees(
    id SERIAL PRIMARY KEY ,
    name varchar(100) NOT NULL ,
    position varchar(50) NOT NULL ,
    salary numeric(10,2)
);
CREATE TABLE employees_log (
                               log_id SERIAL PRIMARY KEY,
                               employee_id INT,
                               operation VARCHAR(10),
                               old_data JSONB,
                               new_data JSONB,
                               change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION employees_audit_trigger()
RETURNS TRIGGER AS $$
    BEGIN
        IF TG_OP = 'INSERT' THEN
            INSERT INTO employees_log(employee_id, operation, old_data, new_data, change_time)
            VALUES (NEW.id, 'INSERT', NULL, row_to_json(new),CURRENT_TIMESTAMP);
            RETURN NEW;

        ELSIF TG_OP = 'UPDATE' then
            INSERT INTO employees_log (employee_id, operation, old_data, new_data, change_time)
            values (NEW.id,'UPDATE', row_to_json(old),row_to_json(new), current_timestamp);
            RETURN NEW;

        ELSIF TG_OP = 'DELETE' then
                INSERT INTO employees_log (employee_id, operation, old_data, new_data, change_time)
            values (OLD.id,'DELETE', row_to_json(old),NULL, current_timestamp);
                RETURN OLD;

        end if;
    end;
    $$ language plpgsql;

CREATE TRIGGER trg_employee_audit
    AFTER INSERT OR UPDATE OR DELETE
    ON employees
    FOR EACH ROW
EXECUTE FUNCTION employees_audit_trigger();

INSERT INTO employees (name, position, salary)
VALUES ('Nguyen Van A', 'Developer', 1500);

UPDATE employees
SET position = 'HR', salary = '10000'
WHERE id = 3;

DELETE FROM employees
where name = 'Nguyen Van A';

SELECT * FROM employees_log;

