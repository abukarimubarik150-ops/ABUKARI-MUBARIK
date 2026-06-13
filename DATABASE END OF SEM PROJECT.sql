USE UCC_EdTech;
GO

-- List all tables in the database

SELECT TABLE_NAME
FROM   INFORMATION_SCHEMA.TABLES
WHERE  TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- List all columns in the Students table with data types

-- ============================================================
-- VERIFICATION: Row counts for all tables
-- ============================================================
SELECT 'Departments'  AS TableName, COUNT(*) AS Rows FROM Departments  UNION ALL
SELECT 'Lecturers',   COUNT(*) FROM Lecturers   UNION ALL
SELECT 'Courses',     COUNT(*) FROM Courses     UNION ALL
SELECT 'Students',    COUNT(*) FROM Students    UNION ALL
SELECT 'Enrolments',  COUNT(*) FROM Enrolments  UNION ALL
SELECT 'Assessments', COUNT(*) FROM Assessments UNION ALL
SELECT 'Grades',      COUNT(*) FROM Grades      UNION ALL
SELECT 'Attendance',  COUNT(*) FROM Attendance  UNION ALL
SELECT 'LMS_Activity',COUNT(*) FROM LMS_Activity;
GO

-- ============================================================
-- END OF DATA POPULATION SCRIPT
-- ============================================================

-- Verify all tables were populated
SELECT 'Departments' AS TableName, COUNT(*) AS Rows FROM Departments
UNION ALL
SELECT 'Lecturers', COUNT(*) FROM Lecturers
UNION ALL
SELECT 'Courses', COUNT(*) FROM Courses     
UNION ALL
SELECT 'Students',     COUNT(*) FROM Students    
UNION ALL
SELECT 'Enrolments',   COUNT(*) FROM Enrolments  
UNION ALL
SELECT 'Assessments',  COUNT(*) FROM Assessments 
UNION ALL
SELECT 'Grades',       COUNT(*) FROM Grades      
UNION ALL
SELECT 'Attendance',   COUNT(*) FROM Attendance  
UNION ALL
SELECT 'LMS_Activity', COUNT(*) FROM LMS_Activity;

USE UCC_EdTech;
GO

--===== Orientation Queries — Exploring the Schema =====--

-- List all tables in the database
SELECT TABLE_NAME
FROM   INFORMATION_SCHEMA.TABLES
WHERE  TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- List all columns in the Students table with data types
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE
FROM   INFORMATION_SCHEMA.COLUMNS
WHERE  TABLE_NAME = 'Students'
ORDER BY ORDINAL_POSITION;

-- View all FK relationships in the database
SELECT
    fk.name                         AS ForeignKeyName,
    tp.name                         AS ParentTable,
    cp.name                         AS ParentColumn,
    tr.name                         AS ReferencedTable,
    cr.name                         AS ReferencedColumn
FROM sys.foreign_keys fk
JOIN sys.tables tp             ON fk.parent_object_id       = tp.object_id
JOIN sys.tables tr             ON fk.referenced_object_id   = tr.object_id
JOIN sys.foreign_key_columns c ON fk.object_id              = c.constraint_object_id
JOIN sys.columns cp            ON c.parent_column_id        = cp.column_id
                              AND cp.object_id              = tp.object_id
JOIN sys.columns cr            ON c.referenced_column_id    = cr.column_id
                              AND cr.object_id              = tr.object_id
ORDER BY tp.name;

-- ================================================================
-- SESSION C — BEGINNER QUERIES: SELECT, WHERE, ORDER BY 
-- ================================================================

-- 1. Courses with exactly 3 credit hours, ordered by CourseID.

SELECT * FROM Courses 
WHERE CreditHours = 3 
ORDER BY CourseID;

-- 2. All LMS records where AssignmentSubmissionStatus = 'Not Submitted'.
SELECT * FROM LMS_Activity 
WHERE AssignmentSubmissionStatus = 'Not Submitted';

-- 3. Showing the TOP 10 students by Age (oldest first).
SELECT TOP 10 * FROM Students 
ORDER BY Age DESC;

