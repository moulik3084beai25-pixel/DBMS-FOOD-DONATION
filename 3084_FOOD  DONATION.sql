-- SMART COMMUNITY FOOD DONATION AND REDISTRIBUTION SYSTEM

CREATE DATABASE IF NOT EXISTS food_donation_db;
USE food_donation_db;

--
SET FOREIGN_KEY_CHECKS=0;
  DROP TABLE IF EXISTS Feedback, Volunteer_Skill, Delivery_Volunteer_Assignment,
  Delivery_Donation, Delivery, Donation_Request_Allocation, Food_Request,
  Inspection, Food_Item_Allergen, Food_Item, Food_Donation, Vehicle,
  Volunteer, Beneficiary, Collection_Centre, Inspection_Officer, Donor;
  SET FOREIGN_KEY_CHECKS=1;


  CREATE TABLE Donor (
  Donor_ID INT AUTO_INCREMENT PRIMARY KEY,
  Donor_Name VARCHAR(100) NOT NULL,
  Donor_Type VARCHAR(30) NOT NULL,
  Phone_Number VARCHAR(20) NOT NULL UNIQUE,
  Email VARCHAR(254),
  Registration_Date DATE NOT NULL,
  House_Building VARCHAR(100), Street VARCHAR(100), Area VARCHAR(100),
  City VARCHAR(60), State VARCHAR(60), PIN_Code VARCHAR(10),
  Status VARCHAR(10) NOT NULL,
  CHECK (TRIM(Donor_Name)<> ''),
  CHECK (Donor_Type IN ('Individual','Restaurant','Hotel','Shop','Organisation')),
  CHECK (Status IN ('Active','Inactive','Suspended'))
  );


  CREATE TABLE Inspection_Officer (
  Officer_ID INT AUTO_INCREMENT PRIMARY KEY,
  Officer_Name VARCHAR(100) NOT NULL,
  Phone_Number VARCHAR(20) NOT NULL,
  Email VARCHAR(254),
  Certification_Number VARCHAR(50) NOT NULL UNIQUE,
  Certification_Expiry_Date DATE NOT NULL,
  Employment_Status VARCHAR(10) NOT NULL,
  CHECK (Employment_Status IN ('Active','Inactive'))
  );


  CREATE TABLE Collection_Centre (
  Centre_ID INT AUTO_INCREMENT PRIMARY KEY,
  Centre_Name VARCHAR(100) NOT NULL,
  House_Building VARCHAR(100), Street VARCHAR(100), Area VARCHAR(100),
  City VARCHAR(60), State VARCHAR(60), PIN_Code VARCHAR(10),
  Contact_Number VARCHAR(20) NOT NULL,
  Storage_Capacity DECIMAL(10,2) NOT NULL CHECK (Storage_Capacity>0),
  Operating_Hours VARCHAR(100),
  Centre_Status VARCHAR(20) NOT NULL,
  CHECK (Centre_Status IN ('Operational','Temporarily_Closed','Inactive'))
  );


  CREATE TABLE Beneficiary (
  Beneficiary_ID INT AUTO_INCREMENT PRIMARY KEY,
  Beneficiary_Name VARCHAR(100) NOT NULL,

                                          
                                                                                         Beneficiary_Type VARCHAR(30) NOT NULL,
Contact_Number VARCHAR(20) NOT NULL,
House_Building VARCHAR(100), Street VARCHAR(100), Area VARCHAR(100),
City VARCHAR(60), State VARCHAR(60), PIN_Code VARCHAR(10),
Number_of_People_Served INT NOT NULL CHECK (Number_of_People_Served>0),
Registration_Date DATE NOT NULL,
Eligibility_Status VARCHAR(10) NOT NULL,
CHECK (Beneficiary_Type IN ('Individual','Shelter','NGO','School','Community_Group')),
CHECK (Eligibility_Status IN ('Pending','Approved','Rejected','Suspended'))
);


CREATE TABLE Volunteer (
Volunteer_ID INT AUTO_INCREMENT PRIMARY KEY,
Volunteer_Name VARCHAR(100) NOT NULL,
Phone_Number VARCHAR(20) NOT NULL,
Email VARCHAR(254),
Joining_Date DATE NOT NULL,
Availability_Status VARCHAR(10) NOT NULL,
CHECK (Availability_Status IN ('Available','Assigned','Inactive'))
);


CREATE TABLE Vehicle (
Vehicle_ID INT AUTO_INCREMENT PRIMARY KEY,
Registration_Number VARCHAR(20) NOT NULL UNIQUE,
Vehicle_Type VARCHAR(40) NOT NULL,
Capacity DECIMAL(10,2) NOT NULL CHECK (Capacity>0),
Refrigeration_Available BOOLEAN NOT NULL DEFAULT FALSE,
Vehicle_Status VARCHAR(20) NOT NULL,
CHECK (Vehicle_Status IN ('Available','In_Use','Under_Maintenance','Inactive'))
);


