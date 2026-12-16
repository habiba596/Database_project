-- Step 1: USER1 locks a row (no COMMIT)
UPDATE USER1.Orders 
SET Status = 'SERVED' 
WHERE OrderID = 1;

-- Step 2: USER2 tries to update the same row (will wait)
UPDATE USER1.Orders 
SET Status = 'CANCELLED' 
WHERE OrderID = 1;

-- Step 3: SYSTEM monitors the blocking
SELECT 
    s1.username AS "Waiting User",
    s1.sid AS "Waiting SID",
    s1.serial# AS "Waiting Serial#",
    s2.username AS "Blocking User",
    s2.sid AS "Blocking SID",
    s2.serial# AS "Blocking Serial#",
    s1.event AS "Wait Event"
FROM v$session s1, v$session s2
WHERE s1.blocking_session = s2.sid
  AND s1.username IS NOT NULL
  AND s2.username IS NOT NULL;

-- Step 4: USER1 commits to release the lock
COMMIT;

-- DEADLOCK DEMONSTRATION (Part j)

-- Step 1: USER1 locks row A in Orders
UPDATE USER1.Orders 
SET Status = 'SERVED' 
WHERE OrderID = 2;

-- Step 2: USER2 locks row R in MenuItems
UPDATE USER1.MenuItems 
SET IsAvailable = 0 
WHERE ItemID = 1;

-- Step 3: USER1 tries to lock row R (will wait)
UPDATE USER1.MenuItems 
SET Price = 13.99 
WHERE ItemID = 1;

-- Step 4: USER2 tries to lock row A (DEADLOCK!)
UPDATE USER1.Orders 
SET Total = 30.00 
WHERE OrderID = 2;

-- Step 5: Both sessions rollback
ROLLBACK;