-- 4. Students whose EnrolmentDate is NULL (missing).
SELECT * FROM Students 
WHERE EnrolmentDate IS NULL;

-- 5. Finding courses at Level 300 or Level 400 using the IN operator.
SELECT * FROM Courses 
WHERE Level IN (300, 400);

-- 6. CHALLENGE: List all Grade records where TotalScore < 50 and Grade is NOT 'F'.
--(Hint: this finds data inconsistencies — explain what this means for data quality.)

SELECT * FROM Grades 
WHERE TotalScore < 50 
  AND Grade <> 'F';

  -- =============================================================
  -- SESSION D: AGGREGATE FUNCTIONS, GROUP BY & HAVING
  -- =============================================================

--total number of LMS logins per course (SUM of LoginFrequency, GROUP BY CourseID).
SELECT CourseID, SUM(LoginFrequency) AS TotalLogins
FROM LMS_Activity
GROUP BY CourseID;

--List programmes where the average attendance percentage is below 65%.
SELECT s.Programme, ROUND(AVG(a.AttendancePercentage), 2) AS AvgAttendance
FROM Students s
JOIN Attendance a ON s.StudentID = a.StudentID
GROUP BY s.Programme
HAVING AVG(a.AttendancePercentage) < 65;

--Show grade distribution: count of A, B+, B, C+, C, D, F grades (GROUP BY Grade).
SELECT Grade, COUNT(*) AS GradeCount
FROM Grades
GROUP BY Grade
ORDER BY GradeCount DESC; -- Shows the most common grade first

--Find lecturers who teach more than 2 courses (GROUP BY LecturerID, HAVING COUNT > 2).
SELECT LecturerID, COUNT(CourseID) AS CoursesTaught
FROM Courses
GROUP BY LecturerID
HAVING COUNT(CourseID) > 2;

--CHALLENGE: Showing each region with the count of students and the pass rate percentage.
--(Use a JOIN between Students, Grades; GROUP BY Region).
SELECT 
    s.Region, 
    COUNT(DISTINCT s.StudentID) AS TotalStudents,
    CAST(SUM(CASE WHEN g.Grade <> 'F' THEN 1 ELSE 0 END) * 100.0 / COUNT(g.Grade) AS DECIMAL(10,2)) AS PassRatePercentage
FROM Students s
JOIN Grades g ON s.StudentID = g.StudentID
GROUP BY s.Region
ORDER BY PassRatePercentage DESC;

-- ==========================================
-- SESSION E: JOIN OPERATIONS
-- ==========================================

-- 1. Finding the total number of LMS logins per course (SUM of LoginFrequency, GROUP BY CourseID).
SELECT 
    CourseID,
    SUM(LoginFrequency) AS TotalLogins
FROM LMS_Activity
GROUP BY CourseID;

-- 2. Listing programmes where the average attendance percentage is below 65%.
SELECT 
    s.Programme,
    AVG(a.AttendancePercentage) AS AverageAttendance
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY s.Programme
HAVING AVG(a.AttendancePercentage) < 65;

-- 3. Show grade distribution: count of A, B+, B, C+, C, D, F grades (GROUP BY Grade).
SELECT 
    Grade,
    COUNT(*) AS GradeCount
FROM Grades
GROUP BY Grade
ORDER BY Grade;

-- 4. Find lecturers who teach more than 2 courses (GROUP BY LecturerID, HAVING COUNT > 2).
SELECT 
    LecturerID,
    COUNT(CourseID) AS NumberOfCourses
FROM Courses
GROUP BY LecturerID
HAVING COUNT(CourseID) > 2;

-- 5. CHALLENGE: Showing each region with the count of students and the pass rate percentage.
SELECT 
    s.Region,
    COUNT(DISTINCT s.StudentID) AS TotalStudents,
    ROUND(
        (SUM(CASE WHEN g.Grade <> 'F' THEN 1 ELSE 0 END) * 100.0) 
        / COUNT(g.Grade),
        2
    ) AS PassRatePercentage
FROM Students s
JOIN Grades g
    ON s.StudentID = g.StudentID
GROUP BY s.Region
ORDER BY PassRatePercentage DESC;

