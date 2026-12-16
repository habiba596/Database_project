CREATE OR REPLACE PROCEDURE PLACE_ORDER
(
    p_item_id IN NUMBER,
    p_customer_id IN NUMBER,
    p_quantity IN NUMBER
)
IS
    v_available MenuItems.IsAvailable%TYPE;
    v_price MenuItems.Price%TYPE;
BEGIN

    IF p_quantity <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Quantity must be greater than zero'
        );
    END IF;

    SELECT IsAvailable, Price
    INTO v_available, v_price
    FROM MenuItems
    WHERE ItemID = p_item_id;

    IF v_available = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'This menu item is not available'
        );
    END IF;

    INSERT INTO Orders
    (
        OrderID,
        ItemID,
        CustomerID,
        OrderDate,
        Quantity,
        Total,
        Status
    )
    VALUES
    (
        order_seq.NEXTVAL,
        p_item_id,
        p_customer_id,
        SYSDATE,
        p_quantity,
        p_quantity * v_price,
        'PLACED'
    );

    DBMS_OUTPUT.PUT_LINE('Order created successfully!');
    DBMS_OUTPUT.PUT_LINE('Total = ' || (p_quantity * v_price));

END;
/
SET SERVEROUTPUT ON;

BEGIN
    PLACE_ORDER(1, 1, 2);
    COMMIT;
END;
/
BEGIN
    PLACE_ORDER(4, 1, 2);
END;
/
