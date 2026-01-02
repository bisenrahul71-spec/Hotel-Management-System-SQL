-- SQL GROUP PROJECT
-- Topic Hotel Management System

-- Rahul Bisen   92
-- Pooja Nair    87
-- Sunanda Karmakar  113
-- Harsh Banjan  143
-- ----------------------------------------------------------------

DROP DATABASE IF EXISTS Guest;
CREATE DATABASE Guest;
USE Guest;
CREATE TABLE Guest (
    GuestID INT PRIMARY KEY,
    GuestName VARCHAR(100),
    Phone VARCHAR(15),
    Email VARCHAR(100)
);

CREATE TABLE Room (
    RoomID INT PRIMARY KEY,
    RoomType VARCHAR(50),
    PricePerNight DECIMAL(10,2),
    Status VARCHAR(20)  -- Available / Booked
);

CREATE TABLE Booking (
    BookingID INT PRIMARY KEY,
    GuestID INT,
    RoomID INT,
    CheckIn DATE,
    CheckOut DATE,
    FOREIGN KEY (GuestID) REFERENCES Guest(GuestID),
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID)
);

CREATE TABLE Service (
    ServiceID INT PRIMARY KEY,
    BookingID INT,
    ServiceName VARCHAR(100),
    ServiceCharge DECIMAL(10,2),
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);

CREATE TABLE Payment (
    PaymentID INT PRIMARY KEY,
    BookingID INT,
    TotalAmount DECIMAL(10,2),
    PaymentMode VARCHAR(20),
    PaymentDate DATE,
    FOREIGN KEY (BookingID) REFERENCES Booking(BookingID)
);


INSERT INTO Guest VALUES
(1,'Amit Sharma','9876543210','amit@gmail.com'),
(2,'Riya Mehta','9123456780','riya@gmail.com'),
(3,'John Paul','9988776655','john@gmail.com'),
(4,'Sneha Singh','8877665544','sneha@gmail.com'),
(5,'Karan Patel','7766554433','karan@gmail.com');

INSERT INTO Room VALUES
(101,'Single',1500,'Available'),
(102,'Double',2500,'Available'),
(103,'Deluxe',4000,'Available'),
(104,'Single',1500,'Booked'),
(105,'Deluxe',4000,'Available');

INSERT INTO Booking VALUES
(5001,1,104,'2025-01-05','2025-01-08'),
(5002,2,103,'2025-01-10','2025-01-12'),
(5003,3,101,'2025-01-11','2025-01-15');

INSERT INTO Service VALUES
(1,5001,'Laundry',300),
(2,5001,'Room Service',500),
(3,5002,'Food Order',800),
(4,5003,'Spa',1500);

INSERT INTO Payment VALUES
(1,5001,5600,'UPI','2025-01-08'),
(2,5002,6600,'Card','2025-01-12'),
(3,5003,7500,'Cash','2025-01-15');


-- Business Scenarios Queries

-- Query 1 – Find total service cost used by each booking (JOIN + GROUP BY)
SELECT 
    b.BookingID,
    g.GuestName,
    SUM(s.ServiceCharge) AS TotalServiceCost
FROM Booking b
JOIN Guest g ON b.GuestID = g.GuestID
LEFT JOIN Service s ON b.BookingID = s.BookingID
GROUP BY b.BookingID, g.GuestName;

-- Query 2 – Show rooms that are booked along with guest name (JOIN)
SELECT 
    r.RoomID,
    r.RoomType,
    g.GuestName
FROM Room r
JOIN Booking b ON r.RoomID = b.RoomID
JOIN Guest g ON g.GuestID = b.GuestID;

-- Query 3 – Find guests who have made more than 1 booking (GROUP BY + HAVING)
SELECT 
    GuestID,
    COUNT(*) AS NumberOfBookings
FROM Booking
GROUP BY GuestID
HAVING COUNT(*) > 1;

-- Query 4 – Find total revenue generated per payment mode
SELECT 
    PaymentMode,
    SUM(TotalAmount) AS TotalRevenue
FROM Payment
GROUP BY PaymentMode;

-- Query 5 – Find the average length of stay for all bookings
SELECT 
    AVG(DATEDIFF(CheckOut, CheckIn)) AS AvgStayDays
FROM Booking;

-- Query 6 – List guests who spent more than the average spending (Subquery + HAVING)
SELECT 
    g.GuestName,
    SUM(p.TotalAmount) AS TotalSpent
FROM Guest g
JOIN Booking b ON g.GuestID = b.GuestID
JOIN Payment p ON b.BookingID = p.BookingID
GROUP BY g.GuestName
HAVING SUM(p.TotalAmount) > (
    SELECT AVG(TotalAmount) FROM Payment
);

-- Query 7 – Find rooms that have never been booked (NOT IN)
SELECT RoomID, RoomType
FROM Room
WHERE RoomID NOT IN (
    SELECT RoomID FROM Booking
);

-- Query 8 – Classify rooms into price categories

SELECT 
    RoomID,
    RoomType,
    PricePerNight,
    CASE
        WHEN PricePerNight < 2000 THEN 'Economy'
        WHEN PricePerNight BETWEEN 2000 AND 3500 THEN 'Standard'
        ELSE 'Premium'
    END AS PriceCategory
FROM Room;

-- Query 9 - Complete Booking Details (Guest + Room + Dates)
CREATE VIEW View_BookingDetails AS
SELECT 
    b.BookingID,
    g.GuestName,
    r.RoomType,
    r.PricePerNight,
    b.CheckIn,
    b.CheckOut
FROM Booking b
JOIN Guest g ON b.GuestID = g.GuestID
JOIN Room r ON b.RoomID = r.RoomID;
SELECT * FROM View_BookingDetails;

-- Query 10 - Rank Guests Based on Total Amount Paid
SELECT 
    g.GuestName,
    SUM(p.TotalAmount) AS TotalSpent,
    RANK() OVER (ORDER BY SUM(p.TotalAmount) DESC) AS SpendingRank
FROM Guest g
JOIN Booking b ON g.GuestID = b.GuestID
JOIN Payment p ON b.BookingID = p.BookingID
GROUP BY g.GuestName;






