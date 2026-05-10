USE RikkeiClinicDB;

DELIMITER //
CREATE TRIGGER trg_PreventDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    DECLARE conflict_count INT;
    SELECT COUNT(*)
    INTO conflict_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_time = NEW.appointment_time
      AND status <> 'Cancelled';
      
    IF conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_PreventDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    DECLARE conflict_count INT;
    
    SELECT COUNT(*)
    INTO conflict_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_time = NEW.appointment_time
      AND status <> 'Cancelled'
      AND appointment_id <> OLD.appointment_id;
      
    IF conflict_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //
DELIMITER ;
INSERT INTO Appointments (appointment_id,patient_id,doctor_id,appointment_time,status)
VALUES (201,1,2,'2026-05-15 09:00:00','Pending');

INSERT INTO Appointments (appointment_id,patient_id,doctor_id,appointment_time,status)
VALUES (202,3,2,'2026-05-15 09:00:00','Pending');

INSERT INTO Appointments (appointment_id,patient_id,doctor_id,appointment_time,status)
VALUES (203,4,5,'2026-05-16 14:00:00','Pending');

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 201;