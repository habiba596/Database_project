SET SERVEROUTPUT ON;
SET LINESIZE 200;

DECLARE
    v_label VARCHAR2(30);
BEGIN
    DBMS_OUTPUT.PUT_LINE('================ ORDERS REPORT ================');

    FOR rec IN (
        SELECT o.OrderID,
               c.Name     AS CustomerName,
               m.Name     AS ItemName,
               m.Category AS Category,
               o.OrderDate,
               o.Quantity,
               o.Total,
               o.Status
        FROM Orders o
        JOIN Customers c ON c.CustomerID = o.CustomerID
        JOIN MenuItems m ON m.ItemID = o.ItemID
        ORDER BY o.OrderID
    ) LOOP

        IF rec.Status = 'PLACED' THEN
            v_label := 'In kitchen';
        ELSIF rec.Status = 'SERVED' THEN
            v_label := 'Served to customer';
        ELSIF rec.Status = 'CANCELLED' THEN
            v_label := 'Order cancelled';
        ELSE
            v_label := 'Unknown status';
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Order #' || rec.OrderID ||
            ' | Customer: ' || rec.CustomerName ||
            ' | Item: ' || rec.ItemName ||
            ' | Category: ' || rec.Category ||
            ' | Date: ' || TO_CHAR(rec.OrderDate, 'DD-MON-YYYY HH24:MI') ||
            ' | Qty: ' || rec.Quantity ||
            ' | Total: ' || TO_CHAR(rec.Total, 'FM9990.00') ||
            ' | Status: ' || rec.Status ||
            ' -> ' || v_label
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('================ END OF REPORT ================');
END;
/

CREATE OR REPLACE VIEW V_Orders_DETAILS AS
SELECT o.OrderID,
       c.Name     AS CustomerName,
       m.Name     AS ItemName,
       m.Category AS Category,
       o.OrderDate,
       o.Quantity,
       o.Total,
       o.Status
FROM Orders o
JOIN Customers c ON c.CustomerID = o.CustomerID
JOIN MenuItems m ON m.ItemID = o.ItemID;

CREATE OR REPLACE VIEW V_Orders_SUMMARY AS
SELECT m.Category,
       COUNT(o.OrderID)       AS NumberOfOrders,
       NVL(SUM(o.Total), 0)   AS TotalOfOrders
FROM Orders o
JOIN MenuItems m ON m.ItemID = o.ItemID
WHERE o.Status <> 'CANCELLED'
GROUP BY m.Category;

SELECT * FROM V_Orders_DETAILS ORDER BY OrderID;

SELECT * FROM V_Orders_SUMMARY ORDER BY TotalOfOrders DESC;
