--adventureWorks sample database provide by microsoft (just for knowing)

use CollegeDB2;

Select *from Students,Courses,StudentCourses;

--indexing on above table for faster lookups
Create NONCLUSTERED INDEX IX_STUDENT_EMAIL on Students(email); --student Email

--composite non clusetered index on major and enrollment year
Create NONCLUSTERED INDEX IX_STUDENTMajor_Year on Students(major,enrollment_year);

--create a unique index on email to prevent duplicates
Create UNIQUE INDEX UQ_Students_Email ON Students(email) WHERE email IS NOT NULL;

--CREATE a non clustered index on studentCourses for common query patterns
CREATE NONCLUSTERED INDEX IX_StudentCourses_Grade ON StudentCourses(semester,grade);

--Analysing Index usage
--Checking existing indexes
SELECT
	t.name AS TableName,
	i.name AS IndexName,
	i.type_desc AS IndexType,
	i.is_unique AS IsUnique
FROM sys.indexes i 
INNER JOIN sys.tables t ON i.object_id = t.object_id
where i.name IS NOT NULL;

--sample Queries based on indexing
Select *from Students where email='newemail@example.com';

--using composite index
Select *from Students where major='Computer Science' and email='newemail@example.com';

--List all the tables in the database
SELECT *FROM sys.tables;
SELECT *FROM sys.schemas;

--Most views in MSSQL server are read only by design? justify How??
--only simple views meeting strict criteria can be updated directly? How?
select *from CS_Students; --simple updatable view(meets all criteria)
select *from StudentEnrollements; --view with join(not directly Updatable)
select OBJECT_DEFINITION(OBJECT_ID('dbo.StudentEnrollement')) as ViewDefinition;

--view with Distinct(not updatable)
CREATE VIEW dbo.UniqueMajors AS
SELECT DISTINCT major FROM Students;

Select *from dbo.UniqueMajors;

--CANNOT update the view because it contains aggregate, or a Distinct or Group by clause or pivot
--A single row in the view may map to multiple rows in the base table.

BEGIN TRY
	PRINT 'Attempting to Update Distinct view..'
	UPDATE UniqueMajors
	SET major = 'Computer&Science'
	Where Major = 'Computer Science'
END TRY

BEGIN CATCH
	PRINT 'update failed(as Expected)';
	PRINT 'Error: ' + ERROR_MESSAGE();
END CATCH


--view with computed column, Your computed column view is updatable because it maps directly to one table.
--Each row in the view maps to exactly one row in the base table.
--Even though name_length is computed, SQL Server knows which base row to update.

Create view StudentNameLengths AS
SELECT student_id,student_name, LEN(student_name) AS name_length
From Students;
Select *from StudentNameLengths;

BEGIN TRY
	PRINT 'Attempting to updated computed column';
	UPDATE StudentNameLengths
	SET student_name = 'JOHN B'
	WHERE name_length = 8;
END TRY
BEGIN CATCH
	PRINT 'UPDATE Failed';
	PRINT 'ERROR' + Error_Message();
END CATCH