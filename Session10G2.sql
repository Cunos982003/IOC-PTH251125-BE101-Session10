set search_path to session9_4;
CREATE TABLE products(
                          id SERIAL PRIMARY KEY ,
                          name varchar(100) NOT NULL ,
                          stock int
);
CREATE TABLE orders(
    id SERIAL PRIMARY KEY ,
    product_id INT references products(id),
    quantity int
);

CREATE OR REPLACE FUNCTION order_update_trigger()
    RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
      UPDATE products
      SET stock = stock - NEW.quantity
      WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' then
        UPDATE products
        SET stock = stock + OLD.quantity - NEW.quantity
        WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' then
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;
        RETURN OLD;

    end if;
end;
$$ language plpgsql;

CREATE TRIGGER trg_order_update
    AFTER INSERT OR UPDATE OR DELETE
    ON orders
    FOR EACH ROW
EXECUTE FUNCTION order_update_trigger();

INSERT INTO products (name, stock)
VALUES
    ('Laptop', 50),
    ('Mouse', 100);

INSERT INTO orders(product_id, quantity)
VALUES (1, 20);

UPDATE orders
SET quantity = 10
WHERE id = 1;

DELETE FROM orders
WHERE id = 1;