--===== INNER JOIN: Student Names + Grades + Course Names =====--

-- E1. Student names with their grades and course names
SELECT 
    s.FirstName + ' ' + s.LastName AS StudentName,
    c.CourseName,
    g.Grade
FROM Students s
JOIN Grades g  ON s.StudentID = g.StudentID
JOIN Courses c ON g.CourseID  = c.CourseID;


--E2a: All students and their grades (includes NULLs for those without grades):
SELECT 
    s.FirstName + ' ' + s.LastName AS StudentName,
    g.Grade
FROM Students s
LEFT JOIN Grades g ON s.StudentID = g.StudentID;

--E2b: students who have NO grade records at all:
SELECT 
    s.FirstName + ' ' + s.LastName AS StudentName
FROM Students s
LEFT JOIN Grades g ON s.StudentID = g.StudentID
WHERE g.Grade IS NULL;

-- E3. Complete academic record: student + grades + course + lecturer + department
-- This joins 5 tables to provide a comprehensive report [cite: 65, 66]

SELECT 
    s.StudentID, 
    s.FirstName + ' ' + s.LastName AS [Student Name], -- Concatenation 
    d.DepartmentName AS [Department],
    c.CourseName AS [Course],
    l.FirstName + ' ' + l.LastName AS [Lecturer],
    g.TotalScore,
    g.Grade,
    g.Remarks
FROM Students s
JOIN Departments d ON s.DepartmentID = d.DepartmentID -- Join Students to Dept 
JOIN Grades g      ON s.StudentID    = g.StudentID    -- Join Students to Grades 
JOIN Courses c     ON g.CourseID     = c.CourseID     -- Join Grades to Courses 
JOIN Lecturers l   ON c.LecturerID   = l.LecturerID;  -- Join Courses to Lecturers 
GO

-- E4. Lecturer performance overview
SELECT 
    l.FirstName + ' ' + l.LastName,
    COUNT(g.StudentID) AS [Total Students Taught],
    ROUND(AVG(g.TotalScore), 2) AS [Average Class Score],
    ROUND(AVG(g.GPAPoints), 2) AS [Average GPA]
FROM Lecturers l
JOIN Courses c ON l.LecturerID = c.LecturerID -- Links Lecturers to their Courses [cite: 33]
JOIN Grades g  ON c.CourseID   = g.CourseID   -- Links Courses to student Grades [cite: 33]
GROUP BY l.FirstName + ' ' + l.LastName
ORDER BY [Average Class Score] DESC; -- Ranks the highest performing classes first 
GO

-- =======================================
-- SESSION F - SUBQUERIES 
-- =======================================
-- 1. Find all students whose GPA is above the average GPA for their own programme.

SELECT GradeID, StudentID, CourseID, Semester, GPAPoints 
FROM Grades g1
WHERE GPAPoints > (SELECT AVG(G2.GPAPoints)
FROM Grades g2
WHERE g1.CourseID = g2.CourseID
);

-- 2. List courses that have never had a failing student.
SELECT CourseID, CourseName
FROM Courses
WHERE CourseID NOT IN (
    SELECT CourseID
    FROM Grades
    WHERE Grade = 'F'
);

-- 3. students who are enrolled but have NO LMS activity record
SELECT StudentID, FirstName + ' ' + LastName
FROM Students
WHERE StudentID IN (
    SELECT StudentID
    FROM Enrolments
)
AND StudentID NOT IN (
    SELECT StudentID
    FROM LMS_Activity
);

-- 4. Finding the top 3 courses by pass rate
SELECT TOP 3
    CourseID,
    PassRate
