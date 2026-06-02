-- imaginary 3 tier organization named Tuesday
CREATE TABLE Tuesday (
    ID INT PRIMARY KEY,                
    Name VARCHAR(100) NOT NULL,       
    SupervisorID INT,                 
    JobTitle VARCHAR(100) NOT NULL,   
    FOREIGN KEY (SupervisorID) REFERENCES Tuesday(ID) 
);


INSERT INTO Tuesday (ID, Name, SupervisorID, JobTitle) VALUES
(1, 'Sir Guyson Krewnairy', NULL, 'CEO'),         
(2, 'Ngolo Kante', 1, 'Vice President'),    
(3, 'Joe Goldberg', 1, 'Vice President'),         
(4, 'Soja Gnabry', 2, 'Manager'), 
(5, 'David White', 3, 'Manager'),
(6, 'Mighty Ducks', 2, 'Manager'),                   
(7, 'Eddie Love', 1, 'Assistant');    

select * from Tuesday 

SELECT 
    e.ID AS EmployeeID, 
    e.Name AS EmployeeName, 
    e.JobTitle AS EmployeeJobTitle, 
    s.Name AS SupervisorName, 
    s.JobTitle AS SupervisorJobTitle
FROM Tuesday e
LEFT JOIN Tuesday s ON e.SupervisorID = s.ID
ORDER BY e.SupervisorID NULLS FIRST, e.ID;

/*
--Apple organizational chart 3 tier, not everyone was included.
CREATE TABLE Apple (
    ID SERIAL PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    JobTitle VARCHAR(100) NOT NULL,
    SupervisorID INT,  
    FOREIGN KEY (SupervisorID) REFERENCES Apple(ID)
);

INSERT INTO Apple (Name, JobTitle, SupervisorID) VALUES
    ('Steve Jobs', 'CEO', NULL),
    
    ('Timothy Cook', 'Chief Operating Officer', 1),
    ('Bob Mansfield', 'SVP Mac Hardware Engineering', 1),
    ('Jeffrey Williams', 'SVP Operations', 1),
    ('Bruce Sewell', 'SVP General Counsel', 1),
    ('Jonathan Ive', 'SVP Industrial Design', 1),
    ('Ronald Johnson', 'SVP Retail', 1),
    ('Peter Oppenheimer', 'SVP Chief Financial Officer', 1),
    ('Philip Schiller', 'SVP Marketing', 1),
    ('Scott Forstall', 'SVP iOS Software', 1),
    
    ('Katie Cotton', 'VP Communications', 2),
    ('Joel Podolny', 'VP', 2),
    ('John Couch', 'VP Education Sales', 3),
    ('Michael Tchao', 'VP iPad Marketing', 3),
    ('Andy Miller', 'VP Advertising', 4),
    ('Craig Federighi', 'VP Engineering', 5),
    ('Eddy Cue', 'VP Services', 5),
    ('Hiroki Asai', 'VP Creative', 6),
    ('Ron Okamoto', 'VP App Store', 6),
    ('Brian Croll', 'VP Mac Marketing', 6),
    ('David Moody', 'VP Marketing', 6),
    ('Isabel Mahe', 'VP Wireless Tech', 7),
    ('Max Paley', 'VP', 7),
    ('Greg Joswiak', 'VP iPod/iPhone Marketing', 8),
    ('Michael Coulbert', 'VP Architecture', 8),
    ('John Wright', 'VP Sales', 8),
    ('Sarah Kain', 'VP Operations', 9),
    ('Gary Wipfler', 'VP Treasurer', 10),
    ('Roger Rosner', 'VP Applications', 10),
    ('Henry Lamirand', 'VP Apps', 10);


SELECT * FROM Apple

SELECT 
    e.ID AS EmployeeID, 
    e.Name AS EmployeeName, 
    e.JobTitle AS EmployeeJobTitle, 
    s.Name AS SupervisorName, 
    s.JobTitle AS SupervisorJobTitle
FROM Apple e
LEFT JOIN Apple s ON e.SupervisorID = s.ID
ORDER BY e.SupervisorID NULLS FIRST, e.ID;
*/
