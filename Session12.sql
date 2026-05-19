-- PHẦN 1:

CREATE DATABASE HotelManagement;
USE HotelManagement;

CREATE TABLE Guests (
    guest_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    points INT DEFAULT 0 CHECK (points >= 0)
);
CREATE TABLE Guest_Profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    guest_id INT UNIQUE,
    address VARCHAR(255),
    birthday DATE,
    national_id VARCHAR(20) UNIQUE NOT NULL,
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id) ON DELETE CASCADE
);

CREATE TABLE Rooms (
    room_id INT AUTO_INCREMENT PRIMARY KEY,
    room_name VARCHAR(50) NOT NULL,
    room_type VARCHAR(50) CHECK (room_type IN ('Standard', 'Deluxe', 'Suite')),
    price_per_night DECIMAL(15, 2) NOT NULL CHECK (price_per_night >= 0),
    room_status VARCHAR(50) DEFAULT 'Available' CHECK (room_status IN ('Available', 'Occupied', 'Maintenance'))
);

CREATE TABLE Bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    guest_id INT,
    check_in_date DATETIME NOT NULL,
    check_out_date DATETIME NOT NULL,
    total_charge DECIMAL(15, 2) NOT NULL DEFAULT 0,
    booking_status VARCHAR(50) DEFAULT 'Pending' CHECK (booking_status IN ('Pending', 'Completed', 'Cancelled')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id) ON DELETE SET NULL
);

CREATE TABLE Room_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT,
    action_type VARCHAR(50) CHECK (action_type IN ('Check-in', 'Check-out', 'Maintenance', 'Cancelled')),
    change_note TEXT,
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id) ON DELETE CASCADE
);

INSERT INTO Guests (guest_id, full_name, email, phone, points) VALUES
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', 0),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', 1000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', 20);

INSERT INTO Guest_Profiles (profile_id, guest_id, address, birthday, national_id) VALUES
(101, 1, '123 Le Loi, Q1, HCM', '1990-05-15', '1234'),
(102, 2, '456 Nguyen Hue, Q1, HCM', '1985-10-20', '2345'),
(103, 3, '789 Phan Chu Trinh, Da Nang', '1995-12-01', '3456'),
(104, 4, '101 Hoang Hoa Tham, Ha Noi', '1988-03-25', '4567'),
(105, 5, '202 Tran Hung Dao, Can Tho', '2000-07-10', '5678');

INSERT INTO Rooms (room_id, room_name, room_type, price_per_night, room_status) VALUES
(1, 'Room 101', 'Standard', 10, 'Available'),
(2, 'Room 202', 'Deluxe', 5, 'Occupied'),
(3, 'Room 303', 'Suite', 50, 'Available'),
(4, 'Room 104', 'Standard', 0, 'Occupied'),
(5, 'Room 205', 'Deluxe', 20, 'Maintenance');

INSERT INTO Bookings (booking_id, guest_id, check_in_date, check_out_date, total_charge, booking_status) VALUES
(1001, 1, '2023-11-15 10:30:00', '2023-11-18 12:00:00', 35500000, 'Completed'),
(1002, 2, '2023-12-01 14:20:00', '2023-12-04 12:00:00', 28000000, 'Completed'),
(1003, 1, '2024-01-10 09:15:00', '2024-01-11 12:00:00', 500000, 'Pending'),
(1004, 3, '2023-05-20 16:45:00', '2023-05-22 12:00:00', 7000000, 'Cancelled'),
(1005, 4, '2024-01-18 11:00:00', '2024-01-20 12:00:00', 1200000, 'Completed');

