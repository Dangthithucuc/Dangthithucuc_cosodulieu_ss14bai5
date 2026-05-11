use ss13;
DROP PROCEDURE IF EXISTS FindAvailableBed;
DELIMITER //
CREATE PROCEDURE FindAvailableBed(
    IN in_department_id INT,
    OUT out_bed_id INT
)
BEGIN
  
    SELECT bed_id INTO out_bed_id
    FROM Beds
    WHERE department_id = in_department_id AND patient_id IS NULL
    LIMIT 1;
END //
DELIMITER ;


DROP PROCEDURE IF EXISTS EmergencyAdmission;
DELIMITER //
CREATE PROCEDURE EmergencyAdmission(
    IN in_patient_id INT,
    IN in_doctor_id INT,
    IN in_admission_time DATETIME,
    IN in_department_id INT,
    OUT out_status_message VARCHAR(255)
)
BEGIN
    DECLARE v_selected_bed_id INT;
    DECLARE v_is_already_inpatient INT;

    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET out_status_message = 'Error: System failure during admission process.';
    END;

    START TRANSACTION;

   
    SELECT COUNT(*) INTO v_is_already_inpatient 
    FROM Beds 
    WHERE patient_id = in_patient_id;

    IF v_is_already_inpatient > 0 THEN
        SET out_status_message = 'Rejected: Patient is already an inpatient.';
        ROLLBACK;
    ELSE
      
        CALL FindAvailableBed(in_department_id, v_selected_bed_id);

        IF v_selected_bed_id IS NULL THEN
            SET out_status_message = 'Rejected: Department is currently full (No beds available).';
            ROLLBACK;
        ELSE
        
            INSERT INTO Appointments (patient_id, doctor_id, appointment_date, status)
            VALUES (in_patient_id, in_doctor_id, in_admission_time, 'Inpatient');

          
            UPDATE Beds 
            SET patient_id = in_patient_id 
            WHERE bed_id = v_selected_bed_id;

            SET out_status_message = 'Success: Admission completed.';
            COMMIT;
        END IF;
    END IF;
END //
DELIMITER ;

SET @status = '';

CALL EmergencyAdmission(10, 5, NOW(), 1, @status);
SELECT @status AS 'Case_1_Result';

CALL EmergencyAdmission(11, 5, NOW(), 99, @status); 
SELECT @status AS 'Case_2_Result';

CALL EmergencyAdmission(10, 6, NOW(), 1, @status);
SELECT @status AS 'Case_3_Result';

CALL EmergencyAdmission(12, 5, NOW(), 888, @status);
SELECT @status AS 'Case_4_Result';