FROM (
    SELECT
        CourseID,
        (SUM(CASE WHEN Grade <> 'F' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS PassRate
    FROM Grades
    GROUP BY CourseID
) AS CoursePassRates
ORDER BY PassRate DESC;

-- ========================================
--- VIEWS IN SQL SERVER 
-- ========================================

-- View 1 — Full Student Performance

-- Create the view (run once)
SELECT
    s.StudentID, s.FirstName, s.LastName,
    s.Gender,    s.Age,       s.Programme,
    s.Level,     s.Region,    s.Status,
    d.DepartmentName,
    c.CourseID,  c.CourseName, c.CreditHours, c.Semester,
    g.AssignmentScore, g.QuizScore, g.MidSemScore, g.ExamScore,
    g.TotalScore, g.Grade, g.GPAPoints, g.Remarks,
    a.AttendancePercentage, a.ClassesMissed, a.ParticipationLevel
FROM   Students s
JOIN   Departments d ON s.DepartmentID = d.DepartmentID
JOIN   Grades g      ON s.StudentID    = g.StudentID
JOIN   Courses c     ON g.CourseID     = c.CourseID
JOIN   Attendance a  ON s.StudentID    = a.StudentID
                    AND c.CourseID     = a.CourseID;
GO


-- Query it like a table

SELECT TOP 20 *
FROM   vw_StudentPerformance
WHERE  Programme = 'BSc Educational Technology'
ORDER BY TotalScore DESC;
GO

-- View 2 — At-Risk Students with Risk Category

CREATE VIEW vw_AtRiskStudents AS
SELECT
    s.StudentID,
    s.FirstName + ' ' + s.LastName AS FullName,
    s.Programme, s.Level, s.Region, s.Status,
    ROUND(AVG(g.TotalScore), 2)              AS AvgScore,
    ROUND(AVG(g.GPAPoints), 2)               AS AvgGPA,
    ROUND(AVG(a.AttendancePercentage), 1)    AS AvgAttendance,
    ROUND(AVG(CAST(lms.LoginFrequency AS DECIMAL(10,1))), 1) AS AvgLogins,
    COUNT(CASE WHEN g.Grade = 'F' THEN 1 END) AS FailedCourses,
    CASE
        WHEN AVG(g.TotalScore) < 50
          OR AVG(a.AttendancePercentage) < 50
          OR COUNT(CASE WHEN g.Grade = 'F' THEN 1 END) >= 2
        THEN 'HIGH RISK'
        WHEN AVG(g.TotalScore) < 60
          OR AVG(a.AttendancePercentage) < 65
        THEN 'MODERATE RISK'
        ELSE 'LOW RISK'
    END AS RiskCategory
FROM   Students s
JOIN   Grades g         ON s.StudentID = g.StudentID
JOIN   Attendance a     ON s.StudentID = a.StudentID
                       AND g.CourseID  = a.CourseID
JOIN   LMS_Activity lms ON s.StudentID = lms.StudentID
                       AND g.CourseID  = lms.CourseID
WHERE  g.TotalScore IS NOT NULL
  AND  a.AttendancePercentage BETWEEN 0 AND 100
GROUP BY
    s.StudentID, s.FirstName, s.LastName,
    s.Programme, s.Level, s.Region, s.Status;
GO


-- Showing only high-risk students

SELECT * FROM vw_AtRiskStudents
WHERE RiskCategory = 'HIGH RISK'
ORDER BY AvgScore ASC;

--===== SESSION H — DATA QUALITY AUDIT LAB =====--

-- H2. Count of all missing values across key fields
SELECT 'Students - Missing Age'              AS Issue,
       COUNT(*)                              AS AffectedRows
FROM   Students WHERE Age IS NULL
UNION ALL
SELECT 'Students - Missing EnrolmentDate',   COUNT(*)
FROM   Students WHERE EnrolmentDate IS NULL
UNION ALL
SELECT 'Grades - Missing TotalScore',        COUNT(*)
FROM   Grades WHERE TotalScore IS NULL
UNION ALL
SELECT 'Grades - Missing GPAPoints',         COUNT(*)
FROM   Grades WHERE GPAPoints IS NULL
UNION ALL
SELECT 'LMS - Missing TimeSpentHours',       COUNT(*)
FROM   LMS_Activity WHERE TimeSpentHours IS NULL
UNION ALL
SELECT 'Attendance - Missing ClassesMissed', COUNT(*)
FROM   Attendance WHERE ClassesMissed IS NULL
ORDER BY AffectedRows DESC;

--UPDATED statement that sets all lowercase Grade values to UPPER(Grade).
UPDATE Grades SET Grade = UPPER(Grade) WHERE Grade <> UPPER(Grade);