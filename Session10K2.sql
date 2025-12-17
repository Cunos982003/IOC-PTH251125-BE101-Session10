set search_path to session9_2;
CREATE TABLE customers (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           credit_limit NUMERIC(12,2) NOT NULL
);
CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        customer_id INT REFERENCES customers(id),
                        order_amount NUMERIC(12,2) NOT NULL
);

INSERT INTO customers (name, credit_limit)
VALUES
    ('Nguyen Van A', 5000),
    ('Tran Thi B', 3000);
INSERT INTO orders (customer_id, order_amount)
VALUES
    (1, 2000),
    (1, 2500);


CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
    DECLARE
    total_orders NUMERIC(12,2);
    customer_limit NUMERIC(12,2);
        BEGIN
SELECT credit_limit
       INTO customer_limit
        FROM customers
        WHERE id = NEW.customer_id;

IF customer_limit is NULL THEN
    RAISE EXCEPTION 'Customer % not found', NEW.customer_id;
end if;

SELECT COALESCE(SUM(order_amount),0)
INTO total_orders
        FROM orders
        WHERE customer_id = NEW.customer_id;

IF total_orders + NEW.order_amount > customer_limit THEN
    RAISE EXCEPTION 'Credit limit exceeded: current = %, new order = %, limit = %',
        total_orders, NEW.order_amount, customer_limit;
end if;

RETURN NEW;
    end;
    $$ language plpgsql;

CREATE TRIGGER trg_check_credit
    BEFORE INSERT ON orders
    FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

SELECT * from check_credit_limit();

INSERT INTO orders (customer_id, order_amount)
VALUES
    (1, 500);
INSERT INTO orders (customer_id, order_amount)
VALUES
    (1, 1000);
