CREATE OR REPLACE TRIGGER TRG_ORDERS_LOG
AFTER INSERT OR UPDATE ON Orders
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO Orders_LOG
        (LogID, OrderID, ActionType, ActionTime)
        VALUES
        (order_log_seq.NEXTVAL, :NEW.OrderID, 'INSERT', SYSTIMESTAMP);

    ELSIF UPDATING THEN
        INSERT INTO Orders_LOG
        (LogID, OrderID, ActionType, ActionTime)
        VALUES
        (order_log_seq.NEXTVAL, :NEW.OrderID, 'UPDATE', SYSTIMESTAMP);
    END IF;
END;
/
INSERT INTO Orders
VALUES (order_seq.NEXTVAL, 1, 1, SYSDATE, 2, 25.98, 'PLACED');

COMMIT;
UPDATE Orders
SET Status = 'SERVED'
WHERE OrderID = (SELECT MAX(OrderID) FROM Orders);

COMMIT;
SELECT * FROM Orders_LOG
ORDER BY LogID;