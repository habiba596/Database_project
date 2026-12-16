CREATE SEQUENCE menuitem_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE customer_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE order_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE order_log_seq START WITH 1 INCREMENT BY 1;
----------------------
CREATE TABLE MenuItems 
(
    ItemID NUMBER PRIMARY KEY,
    Name VARCHAR2(100) NOT NULL,
    Category VARCHAR2(50) NOT NULL,
    Price NUMBER(10,2) NOT NULL CHECK (Price > 0),
    IsAvailable NUMBER(1) NOT NULL CHECK (IsAvailable IN (0, 1))
);
----------------------
CREATE TABLE Customers 
(
    CustomerID NUMBER PRIMARY KEY,
    Name VARCHAR2(100) NOT NULL,
    Phone VARCHAR2(20) NOT NULL UNIQUE
);
----------------------
CREATE TABLE Orders 
(
    OrderID NUMBER PRIMARY KEY,
    ItemID NUMBER NOT NULL,
    CustomerID NUMBER NOT NULL,
    OrderDate DATE NOT NULL,
    Quantity NUMBER NOT NULL CHECK (Quantity > 0),
    Total NUMBER(10,2) NOT NULL CHECK (Total > 0),
    Status VARCHAR2(20) NOT NULL CHECK (Status IN ('PLACED', 'SERVED', 'CANCELLED')),
    CONSTRAINT fk_orders_item FOREIGN KEY (ItemID) REFERENCES MenuItems(ItemID),
    CONSTRAINT fk_orders_customer FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
----------------------
CREATE TABLE Orders_LOG 
(
    LogID NUMBER PRIMARY KEY,
    OrderID NUMBER NOT NULL,
    ActionType VARCHAR2(10) NOT NULL CHECK (ActionType IN ('INSERT', 'UPDATE')),
    ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP
);
----------------------
INSERT INTO MenuItems VALUES (menuitem_seq.NEXTVAL, 'Margherita Pizza', 'Pizza', 12.99, 1);
INSERT INTO MenuItems VALUES (menuitem_seq.NEXTVAL, 'Pepperoni Pizza', 'Pizza', 14.99, 1);
INSERT INTO MenuItems VALUES (menuitem_seq.NEXTVAL, 'Caesar Salad', 'Salads', 8.50, 1);
INSERT INTO MenuItems VALUES (menuitem_seq.NEXTVAL, 'Spaghetti', 'Pasta', 11.00, 0); 
INSERT INTO MenuItems VALUES (menuitem_seq.NEXTVAL, 'Tiramisu', 'Desserts', 6.50, 1);
----------------------
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Whitney Houston', '1234567890');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Michael Jackson', '0987654321');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Kelly Clarkson', '1122334455');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Kendrick Lamar', '5566778899');
INSERT INTO Customers VALUES (customer_seq.NEXTVAL, 'Alicia Keys', '9988776655');
----------------------
GRANT CREATE SESSION TO USER2;
GRANT SELECT ON Orders TO USER2;
GRANT SELECT ON MenuItems TO USER2 WITH GRANT OPTION;
GRANT UPDATE,INSERT ON Orders TO USER2;
GRANT UPDATE ON MenuItems to USER2;
GRANT SELECT ON order_seq TO USER2;
GRANT EXECUTE ON PLACE_ORDER TO USER2;
----------------------
CREATE OR REPLACE FUNCTION FN_AVG_ORDER_TOTAL_BY_CATEGORY (
    p_category IN "USER1".MenuItems.Category%TYPE
)
RETURN NUMBER
IS
    v_average NUMBER;
BEGIN
    SELECT NVL(AVG(o.Total), 0)
    INTO v_average
    FROM "USER1".Orders o
    JOIN "USER1".MenuItems m
        ON m.ItemID = o.ItemID
    WHERE m.Category = p_category
      AND o.Status <> 'CANCELLED';

    RETURN v_average;
END FN_AVG_ORDER_TOTAL_BY_CATEGORY;
----------------------
CREATE OR REPLACE FUNCTION FN_CUSTOMER_TOTAL_SPENDING (
    p_customer_id IN Customers.CustomerID%TYPE
)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(o.Total), 0)
    INTO v_total
    FROM Orders o
    WHERE o.CustomerID = p_customer_id
      AND o.Status <> 'CANCELLED';

    RETURN v_total;
END FN_CUSTOMER_TOTAL_SPENDING;
----------------------
CREATE OR REPLACE FUNCTION FN_MOST_ORDERED_ITEM
RETURN VARCHAR2
IS
    max_quantity NUMBER := 0;
    best_item_id NUMBER;
    best_item_name MenuItems.Name%TYPE;

    CURSOR item_cursor IS
        SELECT m.ItemID, m.Name, SUM(o.Quantity) AS total_quantity
        FROM MenuItems m, Orders o
        WHERE m.ItemID = o.ItemID
          AND o.Status <> 'CANCELLED'
        GROUP BY m.ItemID, m.Name;
BEGIN
    FOR item_row IN item_cursor LOOP
        IF item_row.total_quantity > max_quantity THEN
            max_quantity := item_row.total_quantity;
            best_item_id := item_row.ItemID;
            best_item_name := item_row.Name;

        ELSIF item_row.total_quantity = max_quantity
          AND item_row.ItemID < best_item_id THEN
            best_item_id := item_row.ItemID;
            best_item_name := item_row.Name;
        END IF;
    END LOOP;

    RETURN best_item_name;
END FN_MOST_ORDERED_ITEM;
----------------------
SELECT m.Category,
        COUNT(o.OrderID) AS NumberOfOrders,
        NVL(SUM(o.Total), 0) AS TotalSales
FROM MenuItems m, Orders o
WHERE m.ItemID = o.ItemID
  AND o.Status <> 'CANCELLED'
GROUP BY m.Category
ORDER BY TotalSales DESC;
----------------------
SELECT DISTINCT Category FROM MenuItems;

SELECT CustomerID, Name FROM "USER1".Customers;

SELECT FN_AVG_ORDER_TOTAL_BY_CATEGORY('Pizza') FROM dual;

SELECT FN_CUSTOMER_TOTAL_SPENDING(2) FROM dual;

SELECT FN_MOST_ORDERED_ITEM() FROM dual;


commit;

