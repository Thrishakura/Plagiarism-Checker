CREATE DATABASE PlacementDB;
USE PlacementDB;

CREATE TABLE Students (
    student_id INT PRIMARY KEY,
    name VARCHAR(100),
    branch VARCHAR(50),
    cgpa DECIMAL(3,2)
);

CREATE TABLE Companies (
    company_id INT PRIMARY KEY,
    name VARCHAR(100),
    package DECIMAL(10,2)
);

CREATE TABLE Applications (
    app_id INT PRIMARY KEY,
    student_id INT,
    company_id INT,
    status VARCHAR(20), 
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (company_id) REFERENCES Companies(company_id)
);

CREATE TABLE Interviews (
    interview_id INT PRIMARY KEY,
    app_id INT,
    round VARCHAR(50),
    result VARCHAR(20),
    FOREIGN KEY (app_id) REFERENCES Applications(app_id)
);

CREATE TABLE Offers (
    offer_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    company_id INT,
    offer_date DATE,
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (company_id) REFERENCES Companies(company_id)
);

INSERT INTO Students VALUES
(1, 'Sushrutha', 'CSE', 8.5),
(2, 'Rahul', 'ECE', 7.8),
(3, 'Anjali', 'CSE', 9.1),
(4, 'Kiran', 'EEE', 7.2);

INSERT INTO Companies VALUES
(1, 'TCS', 3.5),
(2, 'Infosys', 4.0),
(3, 'Amazon', 12.0),
(4, 'Wipro', 3.8);

INSERT INTO Applications VALUES
(1, 1, 1, 'Applied'),
(2, 1, 3, 'Selected'),
(3, 2, 2, 'Rejected'),
(4, 3, 3, 'Selected'),
(5, 4, 4, 'Applied');

INSERT INTO Interviews VALUES
(1, 2, 'Technical', 'Passed'),
(2, 2, 'HR', 'Passed'),
(3, 4, 'Technical', 'Passed'),
(4, 4, 'HR', 'Passed');

INSERT INTO Offers (student_id, company_id, offer_date) VALUES
(1, 3, '2025-03-10'),
(3, 3, '2025-03-12');

SELECT s.name AS student, c.name AS company
FROM Students s
JOIN Applications a ON s.student_id = a.student_id
JOIN Companies c ON a.company_id = c.company_id
WHERE a.status = 'Selected';

SELECT name, package
FROM Companies
ORDER BY package DESC
LIMIT 1;

SELECT student_id, COUNT(*) AS total_offers
FROM Offers
GROUP BY student_id
HAVING COUNT(*) > 1;

SELECT c.name, COUNT(*) AS selected_students
FROM Companies c
JOIN Applications a ON c.company_id = a.company_id
WHERE a.status = 'Selected'
GROUP BY c.name;

SELECT s.name, c.name AS company
FROM Students s
JOIN Applications a ON s.student_id = a.student_id
JOIN Companies c ON a.company_id = c.company_id
WHERE a.status = 'Applied';

CREATE VIEW Selected_Students_View AS
SELECT s.name AS student, c.name AS company, c.package
FROM Students s
JOIN Applications a ON s.student_id = a.student_id
JOIN Companies c ON a.company_id = c.company_id
WHERE a.status = 'Selected';

DELIMITER //

CREATE TRIGGER auto_offer
AFTER UPDATE ON Applications
FOR EACH ROW
BEGIN
    IF NEW.status = 'Selected' THEN
        INSERT INTO Offers (student_id, company_id, offer_date)
        VALUES (NEW.student_id, NEW.company_id, CURDATE());
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE GetStudentOffers(IN sid INT)
BEGIN
    SELECT s.name, c.name AS company, c.package
    FROM Offers o
    JOIN Students s ON o.student_id = s.student_id
    JOIN Companies c ON o.company_id = c.company_id
    WHERE s.student_id = sid;
END //

DELIMITER ;

