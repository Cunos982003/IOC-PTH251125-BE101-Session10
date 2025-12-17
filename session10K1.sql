set search_path to session9_1;
CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          price NUMERIC(10,2) NOT NULL,
                          last_modified TIMESTAMP
);

CREATE OR REPLACE FUNCTION update_last_modified()
RETURNS TRIGGER AS $$
    BEGIN
        new.last_modified := CURRENT_TIMESTAMP;
        RETURN NEW;
    end;
    $$ language plpgsql;

CREATE TRIGGER trg_update_last_modified
BEFORE Insert on products
FOR EACH ROW
EXECUTE FUNCTION update_last_modified()