CREATE TABLE Food_Donation (
Donation_ID INT AUTO_INCREMENT PRIMARY KEY,
Donor_ID INT NOT NULL,
Donation_Date_Time DATETIME NOT NULL,
Pickup_Address VARCHAR(300) NOT NULL,
Total_Quantity DECIMAL(10,2) NOT NULL CHECK (Total_Quantity>0),
Preparation_Date DATE NOT NULL,
Safe_Consumption_Deadline DATETIME NOT NULL,
Donation_Status VARCHAR(20) NOT NULL,
Special_Handling_Instructions VARCHAR(500),
Centre_ID INT,
CHECK (DATE(Safe_Consumption_Deadline)>Preparation_Date),
CHECK (Donation_Status IN ('Pending','Under_Inspection','Approved','Rejected','Collected','Delivered')),
FOREIGN KEY (Donor_ID) REFERENCES Donor(Donor_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
FOREIGN KEY (Centre_ID) REFERENCES Collection_Centre(Centre_ID) ON DELETE SET NULL ON UPDATE CASCADE
);


CREATE TABLE Food_Item (
Food_Item_ID INT AUTO_INCREMENT PRIMARY KEY,
Donation_ID INT NOT NULL,
Food_Name VARCHAR(100) NOT NULL,
Food_Category VARCHAR(30) NOT NULL,
Quantity DECIMAL(10,2) NOT NULL CHECK (Quantity>0),
Unit VARCHAR(20) NOT NULL,
Vegetarian_Status BOOLEAN NOT NULL,
Storage_Requirement VARCHAR(20) NOT NULL,
CHECK (Storage_Requirement IN ('Room Temperature','Refrigerated','Frozen')),
FOREIGN KEY (Donation_ID) REFERENCES Food_Donation(Donation_ID) ON DELETE RESTRICT ON UPDATE CASCADE

                                        
                                                                                                 );


CREATE TABLE Food_Item_Allergen (
Food_Item_ID INT NOT NULL,
Allergen_Detail VARCHAR(100) NOT NULL,
PRIMARY KEY (Food_Item_ID,Allergen_Detail),
FOREIGN KEY (Food_Item_ID) REFERENCES Food_Item(Food_Item_ID) ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE Inspection (
Inspection_ID INT AUTO_INCREMENT PRIMARY KEY,
Donation_ID INT NOT NULL UNIQUE,
Officer_ID INT NOT NULL,
Inspection_Date_Time DATETIME NOT NULL,
Food_Condition VARCHAR(100) NOT NULL,
Temperature_Status VARCHAR(30) NOT NULL,
Packaging_Status VARCHAR(30) NOT NULL,
Inspection_Result VARCHAR(10) NOT NULL,
Rejection_Reason VARCHAR(300),
Remarks VARCHAR(500),
CHECK (Inspection_Result IN ('Approved','Rejected')),
CHECK (Inspection_Result<>'Rejected' OR (Rejection_Reason IS NOT NULL AND TRIM(Rejection_Reason)<>'')),
FOREIGN KEY (Donation_ID) REFERENCES Food_Donation(Donation_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
FOREIGN KEY (Officer_ID) REFERENCES Inspection_Officer(Officer_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


CREATE TABLE Food_Request (
Request_ID INT AUTO_INCREMENT PRIMARY KEY,
Beneficiary_ID INT NOT NULL,
Request_Date_Time DATETIME NOT NULL,
Required_Food_Category VARCHAR(30) NOT NULL,
Required_Quantity DECIMAL(10,2) NOT NULL CHECK (Required_Quantity>0),
Required_By_Date DATE NOT NULL,
Priority_Level VARCHAR(10) NOT NULL,
Request_Status VARCHAR(20) NOT NULL,
CHECK (Priority_Level IN ('Low','Normal','High','Emergency')),
CHECK (Request_Status IN ('Pending','Partially_Fulfilled','Fulfilled','Cancelled','Expired')),
FOREIGN KEY (Beneficiary_ID) REFERENCES Beneficiary(Beneficiary_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


CREATE TABLE Donation_Request_Allocation (
Donation_ID INT NOT NULL,
Request_ID INT NOT NULL,
Allocated_Quantity DECIMAL(10,2) NOT NULL CHECK (Allocated_Quantity>0),
Allocation_Date_Time DATETIME NOT NULL,
PRIMARY KEY (Donation_ID,Request_ID),
FOREIGN KEY (Donation_ID) REFERENCES Food_Donation(Donation_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
FOREIGN KEY (Request_ID) REFERENCES Food_Request(Request_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


CREATE TABLE Delivery (
Delivery_ID INT AUTO_INCREMENT PRIMARY KEY,
Beneficiary_ID INT NOT NULL,
Vehicle_ID INT,
Collection_Date_Time DATETIME,
Dispatch_Date_Time DATETIME,
Delivery_Date_Time DATETIME,
Delivery_Status VARCHAR(15) NOT NULL,
Received_By VARCHAR(100),

                                         
                                                                                             Delivery_Remarks VARCHAR(500),
CHECK (Delivery_Status IN ('Assigned','Collected','In_Transit','Delivered','Failed','Cancelled')),
FOREIGN KEY (Beneficiary_ID) REFERENCES Beneficiary(Beneficiary_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
FOREIGN KEY (Vehicle_ID) REFERENCES Vehicle(Vehicle_ID) ON DELETE SET NULL ON UPDATE CASCADE
);


CREATE TABLE Delivery_Donation (
Delivery_ID INT NOT NULL,
Donation_ID INT NOT NULL,
PRIMARY KEY (Delivery_ID,Donation_ID),
FOREIGN KEY (Delivery_ID) REFERENCES Delivery(Delivery_ID) ON DELETE CASCADE ON UPDATE CASCADE,
FOREIGN KEY (Donation_ID) REFERENCES Food_Donation(Donation_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


CREATE TABLE Delivery_Volunteer_Assignment (
Delivery_ID INT NOT NULL,
Volunteer_ID INT NOT NULL,
Assignment_Time DATETIME NOT NULL,
Assigned_Role VARCHAR(50) NOT NULL,
PRIMARY KEY (Delivery_ID,Volunteer_ID),
FOREIGN KEY (Delivery_ID) REFERENCES Delivery(Delivery_ID) ON DELETE CASCADE ON UPDATE CASCADE,
FOREIGN KEY (Volunteer_ID) REFERENCES Volunteer(Volunteer_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


CREATE TABLE Volunteer_Skill (
Volunteer_ID INT NOT NULL,
Skill VARCHAR(100) NOT NULL,
PRIMARY KEY (Volunteer_ID,Skill),
FOREIGN KEY (Volunteer_ID) REFERENCES Volunteer(Volunteer_ID) ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE Feedback (
Feedback_ID INT AUTO_INCREMENT PRIMARY KEY,
Beneficiary_ID INT NOT NULL,
Delivery_ID INT NOT NULL UNIQUE,
Rating TINYINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
Comments VARCHAR(500),
Feedback_Date DATE NOT NULL,
FOREIGN KEY (Beneficiary_ID) REFERENCES Beneficiary(Beneficiary_ID) ON DELETE RESTRICT ON UPDATE CASCADE,
FOREIGN KEY (Delivery_ID) REFERENCES Delivery(Delivery_ID) ON DELETE RESTRICT ON UPDATE CASCADE
);


-- Sample data for a small end-to-end demonstration
INSERT INTO Donor (Donor_Name,Donor_Type,Phone_Number,Email,Registration_Date,City,State,PIN_Code,Status)
VALUES ('Aarav Sharma','Restaurant','9876500001','aarav@example.test','2026-01-05','Rajpura','Punjab','140401','Active'),
('Meera Foods','Hotel','9876500002','meera@example.test','2026-01-06','Patiala','Punjab','147001','Active');


INSERT INTO Inspection_Officer (Officer_Name,Phone_Number,Email,Certification_Number,Certification_Expiry_Date,Employment_Status)
VALUES ('Rohan Verma','9876500010','rohan@example.test','FOOD-CERT-101','2027-12-31','Active');


INSERT INTO Collection_Centre (Centre_Name,City,State,PIN_Code,Contact_Number,Storage_Capacity,Operating_Hours,Centre_Status)
VALUES ('Community Food Centre','Rajpura','Punjab','140401','01762-220001',500,'09:00-18:00','Operational');


INSERT INTO Beneficiary
(Beneficiary_Name,Beneficiary_Type,Contact_Number,City,State,PIN_Code,Number_of_People_Served,Registration_Date,Eligibility_Status)
VALUES ('Hope Shelter','Shelter','9876500020','Rajpura','Punjab','140401',45,'2026-01-10','Approved'),
('Sunrise School','School','9876500021','Patiala','Punjab','147001',120,'2026-01-11','Approved');


INSERT INTO Volunteer (Volunteer_Name,Phone_Number,Email,Joining_Date,Availability_Status)

                                         
                                                                                                VALUES ('Karan Singh','9876500030','karan@example.test','2026-01-12','Available'),
('Simran Kaur','9876500031','simran@example.test','2026-01-13','Available');


INSERT INTO Vehicle (Registration_Number,Vehicle_Type,Capacity,Refrigeration_Available,Vehicle_Status)
VALUES ('PB11-AB-1234','Mini Van',250,TRUE,'Available');


INSERT INTO Food_Donation
(Donor_ID,Donation_Date_Time,Pickup_Address,Total_Quantity,Preparation_Date,Safe_Consumption_Deadline,Donation_Status,Centre_ID)
VALUES (1,'2026-11-10 09:00:00','Main Market, Rajpura',80,'2026-11-10','2026-11-11 18:00:00','Approved',1),
(2,'2026-11-10 10:00:00','Leela Bhawan, Patiala',50,'2026-11-10','2026-11-11 16:00:00','Pending',NULL);


INSERT INTO Food_Item (Donation_ID,Food_Name,Food_Category,Quantity,Unit,Vegetarian_Status,Storage_Requirement)
VALUES (1,'Cooked Rice','Cooked Meal',40,'kg',TRUE,'Room Temperature'),
(1,'Dal','Cooked Meal',40,'kg',TRUE,'Room Temperature'),
(2,'Bread Packets','Bakery',50,'packets',TRUE,'Room Temperature');


INSERT INTO Food_Item_Allergen (Food_Item_ID,Allergen_Detail) VALUES (2,'May contain traces of nuts');


INSERT INTO Inspection
(Donation_ID,Officer_ID,Inspection_Date_Time,Food_Condition,Temperature_Status,Packaging_Status,Inspection_Result,Remarks)
VALUES (1,1,'2026-11-10 09:30:00','Fresh','Acceptable','Sealed','Approved','Passed checks');


INSERT INTO Food_Request
(Beneficiary_ID,Request_Date_Time,Required_Food_Category,Required_Quantity,Required_By_Date,Priority_Level,Request_Status)
VALUES (1,'2026-11-10 08:00:00','Cooked Meal',60,'2026-11-11','High','Partially_Fulfilled'),
(2,'2026-11-10 08:30:00','Bakery',30,'2026-11-12','Normal','Pending');


INSERT INTO Donation_Request_Allocation (Donation_ID,Request_ID,Allocated_Quantity,Allocation_Date_Time)
VALUES (1,1,40,'2026-11-10 11:00:00');


INSERT INTO Delivery
(Beneficiary_ID,Vehicle_ID,Collection_Date_Time,Dispatch_Date_Time,Delivery_Date_Time,Delivery_Status,Received_By)
VALUES (1,1,'2026-11-10 12:00:00','2026-11-10 12:30:00','2026-11-10 13:00:00','Delivered','Shelter Manager');


INSERT INTO Delivery_Donation (Delivery_ID,Donation_ID) VALUES (1,1);
INSERT INTO Delivery_Volunteer_Assignment (Delivery_ID,Volunteer_ID,Assignment_Time,Assigned_Role)
VALUES (1,1,'2026-11-10 11:30:00','Driver'),(1,2,'2026-11-10 11:35:00','Delivery Assistant');
INSERT INTO Volunteer_Skill (Volunteer_ID,Skill) VALUES (1,'Driving'),(1,'Food Handling'),(2,'Packing');
INSERT INTO Feedback (Beneficiary_ID,Delivery_ID,Rating,Comments,Feedback_Date)
VALUES (1,1,5,'Food was delivered on time and in good condition.','2026-11-10');


-- Verification queries
SHOW TABLES;
SELECT d.Donor_Name,fd.Donation_ID,fd.Total_Quantity,fd.Donation_Status
FROM Donor d JOIN Food_Donation fd ON fd.Donor_ID=d.Donor_ID;
SELECT fd.Donation_ID,fi.Food_Name,fi.Food_Category,fi.Quantity
FROM Food_Donation fd JOIN Food_Item fi ON fi.Donation_ID=fd.Donation_ID;
SELECT b.Beneficiary_Name,fr.Request_ID,fr.Required_Food_Category,fr.Required_Quantity
FROM Beneficiary b JOIN Food_Request fr ON fr.Beneficiary_ID=b.Beneficiary_ID;
SELECT b.Beneficiary_Name,fr.Request_ID,fr.Request_Status
FROM Beneficiary b LEFT JOIN Food_Request fr ON fr.Beneficiary_ID=b.Beneficiary_ID;
SELECT fd.Donation_ID,fd.Donation_Status
FROM Food_Donation fd LEFT JOIN Inspection i ON i.Donation_ID=fd.Donation_ID
WHERE i.Inspection_ID IS NULL;
SELECT de.Delivery_ID,b.Beneficiary_Name,v.Registration_Number,de.Delivery_Status
FROM Delivery de JOIN Beneficiary b ON b.Beneficiary_ID=de.Beneficiary_ID
LEFT JOIN Vehicle v ON v.Vehicle_ID=de.Vehicle_ID;


-- Cross-table audit: allocated quantity must not exceed donation quantity.

                                         
                                                                                                   SELECT a.Donation_ID,SUM(a.Allocated_Quantity) AS Total_Allocated,fd.Total_Quantity
  FROM Donation_Request_Allocation a JOIN Food_Donation fd ON fd.Donation_ID=a.Donation_ID
  GROUP BY a.Donation_ID,fd.Total_Quantity
  HAVING SUM(a.Allocated_Quantity)>fd.Total_Quantity;


  -- Cross-table audit: feedback beneficiary must match the delivery beneficiary.
  SELECT f.Feedback_ID FROM Feedback f JOIN Delivery d ON d.Delivery_ID=f.Delivery_ID
  WHERE f.Beneficiary_ID<>d.Beneficiary_ID;


  



                                           
                                                                                       


-- PHASE 4 STORED PROGRAMS

DROP PROCEDURE IF EXISTS sp_donation_inventory_report;
DROP PROCEDURE IF EXISTS sp_pending_request_report;
-- PHASE 4 STORED PROGRAMS
DELIMITER $$
CREATE PROCEDURE sp_donation_inventory_report()
  BEGIN
      DECLARE done INT DEFAULT 0;
      DECLARE v_id INT;
      DECLARE v_donor VARCHAR(100);
      DECLARE v_total DECIMAL(10,2);
      DECLARE v_status VARCHAR(20);
      DECLARE v_allocated DECIMAL(10,2);
      DECLARE cur CURSOR FOR
          SELECT fd.Donation_ID, d.Donor_Name, fd.Total_Quantity, fd.Donation_Status
          FROM Food_Donation fd JOIN Donor d ON d.Donor_ID = fd.Donor_ID
          ORDER BY fd.Donation_ID;
      DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
          DROP TEMPORARY TABLE IF EXISTS tmp_donation_inventory;
          RESIGNAL;
      END;
      DROP TEMPORARY TABLE IF EXISTS tmp_donation_inventory;
      CREATE TEMPORARY TABLE tmp_donation_inventory(
          Donation_ID INT, Donor_Name VARCHAR(100), Total_Quantity DECIMAL(10,2),
          Allocated_Quantity DECIMAL(10,2), Remaining_Quantity DECIMAL(10,2),
          Donation_Status VARCHAR(20), Inventory_Label VARCHAR(25));
      OPEN cur;
      read_loop: LOOP
          FETCH cur INTO v_id, v_donor, v_total, v_status;
          IF done = 1 THEN LEAVE read_loop; END IF;
          SELECT COALESCE(SUM(Allocated_Quantity), 0) INTO v_allocated
          FROM Donation_Request_Allocation WHERE Donation_ID = v_id;
          INSERT INTO tmp_donation_inventory
          VALUES(v_id, v_donor, v_total, v_allocated, v_total - v_allocated, v_status,
              CASE WHEN v_status = 'Rejected' THEN 'Not Usable'WHEN v_status = 'Delivered' THEN 'Distributed'WHEN v_total - v_allocated <= 0 THEN 'Fully Allocated'WHEN v_status = 'Approved' THEN 'Available'ELSE 'Awaiting Approval' END);
      END LOOP;
      CLOSE cur;
      SELECT * FROM tmp_donation_inventory ORDER BY Donation_ID;
      DROP TEMPORARY TABLE tmp_donation_inventory;
  END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_pending_request_report()
  BEGIN
      DECLARE done INT DEFAULT 0;
      DECLARE v_id INT;
      DECLARE v_name VARCHAR(100);
      DECLARE v_priority VARCHAR(10);
      DECLARE v_required DECIMAL(10,2);
      DECLARE v_due DATE;
      DECLARE v_allocated DECIMAL(10,2);
      DECLARE cur CURSOR FOR
          SELECT fr.Request_ID, b.Beneficiary_Name, fr.Priority_Level,
                 fr.Required_Quantity, fr.Required_By_Date
          FROM Food_Request fr JOIN Beneficiary b ON b.Beneficiary_ID = fr.Beneficiary_ID
          WHERE fr.Request_Status IN ('Pending', 'Partially_Fulfilled')AND b.Eligibility_Status = 'Approved'ORDER BY FIELD(fr.Priority_Level, 'Emergency', 'High', 'Normal', 'Low'),
                   fr.Required_By_Date, fr.Request_ID;
      DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
      DECLARE EXIT HANDLER FOR SQLEXCEPTION
      BEGIN
          DROP TEMPORARY TABLE IF EXISTS tmp_request_report;
          RESIGNAL;
      END;
      DROP TEMPORARY TABLE IF EXISTS tmp_request_report;
      CREATE TEMPORARY TABLE tmp_request_report(
          Request_ID INT, Beneficiary_Name VARCHAR(100), Priority_Level VARCHAR(10),
          Required_Quantity DECIMAL(10,2), Allocated_Quantity DECIMAL(10,2),
          Remaining_Quantity DECIMAL(10,2), Required_By_Date DATE, Urgency VARCHAR(20));
      OPEN cur;
      read_loop: LOOP
          FETCH cur INTO v_id, v_name, v_priority, v_required, v_due;
          IF done = 1 THEN LEAVE read_loop; END IF;
          SELECT COALESCE(SUM(Allocated_Quantity), 0) INTO v_allocated
          FROM Donation_Request_Allocation WHERE Request_ID = v_id;
          INSERT INTO tmp_request_report VALUES(v_id, v_name, v_priority, v_required,
              v_allocated, v_required - v_allocated, v_due,
              CASE WHEN v_due < CURDATE() THEN 'Past Due'WHEN v_priority = 'Emergency' THEN 'Emergency'WHEN v_priority = 'High' THEN 'High Priority'ELSE 'Normal' END);
      END LOOP;
      CLOSE cur;
      SELECT * FROM tmp_request_report
      ORDER BY FIELD(Urgency, 'Past Due', 'Emergency', 'High Priority', 'Normal'),
               Required_By_Date, Request_ID;
      DROP TEMPORARY TABLE tmp_request_report;
  END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_allocate_food_to_request;
DELIMITER $$
CREATE PROCEDURE sp_allocate_food_to_request(
    IN p_donation_id INT,
    IN p_request_id INT,
    IN p_quantity DECIMAL(10,2),
    OUT p_message VARCHAR(250)
)
BEGIN
    DECLARE d_found INT DEFAULT 0;
    DECLARE r_found INT DEFAULT 0;
    DECLARE d_status VARCHAR(20);
    DECLARE d_deadline DATETIME;
    DECLARE d_total DECIMAL(10,2);
    DECLARE r_status VARCHAR(20);
    DECLARE r_eligibility VARCHAR(10);
    DECLARE r_total DECIMAL(10,2);
    DECLARE d_used DECIMAL(10,2) DEFAULT 0;
    DECLARE r_used DECIMAL(10,2) DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'FAILED: allocation rolled back because a database rule was violated.';
    END;

    IF p_donation_id IS NULL OR p_request_id IS NULL THEN
        SET p_message = 'FAILED: donation id and request id are required.';
    ELSEIF p_quantity IS NULL OR p_quantity <= 0 THEN
        SET p_message = 'FAILED: allocation quantity must be positive.';
    ELSE
        SELECT COUNT(*), MAX(Donation_Status), MAX(Safe_Consumption_Deadline),
               MAX(Total_Quantity)
        INTO d_found, d_status, d_deadline, d_total
        FROM Food_Donation
        WHERE Donation_ID = p_donation_id;

        SELECT COUNT(*), MAX(fr.Request_Status), MAX(b.Eligibility_Status),
               MAX(fr.Required_Quantity)
        INTO r_found, r_status, r_eligibility, r_total
        FROM Food_Request fr
        JOIN Beneficiary b ON b.Beneficiary_ID = fr.Beneficiary_ID
        WHERE fr.Request_ID = p_request_id;

        IF d_found = 0 THEN
            SET p_message = 'FAILED: donation does not exist.';
        ELSEIF r_found = 0 THEN
            SET p_message = 'FAILED: request or beneficiary does not exist.';
        ELSEIF d_status <> 'Approved' THEN
            SET p_message = 'FAILED: only approved donations can be allocated.';
        ELSEIF d_deadline <= NOW() THEN
            SET p_message = 'FAILED: safe-consumption deadline has passed.';
        ELSEIF r_eligibility <> 'Approved' THEN
            SET p_message = 'FAILED: beneficiary is not approved.';
        ELSEIF r_status NOT IN ('Pending', 'Partially_Fulfilled') THEN
            SET p_message = 'FAILED: request is not open for allocation.';
        ELSE
            START TRANSACTION;

            SELECT COALESCE(SUM(Allocated_Quantity), 0)
            INTO d_used
            FROM Donation_Request_Allocation
            WHERE Donation_ID = p_donation_id;

            SELECT COALESCE(SUM(Allocated_Quantity), 0)
            INTO r_used
            FROM Donation_Request_Allocation
            WHERE Request_ID = p_request_id;

            IF p_quantity > d_total - d_used THEN
                ROLLBACK;
                SET p_message = 'FAILED: quantity exceeds donation quantity still available.';
            ELSEIF p_quantity > r_total - r_used THEN
                ROLLBACK;
                SET p_message = 'FAILED: quantity exceeds request quantity still needed.';
            ELSE
                INSERT INTO Donation_Request_Allocation
                    (Donation_ID, Request_ID, Allocated_Quantity, Allocation_Date_Time)
                VALUES
                    (p_donation_id, p_request_id, p_quantity, NOW());

                UPDATE Food_Request
                SET Request_Status =
                    CASE
                        WHEN r_used + p_quantity >= r_total THEN 'Fulfilled'
                        ELSE 'Partially_Fulfilled'
                    END
                WHERE Request_ID = p_request_id;

                COMMIT;
                SET p_message = 'SUCCESS: food quantity allocated successfully.';
            END IF;
        END IF;
    END IF;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_complete_delivery;
DELIMITER $$
CREATE PROCEDURE sp_complete_delivery(
    IN p_delivery_id INT,
    IN p_received_by VARCHAR(100),
    OUT p_message VARCHAR(250)
)
BEGIN
    DECLARE v_found INT DEFAULT 0;
    DECLARE v_status VARCHAR(15);
    DECLARE v_donations INT DEFAULT 0;
    DECLARE v_invalid INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'FAILED: delivery completion was rolled back.';
    END;

    SELECT COUNT(*), MAX(Delivery_Status)
    INTO v_found, v_status
    FROM Delivery
    WHERE Delivery_ID = p_delivery_id;

    IF v_found = 0 THEN
        SET p_message = 'FAILED: delivery does not exist.';
    ELSEIF v_status = 'Delivered' THEN
        SET p_message = 'FAILED: delivery is already Delivered.';
    ELSEIF v_status IN ('Failed', 'Cancelled') THEN
        SET p_message = 'FAILED: failed or cancelled delivery cannot be completed.';
    ELSEIF p_received_by IS NULL OR TRIM(p_received_by) = '' THEN
        SET p_message = 'FAILED: receiver name is required.';
    ELSE
        SELECT COUNT(*)
        INTO v_donations
        FROM Delivery_Donation
        WHERE Delivery_ID = p_delivery_id;

        SELECT COUNT(*)
        INTO v_invalid
        FROM Delivery_Donation dd
        JOIN Food_Donation fd ON fd.Donation_ID = dd.Donation_ID
        WHERE dd.Delivery_ID = p_delivery_id
          AND (fd.Donation_Status NOT IN ('Approved', 'Collected')
               OR fd.Safe_Consumption_Deadline <= NOW());

        IF v_donations = 0 THEN
            SET p_message = 'FAILED: delivery must contain at least one donation.';
        ELSEIF v_invalid > 0 THEN
            SET p_message = 'FAILED: linked donation is not approved/collected or is expired.';
        ELSE
            START TRANSACTION;

            UPDATE Delivery
            SET Delivery_Status = 'Delivered',
                Delivery_Date_Time = NOW(),
                Received_By = TRIM(p_received_by)
            WHERE Delivery_ID = p_delivery_id;

            UPDATE Food_Donation fd
            JOIN Delivery_Donation dd ON dd.Donation_ID = fd.Donation_ID
            SET fd.Donation_Status = 'Delivered'
            WHERE dd.Delivery_ID = p_delivery_id;

            COMMIT;
            SET p_message = CONCAT('SUCCESS: delivery ', p_delivery_id, ' has been completed.');
        END IF;
    END IF;
END$$
DELIMITER ;

DROP FUNCTION IF EXISTS fn_donation_remaining_qty;
DELIMITER $$
CREATE FUNCTION fn_donation_remaining_qty(p_donation_id INT)
  RETURNS DECIMAL(10,2) READS SQL DATA
  BEGIN
      DECLARE v_total DECIMAL(10,2);
      DECLARE v_used DECIMAL(10,2);
      DECLARE v_found INT DEFAULT 1;
      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
      IF p_donation_id IS NULL OR p_donation_id <= 0 THEN RETURN NULL; END IF;
      SELECT Total_Quantity INTO v_total FROM Food_Donation
      WHERE Donation_ID = p_donation_id;
      IF v_found = 0 THEN RETURN NULL; END IF;
      SELECT COALESCE(SUM(Allocated_Quantity), 0) INTO v_used
      FROM Donation_Request_Allocation WHERE Donation_ID = p_donation_id;
      RETURN v_total - v_used;
  END$$
DELIMITER ;

DROP FUNCTION IF EXISTS fn_request_remaining_qty;
DELIMITER $$
CREATE FUNCTION fn_request_remaining_qty(p_request_id INT)
  RETURNS DECIMAL(10,2) READS SQL DATA
  BEGIN
      DECLARE v_required DECIMAL(10,2);
      DECLARE v_used DECIMAL(10,2);
      DECLARE v_found INT DEFAULT 1;
      DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;
      IF p_request_id IS NULL OR p_request_id <= 0 THEN RETURN NULL; END IF;
      SELECT Required_Quantity INTO v_required FROM Food_Request
      WHERE Request_ID = p_request_id;
      IF v_found = 0 THEN RETURN NULL; END IF;
      SELECT COALESCE(SUM(Allocated_Quantity), 0) INTO v_used
      FROM Donation_Request_Allocation WHERE Request_ID = p_request_id;
      RETURN v_required - v_used;
  END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_allocation_validate;
DELIMITER $$
CREATE TRIGGER trg_allocation_validate
BEFORE INSERT ON Donation_Request_Allocation
FOR EACH ROW
BEGIN
    DECLARE d_status VARCHAR(20);
    DECLARE d_deadline DATETIME;
    DECLARE d_total DECIMAL(10,2);
    DECLARE r_status VARCHAR(20);
    DECLARE r_total DECIMAL(10,2);
    DECLARE b_status VARCHAR(10);
    DECLARE d_used DECIMAL(10,2);
    DECLARE r_used DECIMAL(10,2);

    SELECT Donation_Status, Safe_Consumption_Deadline, Total_Quantity
    INTO d_status, d_deadline, d_total
    FROM Food_Donation
    WHERE Donation_ID = NEW.Donation_ID;

    SELECT fr.Request_Status, fr.Required_Quantity, b.Eligibility_Status
    INTO r_status, r_total, b_status
    FROM Food_Request fr
    JOIN Beneficiary b ON b.Beneficiary_ID = fr.Beneficiary_ID
    WHERE fr.Request_ID = NEW.Request_ID;

    SELECT COALESCE(SUM(Allocated_Quantity), 0)
    INTO d_used
    FROM Donation_Request_Allocation
    WHERE Donation_ID = NEW.Donation_ID;

    SELECT COALESCE(SUM(Allocated_Quantity), 0)
    INTO r_used
    FROM Donation_Request_Allocation
    WHERE Request_ID = NEW.Request_ID;

    IF NEW.Allocated_Quantity IS NULL OR NEW.Allocated_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Allocation quantity must be positive';
    ELSEIF d_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only approved donations can be allocated';
    ELSEIF d_deadline <= NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Donation safe-consumption deadline has passed';
    ELSEIF b_status <> 'Approved' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Beneficiary must be approved before allocation';
    ELSEIF r_status NOT IN ('Pending', 'Partially_Fulfilled') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Request is not open for allocation';
    ELSEIF d_used + NEW.Allocated_Quantity > d_total THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Total allocations exceed donation quantity';
    ELSEIF r_used + NEW.Allocated_Quantity > r_total THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Total allocations exceed requested quantity';
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_delivery_update_validate;
DELIMITER $$
CREATE TRIGGER trg_delivery_update_validate
BEFORE UPDATE ON Delivery
FOR EACH ROW
BEGIN
    IF NEW.Delivery_Status = 'In_Transit' AND NEW.Dispatch_Date_Time IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dispatch date and time are required before delivery enters transit';
    END IF;

    IF NEW.Delivery_Status = 'Delivered' THEN
        IF NEW.Received_By IS NULL OR TRIM(NEW.Received_By) = '' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Receiver name is required for a delivered order';
        END IF;

        IF NEW.Delivery_Date_Time IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Delivery completion date and time are required';
        END IF;

        IF OLD.Delivery_Status IN ('Failed', 'Cancelled') THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Failed or cancelled delivery cannot be marked Delivered';
        END IF;
    END IF;
END$$
DELIMITER ;


-- PHASE 4 TEST CALLS / QUERIES
CALL sp_donation_inventory_report();
CALL sp_pending_request_report();
-- CALL sp_allocate_food_to_request(1, 2, 10.00, @msg);
SELECT @msg AS Allocation_Message;
-- CALL sp_complete_delivery(1, 'Shelter Manager', @msg);
SELECT @msg AS Delivery_Message;
SELECT Donation_ID, fn_donation_remaining_qty(Donation_ID) AS Remaining_Quantity FROM Food_Donation;
SELECT fn_donation_remaining_qty(999) AS unknown_donation;
SELECT Request_ID, fn_request_remaining_qty(Request_ID) AS Remaining_Quantity FROM Food_Request;
SELECT fn_request_remaining_qty(999) AS unknown_request;