INSERT INTO Room_Log (log_id, room_id, action_type, change_note, logged_at) VALUES
(1, 1, 'Check-in', 'Guest checked in', '2023-10-01 00:00:00'),
(2, 1, 'Check-out', 'Guest checked out', '2023-11-15 00:00:00'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023-11-20 00:00:00'),
(4, 2, 'Check-in', 'New guest arrival', '2023-11-25 00:00:00'),
(5, 3, 'Maintenance', 'Schedule maintenance', '2023-12-01 00:00:00');

UPDATE Guests 
SET points = points + 200 
WHERE email LIKE '%@gmail.com';

DELETE FROM Room_Log 
WHERE logged_at < '2023-11-10 00:00:00';


-- PHẦN 2

-- Câu 1
SELECT room_name, price_per_night, room_status 
FROM Rooms 
WHERE price_per_night > 1000000 
   OR room_status = 'Maintenance' 
   OR room_type = 'Suite';

-- Câu 2
SELECT full_name, email 
FROM Guests 
WHERE email LIKE '%@gmail.com' 
  AND points BETWEEN 50 AND 300;

-- Câu 3
SELECT * FROM Bookings 
ORDER BY total_charge DESC 
LIMIT 3 OFFSET 1;

-- PHẦN 3


-- Câu 1
SELECT g.full_name, gp.national_id, b.booking_id, b.check_in_date, b.total_charge
FROM Bookings b
JOIN Guests g ON b.guest_id = g.guest_id
JOIN Guest_Profiles gp ON g.guest_id = gp.guest_id;

-- Câu 2
SELECT g.full_name, SUM(b.total_charge) AS total_spent
FROM Guests g
JOIN Bookings b ON g.guest_id = b.guest_id
WHERE b.booking_status = 'Completed'
GROUP BY g.guest_id, g.full_name
HAVING total_spent > 20000000;

-- Câu 3
SELECT * FROM Rooms
WHERE price_per_night = (
    SELECT MAX(r.price_per_night) 
    FROM Rooms r
    WHERE r.room_status IN ('Available', 'Occupied')
);


-- PHẦN 4: INDEX VÀ VIEW

-- Câu 1
CREATE INDEX idx_booking_status_date 
ON Bookings (booking_status, created_at);

-- Câu 2
CREATE OR REPLACE VIEW vw_guest_booking_stats AS
SELECT g.full_name AS `Guest Name`, COUNT(b.booking_id) AS `Tong booking da dat`,
SUM(CASE WHEN b.booking_status <> 'Cancelled' THEN b.total_charge ELSE 0 END) AS `Tong tien da thanh toan`
FROM Guests g
LEFT JOIN Bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.full_name;


-- PHẦN 5
DELIMITER //

-- --- CÂU 1

CREATE PROCEDURE sp_get_all_rooms()
BEGIN
    SELECT * FROM Rooms;
END //

-- 2
CREATE PROCEDURE sp_get_room_by_id(IN p_room_id INT)
BEGIN
    SELECT * FROM Rooms WHERE room_id = p_room_id;
END //

-- 3
CREATE PROCEDURE sp_insert_room(
    IN p_name VARCHAR(50), 
    IN p_type VARCHAR(50), 
    IN p_price DECIMAL(15,2), 
    IN p_status VARCHAR(50)
)
BEGIN
    INSERT INTO Rooms(room_name, room_type, price_per_night, room_status) 
    VALUES (p_name, p_type, p_price, p_status);
END //

-- 4
CREATE PROCEDURE sp_update_room(
    IN p_room_id INT,
    IN p_name VARCHAR(50), 
    IN p_type VARCHAR(50), 
    IN p_price DECIMAL(15,2), 
    IN p_status VARCHAR(50)
)
BEGIN
    UPDATE Rooms 
    SET room_name = p_name, room_type = p_type, price_per_night = p_price, room_status = p_status
    WHERE room_id = p_room_id;
END //

-- 5
CREATE PROCEDURE sp_delete_room(IN p_room_id INT)
BEGIN
    DECLARE v_status VARCHAR(50);
    
    SELECT room_status INTO v_status FROM Rooms WHERE room_id = p_room_id;
    
    IF v_status = 'Occupied' THEN
        SELECT 'Không thể xóa phòng này vì đang có khách lưu trú!' AS Message;
    ELSE
        DELETE FROM Rooms WHERE room_id = p_room_id;
        SELECT 'Xóa phòng thành công!' AS Message;
    END IF;
END //


-- --- CÂU 2
CREATE PROCEDURE sp_get_room_status(IN p_room_id INT)
BEGIN
    DECLARE v_status VARCHAR(50);
    DECLARE v_msg VARCHAR(100);
    
    SELECT room_status INTO v_status FROM Rooms WHERE room_id = p_room_id;
    IF v_status = 'Available' THEN 
        SET v_msg = 'Phong trong';
    ELSEIF v_status = 'Occupied' THEN 
        SET v_msg = 'dang co khach';
    ELSEIF v_status = 'Maintenance' THEN 
        SET v_msg = 'Bao tri';
    ELSE 
        SET v_msg = 'Khong xac đinh';
    END IF;
    
    SELECT v_msg AS RoomStatusMessage;
END //

