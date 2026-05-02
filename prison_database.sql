-- ============================================================
--  PRISON MANAGEMENT DATABASE SYSTEM
--  UCS310 - Database Management Systems
--  Group 2C44 | Thapar Institute of Engineering & Technology
-- ============================================================

-- ============================================================
-- SECTION 1: DDL - CREATE TABLES
-- ============================================================

-- Drop tables in reverse dependency order (if they exist)
CREATE DATABASE IF NOT EXISTS prison_db;
USE prison_db;
DROP TABLE IF EXISTS INCIDENT;
DROP TABLE IF EXISTS VISIT;
DROP TABLE IF EXISTS VISITOR;
DROP TABLE IF EXISTS INMATE;
DROP TABLE IF EXISTS CRIME;
DROP TABLE IF EXISTS CELL;
DROP TABLE IF EXISTS STAFF;

-- 1. STAFF Table
CREATE TABLE STAFF (
    Staff_ID     VARCHAR(10)  PRIMARY KEY,
    Name         VARCHAR(100) NOT NULL,
    Role         VARCHAR(50)  NOT NULL,
    Shift        VARCHAR(20)  CHECK (Shift IN ('Morning', 'Evening', 'Night'))
);

-- 2. CELL Table
CREATE TABLE CELL (
    Cell_No      VARCHAR(10)  PRIMARY KEY,
    Block        VARCHAR(10)  NOT NULL,
    Capacity     INT          NOT NULL CHECK (Capacity > 0),
    Staff_ID     VARCHAR(10),
    FOREIGN KEY (Staff_ID) REFERENCES STAFF(Staff_ID)
        ON DELETE SET NULL
        ON UPDATE CASCADE
);

-- 3. CRIME Table
CREATE TABLE CRIME (
    Crime_ID     VARCHAR(10)  PRIMARY KEY,
    Type         VARCHAR(100) NOT NULL,
    Description  TEXT
);

-- 4. INMATE Table
CREATE TABLE INMATE (
    Inmate_ID         VARCHAR(10)  PRIMARY KEY,
    Name              VARCHAR(100) NOT NULL,
    Date_of_Birth     DATE         NOT NULL,
    Gender            CHAR(1)      NOT NULL CHECK (Gender IN ('M', 'F', 'O')),
    Date_In           DATE         NOT NULL,
    Date_Out          DATE,
    Sentence_Duration INT,                   -- in months
    Crime_ID          VARCHAR(10),
    Cell_No           VARCHAR(10),
    FOREIGN KEY (Crime_ID) REFERENCES CRIME(Crime_ID)
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (Cell_No)  REFERENCES CELL(Cell_No)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CHECK (Date_Out IS NULL OR Date_Out >= Date_In)
);

-- 5. VISITOR Table
CREATE TABLE VISITOR (
    Visitor_ID   VARCHAR(10)  PRIMARY KEY,
    Name         VARCHAR(100) NOT NULL,
    Relationship VARCHAR(50)  NOT NULL,
    Contact      VARCHAR(15)  NOT NULL
);

-- 6. VISIT Table  (resolves M:N between INMATE and VISITOR)
CREATE TABLE VISIT (
    Visit_ID     VARCHAR(10)  PRIMARY KEY,
    Visit_Date   DATE         NOT NULL,
    Visit_Time   TIME         NOT NULL,
    Inmate_ID    VARCHAR(10)  NOT NULL,
    Visitor_ID   VARCHAR(10)  NOT NULL,
    FOREIGN KEY (Inmate_ID)  REFERENCES INMATE(Inmate_ID)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (Visitor_ID) REFERENCES VISITOR(Visitor_ID)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- 7. INCIDENT Table
CREATE TABLE INCIDENT (
    Incident_ID  VARCHAR(10)  PRIMARY KEY,
    Date         DATE         NOT NULL,
    Description  TEXT         NOT NULL,
    Inmate_ID    VARCHAR(10),
    Staff_ID     VARCHAR(10),
    FOREIGN KEY (Inmate_ID) REFERENCES INMATE(Inmate_ID)
        ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (Staff_ID)  REFERENCES STAFF(Staff_ID)
        ON DELETE SET NULL ON UPDATE CASCADE
);


-- ============================================================
-- SECTION 2: ALTER TABLE – Adding Extra Constraints
-- ============================================================

ALTER TABLE INMATE
    ADD COLUMN Status VARCHAR(20) DEFAULT 'Active'
    CHECK (Status IN ('Active', 'Released', 'Transferred'));

ALTER TABLE VISITOR
    ADD COLUMN Approved BOOLEAN DEFAULT TRUE;


-- ============================================================
-- SECTION 3: DML – INSERT Sample Data
-- ============================================================

-- STAFF
INSERT INTO STAFF VALUES ('S001', 'Rajiv Mehta',    'Warden',  'Morning');
INSERT INTO STAFF VALUES ('S002', 'Anita Sharma',   'Guard',   'Night');
INSERT INTO STAFF VALUES ('S003', 'Deepak Verma',   'Guard',   'Evening');
INSERT INTO STAFF VALUES ('S004', 'Pooja Nair',     'Medical', 'Morning');
INSERT INTO STAFF VALUES ('S005', 'Suresh Pandey',  'Guard',   'Morning');

-- CELL
INSERT INTO CELL VALUES ('C001', 'A', 4, 'S002');
INSERT INTO CELL VALUES ('C002', 'A', 4, 'S002');
INSERT INTO CELL VALUES ('C003', 'B', 2, 'S003');
INSERT INTO CELL VALUES ('C004', 'B', 4, 'S005');
INSERT INTO CELL VALUES ('C005', 'C', 2, 'S005');

-- CRIME
INSERT INTO CRIME VALUES ('CR001', 'Theft',     'Robbery of personal property valued above Rs.10,000');
INSERT INTO CRIME VALUES ('CR002', 'Assault',   'Physical attack causing grievous bodily harm');
INSERT INTO CRIME VALUES ('CR003', 'Fraud',     'Financial fraud and cheating under IPC Section 420');
INSERT INTO CRIME VALUES ('CR004', 'Murder',    'Culpable homicide amounting to murder under IPC 302');
INSERT INTO CRIME VALUES ('CR005', 'Smuggling', 'Illegal trafficking of prohibited substances');

-- INMATE
INSERT INTO INMATE (Inmate_ID, Name, Date_of_Birth, Gender, Date_In, Date_Out, Sentence_Duration, Crime_ID, Cell_No, Status)
VALUES ('I001', 'Arjun Rawat',    '1990-03-15', 'M', '2022-01-10', NULL,         36, 'CR001', 'C001', 'Active');
INSERT INTO INMATE (Inmate_ID, Name, Date_of_Birth, Gender, Date_In, Date_Out, Sentence_Duration, Crime_ID, Cell_No, Status)
VALUES ('I002', 'Kavya Iyer',     '1985-07-22', 'F', '2021-06-05', '2024-06-05', 36, 'CR003', 'C002', 'Released');
INSERT INTO INMATE (Inmate_ID, Name, Date_of_Birth, Gender, Date_In, Date_Out, Sentence_Duration, Crime_ID, Cell_No, Status)
VALUES ('I003', 'Mohd. Iqbal',    '1978-11-30', 'M', '2020-09-01', NULL,         84, 'CR004', 'C003', 'Active');
INSERT INTO INMATE (Inmate_ID, Name, Date_of_Birth, Gender, Date_In, Date_Out, Sentence_Duration, Crime_ID, Cell_No, Status)
VALUES ('I004', 'Sneha Gupta',    '1995-04-18', 'F', '2023-03-20', NULL,         24, 'CR002', 'C004', 'Active');
INSERT INTO INMATE (Inmate_ID, Name, Date_of_Birth, Gender, Date_In, Date_Out, Sentence_Duration, Crime_ID, Cell_No, Status)
VALUES ('I005', 'Ravi Shankar',   '1982-08-09', 'M', '2019-12-15', NULL,        120, 'CR005', 'C005', 'Active');

-- VISITOR
INSERT INTO VISITOR VALUES ('V001', 'Sunita Rawat',  'Wife',    '9876543210', TRUE);
INSERT INTO VISITOR VALUES ('V002', 'Amit Rawat',    'Brother', '9988776655', TRUE);
INSERT INTO VISITOR VALUES ('V003', 'Rekha Iyer',    'Mother',  '9123456789', TRUE);
INSERT INTO VISITOR VALUES ('V004', 'Zubair Iqbal',  'Son',     '9001122334', TRUE);
INSERT INTO VISITOR VALUES ('V005', 'Priya Gupta',   'Sister',  '9456781230', FALSE);

-- VISIT
INSERT INTO VISIT VALUES ('VS001', '2024-11-01', '10:30:00', 'I001', 'V001');
INSERT INTO VISIT VALUES ('VS002', '2024-11-05', '14:00:00', 'I001', 'V002');
INSERT INTO VISIT VALUES ('VS003', '2024-11-10', '11:00:00', 'I003', 'V004');
INSERT INTO VISIT VALUES ('VS004', '2024-11-15', '09:30:00', 'I004', 'V005');
INSERT INTO VISIT VALUES ('VS005', '2024-12-01', '15:00:00', 'I005', 'V001');

-- INCIDENT
INSERT INTO INCIDENT VALUES ('INC001', '2024-10-12', 'Fight between inmates in Block A',      'I001', 'S002');
INSERT INTO INCIDENT VALUES ('INC002', '2024-10-25', 'Attempted escape from Block B',         'I003', 'S003');
INSERT INTO INCIDENT VALUES ('INC003', '2024-11-03', 'Inmate refused food and medical check', 'I004', 'S004');
INSERT INTO INCIDENT VALUES ('INC004', '2024-11-20', 'Contraband found in Block C',           'I005', 'S005');
INSERT INTO INCIDENT VALUES ('INC005', '2024-12-05', 'Verbal altercation with guard',         'I001', 'S002');


-- ============================================================
-- SECTION 4: UPDATE & DELETE (DML)
-- ============================================================

-- Update release date for a transferred inmate
UPDATE INMATE
SET Status = 'Transferred', Date_Out = '2025-01-01'
WHERE Inmate_ID = 'I005';

-- Update staff shift
UPDATE STAFF
SET Shift = 'Morning'
WHERE Staff_ID = 'S003';

-- Revoke visitor approval
UPDATE VISITOR
SET Approved = FALSE
WHERE Visitor_ID = 'V004';

-- Delete a specific visit record (cancelled visit)
DELETE FROM VISIT
WHERE Visit_ID = 'VS005';


-- ============================================================
-- SECTION 5: SELECT QUERIES
-- ============================================================

-- Q1: List all active inmates with their crime type and cell block
SELECT I.Inmate_ID, I.Name, I.Gender, C.Type AS Crime, CL.Block, CL.Cell_No
FROM   INMATE I
JOIN   CRIME  C  ON I.Crime_ID = C.Crime_ID
JOIN   CELL   CL ON I.Cell_No  = CL.Cell_No
WHERE  I.Status = 'Active'
ORDER  BY CL.Block, I.Name;

-- Q2: Count of inmates per block
SELECT CL.Block, COUNT(I.Inmate_ID) AS Total_Inmates
FROM   CELL   CL
LEFT JOIN INMATE I ON I.Cell_No = CL.Cell_No AND I.Status = 'Active'
GROUP BY CL.Block
ORDER BY CL.Block;

-- Q3: All visits along with inmate and visitor names
SELECT VS.Visit_ID, VS.Visit_Date, VS.Visit_Time,
       I.Name  AS Inmate_Name,
       V.Name  AS Visitor_Name,
       V.Relationship
FROM   VISIT   VS
JOIN   INMATE  I ON VS.Inmate_ID  = I.Inmate_ID
JOIN   VISITOR V ON VS.Visitor_ID = V.Visitor_ID
ORDER  BY VS.Visit_Date DESC;

-- Q4: Incidents handled by each staff member
SELECT S.Name AS Staff_Name, S.Role, COUNT(INC.Incident_ID) AS Incidents_Handled
FROM   STAFF    S
LEFT JOIN INCIDENT INC ON INC.Staff_ID = S.Staff_ID
GROUP BY S.Staff_ID, S.Name, S.Role
ORDER BY Incidents_Handled DESC;

-- Q5: Inmates with more than one incident (subquery)
SELECT I.Inmate_ID, I.Name, I.Status,
       (SELECT COUNT(*) FROM INCIDENT INC WHERE INC.Inmate_ID = I.Inmate_ID) AS Incident_Count
FROM   INMATE I
WHERE  (SELECT COUNT(*) FROM INCIDENT INC WHERE INC.Inmate_ID = I.Inmate_ID) > 1;

-- Q6: Average sentence duration per crime type
SELECT C.Type AS Crime_Type,
       AVG(I.Sentence_Duration) AS Avg_Sentence_Months,
       COUNT(I.Inmate_ID)       AS Total_Inmates
FROM   CRIME  C
JOIN   INMATE I ON I.Crime_ID = C.Crime_ID
GROUP BY C.Crime_ID, C.Type
ORDER BY Avg_Sentence_Months DESC;

-- Q7: Cells that are at or over capacity
SELECT CL.Cell_No, CL.Block, CL.Capacity,
       COUNT(I.Inmate_ID) AS Current_Occupancy
FROM   CELL   CL
LEFT JOIN INMATE I ON I.Cell_No = CL.Cell_No AND I.Status = 'Active'
GROUP BY CL.Cell_No, CL.Block, CL.Capacity
HAVING COUNT(I.Inmate_ID) >= CL.Capacity;

-- Q8: Inmates who have never had a visitor
SELECT I.Inmate_ID, I.Name, I.Status
FROM   INMATE I
WHERE  I.Inmate_ID NOT IN (SELECT DISTINCT Inmate_ID FROM VISIT);

-- Q9: List all incidents in November 2024 with inmate and staff details
SELECT INC.Incident_ID, INC.Date, INC.Description,
       I.Name  AS Inmate_Name,
       S.Name  AS Staff_Name,
       S.Role
FROM   INCIDENT INC
JOIN   INMATE   I ON INC.Inmate_ID = I.Inmate_ID
JOIN   STAFF    S ON INC.Staff_ID  = S.Staff_ID
WHERE  INC.Date BETWEEN '2024-11-01' AND '2024-11-30'
ORDER  BY INC.Date;

-- Q10: Staff assigned to cells with their block details
SELECT S.Staff_ID, S.Name, S.Role, S.Shift,
       CL.Cell_No, CL.Block, CL.Capacity
FROM   STAFF S
JOIN   CELL  CL ON CL.Staff_ID = S.Staff_ID
ORDER  BY CL.Block;


-- ============================================================
-- SECTION 6: VIEWS
-- ============================================================

-- View 1: Active Inmate Summary
CREATE OR REPLACE VIEW vw_Active_Inmates AS
SELECT I.Inmate_ID, I.Name, I.Gender,
       TIMESTAMPDIFF(YEAR, I.Date_of_Birth, CURDATE()) AS Age,
       I.Date_In, I.Sentence_Duration,
       C.Type  AS Crime_Type,
       CL.Cell_No, CL.Block,
       S.Name  AS Supervising_Guard
FROM   INMATE I
JOIN   CRIME  C  ON I.Crime_ID  = C.Crime_ID
JOIN   CELL   CL ON I.Cell_No   = CL.Cell_No
JOIN   STAFF  S  ON CL.Staff_ID = S.Staff_ID
WHERE  I.Status = 'Active';

-- View 2: Incident Log Report
CREATE OR REPLACE VIEW vw_Incident_Report AS
SELECT INC.Incident_ID, INC.Date,
       I.Name  AS Inmate,
       S.Name  AS Reported_By,
       S.Role,
       INC.Description
FROM   INCIDENT INC
LEFT JOIN INMATE I ON INC.Inmate_ID = I.Inmate_ID
LEFT JOIN STAFF  S ON INC.Staff_ID  = S.Staff_ID
ORDER  BY INC.Date DESC;

-- Query the views
SELECT * FROM vw_Active_Inmates;
SELECT * FROM vw_Incident_Report;


-- ============================================================
-- SECTION 7: PL/SQL – STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Procedure 1: Admit a new inmate
CREATE PROCEDURE sp_AdmitInmate(
    IN p_Inmate_ID        VARCHAR(10),
    IN p_Name             VARCHAR(100),
    IN p_DOB              DATE,
    IN p_Gender           CHAR(1),
    IN p_Date_In          DATE,
    IN p_Sentence_Months  INT,
    IN p_Crime_ID         VARCHAR(10),
    IN p_Cell_No          VARCHAR(10)
)
BEGIN
    DECLARE v_Capacity INT;
    DECLARE v_Occupied INT;

    -- Check cell capacity before admission
    SELECT Capacity INTO v_Capacity FROM CELL WHERE Cell_No = p_Cell_No;
    SELECT COUNT(*) INTO v_Occupied FROM INMATE
        WHERE Cell_No = p_Cell_No AND Status = 'Active';

    IF v_Occupied >= v_Capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cell is at full capacity. Cannot admit inmate.';
    ELSE
        INSERT INTO INMATE (Inmate_ID, Name, Date_of_Birth, Gender,
                            Date_In, Sentence_Duration, Crime_ID, Cell_No, Status)
        VALUES (p_Inmate_ID, p_Name, p_DOB, p_Gender,
                p_Date_In, p_Sentence_Months, p_Crime_ID, p_Cell_No, 'Active');

        SELECT CONCAT('Inmate ', p_Name, ' admitted successfully to Cell ', p_Cell_No) AS Admission_Status;
    END IF;
END$$

-- Procedure 2: Release an inmate
CREATE PROCEDURE sp_ReleaseInmate(
    IN p_Inmate_ID  VARCHAR(10),
    IN p_Date_Out   DATE
)
BEGIN
    DECLARE v_Status VARCHAR(20);

    SELECT Status INTO v_Status FROM INMATE WHERE Inmate_ID = p_Inmate_ID;

    IF v_Status != 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inmate is not currently active.';
    ELSE
        UPDATE INMATE
        SET Status = 'Released', Date_Out = p_Date_Out, Cell_No = NULL
        WHERE Inmate_ID = p_Inmate_ID;

        SELECT CONCAT('Inmate ', p_Inmate_ID, ' released on ', p_Date_Out) AS Release_Status;
    END IF;
END$$

-- Procedure 3: Log a new incident
CREATE PROCEDURE sp_LogIncident(
    IN p_Incident_ID  VARCHAR(10),
    IN p_Date         DATE,
    IN p_Description  TEXT,
    IN p_Inmate_ID    VARCHAR(10),
    IN p_Staff_ID     VARCHAR(10)
)
BEGIN
    INSERT INTO INCIDENT (Incident_ID, Date, Description, Inmate_ID, Staff_ID)
    VALUES (p_Incident_ID, p_Date, p_Description, p_Inmate_ID, p_Staff_ID);
    SELECT 'Incident logged successfully.' AS Incident_Log_Status;
END$$

DELIMITER ;

-- Call procedures
CALL sp_AdmitInmate('I006', 'Vikram Das', '1993-05-10', 'M', '2025-01-05', 18, 'CR002', 'C004');
CALL sp_ReleaseInmate('I002', '2025-01-01');
CALL sp_LogIncident('INC006', '2025-01-10', 'Inmate I006 involved in minor dispute', 'I006', 'S005');


-- ============================================================
-- SECTION 8: PL/SQL – FUNCTIONS
-- ============================================================

DELIMITER $$

-- Function 1: Calculate expected release date
CREATE FUNCTION fn_ExpectedRelease(p_Inmate_ID VARCHAR(10))
RETURNS DATE
DETERMINISTIC
BEGIN
    DECLARE v_Date_In          DATE;
    DECLARE v_Sentence_Months  INT;
    DECLARE v_Expected         DATE;

    SELECT Date_In, Sentence_Duration
    INTO   v_Date_In, v_Sentence_Months
    FROM   INMATE
    WHERE  Inmate_ID = p_Inmate_ID;

    SET v_Expected = DATE_ADD(v_Date_In, INTERVAL v_Sentence_Months MONTH);
    RETURN v_Expected;
END$$

-- Function 2: Get inmate count in a cell
CREATE FUNCTION fn_CellOccupancy(p_Cell_No VARCHAR(10))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE v_Count INT;
    SELECT COUNT(*) INTO v_Count
    FROM INMATE
    WHERE Cell_No = p_Cell_No AND Status = 'Active';
    RETURN v_Count;
END$$

DELIMITER ;

-- Use functions
SELECT Inmate_ID, Name, fn_ExpectedRelease(Inmate_ID) AS Expected_Release_Date
FROM   INMATE
WHERE  Status = 'Active';

SELECT Cell_No, Block, Capacity,
       fn_CellOccupancy(Cell_No) AS Current_Occupants
FROM   CELL;


-- ============================================================
-- SECTION 9: PL/SQL – TRIGGERS
-- ============================================================

DELIMITER $$

-- Trigger 1: Prevent admitting into a full cell (BEFORE INSERT on INMATE)
CREATE TRIGGER trg_CheckCellCapacity
BEFORE INSERT ON INMATE
FOR EACH ROW
BEGIN
    DECLARE v_Capacity INT;
    DECLARE v_Occupied INT;

    IF NEW.Cell_No IS NOT NULL THEN
        SELECT Capacity INTO v_Capacity FROM CELL WHERE Cell_No = NEW.Cell_No;
        SELECT COUNT(*) INTO v_Occupied FROM INMATE
            WHERE Cell_No = NEW.Cell_No AND Status = 'Active';

        IF v_Occupied >= v_Capacity THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'ERROR: Cell capacity exceeded. Admission denied.';
        END IF;
    END IF;
END$$

-- Trigger 2: Auto-set Date_Out and Status on sentence completion
CREATE TRIGGER trg_SentenceComplete
BEFORE UPDATE ON INMATE
FOR EACH ROW
BEGIN
    IF NEW.Status = 'Released' AND NEW.Date_Out IS NULL THEN
        SET NEW.Date_Out = CURDATE();
    END IF;
END$$

-- Trigger 3: Log to audit when an incident is inserted
CREATE TABLE IF NOT EXISTS INCIDENT_AUDIT (
    Audit_ID      INT AUTO_INCREMENT PRIMARY KEY,
    Incident_ID   VARCHAR(10),
    Logged_At     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Action        VARCHAR(20)
);

CREATE TRIGGER trg_IncidentAudit
AFTER INSERT ON INCIDENT
FOR EACH ROW
BEGIN
    INSERT INTO INCIDENT_AUDIT (Incident_ID, Action)
    VALUES (NEW.Incident_ID, 'INSERTED');
END$$

DELIMITER ;


-- ============================================================
-- SECTION 10: PL/SQL – CURSOR (Report using cursor loop)
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_PrintActiveInmates()
BEGIN
    DECLARE v_Done        INT DEFAULT 0;
    DECLARE v_ID          VARCHAR(10);
    DECLARE v_Name        VARCHAR(100);
    DECLARE v_Cell        VARCHAR(10);
    DECLARE v_Crime       VARCHAR(100);
    DECLARE v_Expected    DATE;

    DECLARE cur_Inmates CURSOR FOR
        SELECT I.Inmate_ID, I.Name, I.Cell_No, C.Type
        FROM   INMATE I
        JOIN   CRIME  C ON I.Crime_ID = C.Crime_ID
        WHERE  I.Status = 'Active'
        ORDER  BY I.Cell_No;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;

    CREATE TEMPORARY TABLE IF NOT EXISTS tmp_Inmate_Report (
        Inmate_ID   VARCHAR(10),
        Name        VARCHAR(100),
        Cell        VARCHAR(10),
        Crime       VARCHAR(100),
        Expected_Release DATE
    );

    OPEN cur_Inmates;

    read_loop: LOOP
        FETCH cur_Inmates INTO v_ID, v_Name, v_Cell, v_Crime;
        IF v_Done = 1 THEN
            LEAVE read_loop;
        END IF;

        SET v_Expected = fn_ExpectedRelease(v_ID);

        INSERT INTO tmp_Inmate_Report
        VALUES (v_ID, v_Name, v_Cell, v_Crime, v_Expected);
    END LOOP;

    CLOSE cur_Inmates;

    SELECT * FROM tmp_Inmate_Report;
    DROP TEMPORARY TABLE tmp_Inmate_Report;
END$$

DELIMITER ;

-- Execute the cursor-based report
CALL sp_PrintActiveInmates();


-- ============================================================
-- SECTION 11: TRANSACTION MANAGEMENT
-- ============================================================

-- Example: Safely transfer an inmate from one cell to another
START TRANSACTION;

    SAVEPOINT before_transfer;

    -- Vacate from current cell
    UPDATE INMATE SET Cell_No = NULL WHERE Inmate_ID = 'I001';

    -- Assign to new cell (triggers capacity check)
    UPDATE INMATE SET Cell_No = 'C005' WHERE Inmate_ID = 'I001';

    -- If everything is fine, commit
    COMMIT;

-- Rollback example (run separately if above fails)
-- ROLLBACK TO SAVEPOINT before_transfer;
-- ROLLBACK;


-- ============================================================
-- SECTION 12: EXCEPTION HANDLING EXAMPLE (PL/SQL)
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_SafeVisitInsert(
    IN p_Visit_ID   VARCHAR(10),
    IN p_Date       DATE,
    IN p_Time       TIME,
    IN p_Inmate_ID  VARCHAR(10),
    IN p_Visitor_ID VARCHAR(10)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'ERROR: Visit could not be recorded. Transaction rolled back.' AS Visit_Error;
    END;

    DECLARE EXIT HANDLER FOR 1062  -- Duplicate entry
    BEGIN
        ROLLBACK;
        SELECT 'ERROR: Duplicate Visit_ID. Record already exists.' AS Visit_Error;
    END;

    START TRANSACTION;

        -- Verify inmate is active
        IF (SELECT Status FROM INMATE WHERE Inmate_ID = p_Inmate_ID) != 'Active' THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Inmate is not active. Visit not allowed.';
        END IF;

        -- Verify visitor is approved
        IF (SELECT Approved FROM VISITOR WHERE Visitor_ID = p_Visitor_ID) = FALSE THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Visitor is not approved.';
        END IF;

        INSERT INTO VISIT VALUES (p_Visit_ID, p_Date, p_Time, p_Inmate_ID, p_Visitor_ID);

    COMMIT;
    SELECT 'Visit recorded successfully.' AS Visit_Status;
END$$

DELIMITER ;

-- Test the safe insert procedure
CALL sp_SafeVisitInsert('VS006', '2025-01-12', '10:00:00', 'I001', 'V001');
-- This should fail (visitor not approved):
CALL sp_SafeVisitInsert('VS007', '2025-01-13', '11:00:00', 'I001', 'V005');


-- ============================================================
-- END OF SCRIPT
-- ============================================================