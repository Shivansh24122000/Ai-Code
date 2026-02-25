/*
    Office Management System - Database Script
    SQL Server: LAPTOP-325
    Database: Shivansh
*/

IF DB_ID('Shivansh') IS NULL
BEGIN
    CREATE DATABASE Shivansh;
END
GO

USE Shivansh;
GO

-- =============================
-- MASTER TABLES
-- =============================
IF OBJECT_ID('dbo.Roles', 'U') IS NOT NULL DROP TABLE dbo.Roles;
CREATE TABLE dbo.Roles
(
    RoleId INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE,
    IsSystemRole BIT NOT NULL CONSTRAINT DF_Roles_IsSystemRole DEFAULT(1),
    CreatedOn DATETIME NOT NULL CONSTRAINT DF_Roles_CreatedOn DEFAULT(GETDATE())
);
GO

IF OBJECT_ID('dbo.Departments', 'U') IS NOT NULL DROP TABLE dbo.Departments;
CREATE TABLE dbo.Departments
(
    DepartmentId INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentCode NVARCHAR(20) NOT NULL UNIQUE,
    DepartmentName NVARCHAR(100) NOT NULL UNIQUE,
    ManagerEmployeeId INT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Departments_IsActive DEFAULT(1),
    CreatedOn DATETIME NOT NULL CONSTRAINT DF_Departments_CreatedOn DEFAULT(GETDATE())
);
GO

IF OBJECT_ID('dbo.Designations', 'U') IS NOT NULL DROP TABLE dbo.Designations;
CREATE TABLE dbo.Designations
(
    DesignationId INT IDENTITY(1,1) PRIMARY KEY,
    DesignationName NVARCHAR(100) NOT NULL UNIQUE,
    IsActive BIT NOT NULL CONSTRAINT DF_Designations_IsActive DEFAULT(1)
);
GO

IF OBJECT_ID('dbo.LeaveTypes', 'U') IS NOT NULL DROP TABLE dbo.LeaveTypes;
CREATE TABLE dbo.LeaveTypes
(
    LeaveTypeId INT IDENTITY(1,1) PRIMARY KEY,
    LeaveTypeName NVARCHAR(50) NOT NULL UNIQUE,
    AnnualQuota DECIMAL(5,2) NOT NULL
);
GO

IF OBJECT_ID('dbo.AssetCategories', 'U') IS NOT NULL DROP TABLE dbo.AssetCategories;
CREATE TABLE dbo.AssetCategories
(
    AssetCategoryId INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL UNIQUE
);
GO

-- =============================
-- CORE TABLES
-- =============================
IF OBJECT_ID('dbo.Employees', 'U') IS NOT NULL DROP TABLE dbo.Employees;
CREATE TABLE dbo.Employees
(
    EmployeeId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeCode AS ('EMP' + RIGHT('00000' + CAST(EmployeeId AS VARCHAR(5)), 5)) PERSISTED,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    Mobile NVARCHAR(15) NOT NULL,
    DateOfBirth DATE NULL,
    DateOfJoining DATE NOT NULL,
    DepartmentId INT NOT NULL,
    DesignationId INT NOT NULL,
    RoleId INT NOT NULL,
    BaseSalary DECIMAL(18,2) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Employees_IsActive DEFAULT(1),
    CreatedOn DATETIME NOT NULL CONSTRAINT DF_Employees_CreatedOn DEFAULT(GETDATE()),
    UpdatedOn DATETIME NULL,
    CONSTRAINT FK_Employees_Departments FOREIGN KEY (DepartmentId) REFERENCES dbo.Departments(DepartmentId),
    CONSTRAINT FK_Employees_Designations FOREIGN KEY (DesignationId) REFERENCES dbo.Designations(DesignationId),
    CONSTRAINT FK_Employees_Roles FOREIGN KEY (RoleId) REFERENCES dbo.Roles(RoleId)
);
GO

ALTER TABLE dbo.Departments
ADD CONSTRAINT FK_Departments_Manager FOREIGN KEY (ManagerEmployeeId) REFERENCES dbo.Employees(EmployeeId);
GO

IF OBJECT_ID('dbo.UserCredentials', 'U') IS NOT NULL DROP TABLE dbo.UserCredentials;
CREATE TABLE dbo.UserCredentials
(
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL UNIQUE,
    UserName NVARCHAR(100) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(512) NOT NULL,
    PasswordSalt NVARCHAR(256) NOT NULL,
    IsLocked BIT NOT NULL CONSTRAINT DF_UserCredentials_IsLocked DEFAULT(0),
    LastLogin DATETIME NULL,
    PasswordChangedOn DATETIME NOT NULL CONSTRAINT DF_UserCredentials_PasswordChangedOn DEFAULT(GETDATE()),
    CONSTRAINT FK_UserCredentials_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.EmployeeDocuments', 'U') IS NOT NULL DROP TABLE dbo.EmployeeDocuments;
CREATE TABLE dbo.EmployeeDocuments
(
    DocumentId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    DocumentType NVARCHAR(50) NOT NULL,
    FileName NVARCHAR(250) NOT NULL,
    FilePath NVARCHAR(500) NOT NULL,
    UploadedOn DATETIME NOT NULL CONSTRAINT DF_EmployeeDocuments_UploadedOn DEFAULT(GETDATE()),
    CONSTRAINT FK_EmployeeDocuments_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.Attendance', 'U') IS NOT NULL DROP TABLE dbo.Attendance;
CREATE TABLE dbo.Attendance
(
    AttendanceId BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    AttendanceDate DATE NOT NULL,
    CheckInTime DATETIME NOT NULL,
    CheckOutTime DATETIME NULL,
    WorkedHours DECIMAL(5,2) NULL,
    IsLate BIT NOT NULL CONSTRAINT DF_Attendance_IsLate DEFAULT(0),
    IsManualOverride BIT NOT NULL CONSTRAINT DF_Attendance_IsManualOverride DEFAULT(0),
    Remarks NVARCHAR(300) NULL,
    CONSTRAINT UQ_Attendance_EmployeeDate UNIQUE(EmployeeId, AttendanceDate),
    CONSTRAINT FK_Attendance_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.LeaveApplications', 'U') IS NOT NULL DROP TABLE dbo.LeaveApplications;
CREATE TABLE dbo.LeaveApplications
(
    LeaveApplicationId BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    LeaveTypeId INT NOT NULL,
    FromDate DATE NOT NULL,
    ToDate DATE NOT NULL,
    Days DECIMAL(5,2) NOT NULL,
    Reason NVARCHAR(500) NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_LeaveApplications_Status DEFAULT('Pending'),
    ApprovedByEmployeeId INT NULL,
    ApprovedOn DATETIME NULL,
    CreatedOn DATETIME NOT NULL CONSTRAINT DF_LeaveApplications_CreatedOn DEFAULT(GETDATE()),
    CONSTRAINT FK_LeaveApplications_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId),
    CONSTRAINT FK_LeaveApplications_LeaveTypes FOREIGN KEY (LeaveTypeId) REFERENCES dbo.LeaveTypes(LeaveTypeId),
    CONSTRAINT FK_LeaveApplications_Approver FOREIGN KEY (ApprovedByEmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.LeaveBalances', 'U') IS NOT NULL DROP TABLE dbo.LeaveBalances;
CREATE TABLE dbo.LeaveBalances
(
    LeaveBalanceId BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    LeaveTypeId INT NOT NULL,
    YearNo INT NOT NULL,
    Entitled DECIMAL(5,2) NOT NULL,
    Availed DECIMAL(5,2) NOT NULL CONSTRAINT DF_LeaveBalances_Availed DEFAULT(0),
    Balance AS (Entitled - Availed) PERSISTED,
    CONSTRAINT UQ_LeaveBalance UNIQUE(EmployeeId, LeaveTypeId, YearNo),
    CONSTRAINT FK_LeaveBalances_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId),
    CONSTRAINT FK_LeaveBalances_LeaveTypes FOREIGN KEY (LeaveTypeId) REFERENCES dbo.LeaveTypes(LeaveTypeId)
);
GO

IF OBJECT_ID('dbo.Payroll', 'U') IS NOT NULL DROP TABLE dbo.Payroll;
CREATE TABLE dbo.Payroll
(
    PayrollId BIGINT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    SalaryMonth INT NOT NULL,
    SalaryYear INT NOT NULL,
    BasicPay DECIMAL(18,2) NOT NULL,
    Bonus DECIMAL(18,2) NOT NULL CONSTRAINT DF_Payroll_Bonus DEFAULT(0),
    Deductions DECIMAL(18,2) NOT NULL CONSTRAINT DF_Payroll_Deductions DEFAULT(0),
    NetPay AS (BasicPay + Bonus - Deductions) PERSISTED,
    ProcessedOn DATETIME NOT NULL CONSTRAINT DF_Payroll_ProcessedOn DEFAULT(GETDATE()),
    PayslipPath NVARCHAR(500) NULL,
    CONSTRAINT UQ_Payroll_EmployeeMonth UNIQUE(EmployeeId, SalaryMonth, SalaryYear),
    CONSTRAINT FK_Payroll_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.Tasks', 'U') IS NOT NULL DROP TABLE dbo.Tasks;
CREATE TABLE dbo.Tasks
(
    TaskId BIGINT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    AssignedToEmployeeId INT NOT NULL,
    AssignedByEmployeeId INT NOT NULL,
    Priority NVARCHAR(20) NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Tasks_Status DEFAULT('Open'),
    StartDate DATE NOT NULL,
    DueDate DATE NOT NULL,
    CompletedOn DATETIME NULL,
    CONSTRAINT FK_Tasks_AssignedTo FOREIGN KEY (AssignedToEmployeeId) REFERENCES dbo.Employees(EmployeeId),
    CONSTRAINT FK_Tasks_AssignedBy FOREIGN KEY (AssignedByEmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.TaskComments', 'U') IS NOT NULL DROP TABLE dbo.TaskComments;
CREATE TABLE dbo.TaskComments
(
    CommentId BIGINT IDENTITY(1,1) PRIMARY KEY,
    TaskId BIGINT NOT NULL,
    CommentByEmployeeId INT NOT NULL,
    CommentText NVARCHAR(1000) NOT NULL,
    CommentOn DATETIME NOT NULL CONSTRAINT DF_TaskComments_CommentOn DEFAULT(GETDATE()),
    CONSTRAINT FK_TaskComments_Tasks FOREIGN KEY (TaskId) REFERENCES dbo.Tasks(TaskId),
    CONSTRAINT FK_TaskComments_Employees FOREIGN KEY (CommentByEmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.Assets', 'U') IS NOT NULL DROP TABLE dbo.Assets;
CREATE TABLE dbo.Assets
(
    AssetId BIGINT IDENTITY(1,1) PRIMARY KEY,
    AssetCategoryId INT NOT NULL,
    AssetCode NVARCHAR(50) NOT NULL UNIQUE,
    AssetName NVARCHAR(200) NOT NULL,
    SerialNumber NVARCHAR(100) NULL,
    PurchaseDate DATE NULL,
    ConditionStatus NVARCHAR(50) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Assets_IsActive DEFAULT(1),
    CONSTRAINT FK_Assets_Categories FOREIGN KEY (AssetCategoryId) REFERENCES dbo.AssetCategories(AssetCategoryId)
);
GO

IF OBJECT_ID('dbo.AssetAssignments', 'U') IS NOT NULL DROP TABLE dbo.AssetAssignments;
CREATE TABLE dbo.AssetAssignments
(
    AssetAssignmentId BIGINT IDENTITY(1,1) PRIMARY KEY,
    AssetId BIGINT NOT NULL,
    EmployeeId INT NOT NULL,
    AssignedOn DATETIME NOT NULL CONSTRAINT DF_AssetAssignments_AssignedOn DEFAULT(GETDATE()),
    ExpectedReturnOn DATE NULL,
    ReturnedOn DATETIME NULL,
    ConditionOnReturn NVARCHAR(100) NULL,
    Remarks NVARCHAR(500) NULL,
    IsReturned AS (CASE WHEN ReturnedOn IS NULL THEN 0 ELSE 1 END) PERSISTED,
    CONSTRAINT FK_AssetAssignments_Assets FOREIGN KEY (AssetId) REFERENCES dbo.Assets(AssetId),
    CONSTRAINT FK_AssetAssignments_Employees FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.Notices', 'U') IS NOT NULL DROP TABLE dbo.Notices;
CREATE TABLE dbo.Notices
(
    NoticeId BIGINT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(250) NOT NULL,
    Body NVARCHAR(MAX) NOT NULL,
    AttachmentPath NVARCHAR(500) NULL,
    PublishFrom DATE NOT NULL,
    PublishTo DATE NOT NULL,
    CreatedByEmployeeId INT NOT NULL,
    CreatedOn DATETIME NOT NULL CONSTRAINT DF_Notices_CreatedOn DEFAULT(GETDATE()),
    IsActive BIT NOT NULL CONSTRAINT DF_Notices_IsActive DEFAULT(1),
    CONSTRAINT FK_Notices_Employees FOREIGN KEY (CreatedByEmployeeId) REFERENCES dbo.Employees(EmployeeId)
);
GO

IF OBJECT_ID('dbo.ErrorLogs', 'U') IS NOT NULL DROP TABLE dbo.ErrorLogs;
CREATE TABLE dbo.ErrorLogs
(
    ErrorLogId BIGINT IDENTITY(1,1) PRIMARY KEY,
    ErrorMessage NVARCHAR(MAX) NOT NULL,
    StackTrace NVARCHAR(MAX) NULL,
    Source NVARCHAR(500) NULL,
    LoggedOn DATETIME NOT NULL CONSTRAINT DF_ErrorLogs_LoggedOn DEFAULT(GETDATE()),
    LoggedBy NVARCHAR(150) NULL
);
GO

-- =============================
-- INDEXES
-- =============================
CREATE INDEX IX_Employees_DepartmentId ON dbo.Employees(DepartmentId);
CREATE INDEX IX_Employees_RoleId ON dbo.Employees(RoleId);
CREATE INDEX IX_Attendance_Date ON dbo.Attendance(AttendanceDate);
CREATE INDEX IX_Leave_Status ON dbo.LeaveApplications(Status);
CREATE INDEX IX_Payroll_MonthYear ON dbo.Payroll(SalaryMonth, SalaryYear);
CREATE INDEX IX_Tasks_StatusDueDate ON dbo.Tasks(Status, DueDate);
CREATE INDEX IX_Notices_ActiveDates ON dbo.Notices(IsActive, PublishFrom, PublishTo);
GO

-- =============================
-- SEED DATA
-- =============================
INSERT INTO dbo.Roles(RoleName) VALUES
('Super Admin'), ('HR'), ('Manager'), ('Employee');

INSERT INTO dbo.Departments(DepartmentCode, DepartmentName) VALUES
('IT', 'IT'), ('HR', 'HR'), ('ACC', 'Accounts'), ('SAL', 'Sales');

INSERT INTO dbo.Designations(DesignationName) VALUES
('Software Engineer'), ('HR Executive'), ('Accounts Officer'), ('Sales Executive'), ('Manager');

INSERT INTO dbo.LeaveTypes(LeaveTypeName, AnnualQuota) VALUES
('Casual', 12), ('Sick', 10), ('Paid', 15), ('Work From Home', 24);

INSERT INTO dbo.AssetCategories(CategoryName) VALUES
('Laptop'), ('Monitor'), ('Keyboard'), ('Mouse'), ('Phone');
GO

-- =============================
-- STORED PROCEDURES
-- =============================
IF OBJECT_ID('dbo.usp_Employee_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Employee_Insert;
GO
CREATE PROCEDURE dbo.usp_Employee_Insert
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Email NVARCHAR(150),
    @Mobile NVARCHAR(15),
    @DateOfBirth DATE = NULL,
    @DateOfJoining DATE,
    @DepartmentId INT,
    @DesignationId INT,
    @RoleId INT,
    @BaseSalary DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Employees(FirstName, LastName, Email, Mobile, DateOfBirth, DateOfJoining, DepartmentId, DesignationId, RoleId, BaseSalary)
    VALUES(@FirstName, @LastName, @Email, @Mobile, @DateOfBirth, @DateOfJoining, @DepartmentId, @DesignationId, @RoleId, @BaseSalary);

    SELECT SCOPE_IDENTITY() AS EmployeeId;
END
GO

IF OBJECT_ID('dbo.usp_Employee_Update', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Employee_Update;
GO
CREATE PROCEDURE dbo.usp_Employee_Update
    @EmployeeId INT,
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Email NVARCHAR(150),
    @Mobile NVARCHAR(15),
    @DepartmentId INT,
    @DesignationId INT,
    @RoleId INT,
    @BaseSalary DECIMAL(18,2),
    @IsActive BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Employees
    SET FirstName = @FirstName,
        LastName = @LastName,
        Email = @Email,
        Mobile = @Mobile,
        DepartmentId = @DepartmentId,
        DesignationId = @DesignationId,
        RoleId = @RoleId,
        BaseSalary = @BaseSalary,
        IsActive = @IsActive,
        UpdatedOn = GETDATE()
    WHERE EmployeeId = @EmployeeId;
END
GO

IF OBJECT_ID('dbo.usp_Employee_Delete', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Employee_Delete;
GO
CREATE PROCEDURE dbo.usp_Employee_Delete
    @EmployeeId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Employees SET IsActive = 0, UpdatedOn = GETDATE() WHERE EmployeeId = @EmployeeId;
END
GO

IF OBJECT_ID('dbo.usp_Employee_GetById', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Employee_GetById;
GO
CREATE PROCEDURE dbo.usp_Employee_GetById
    @EmployeeId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM dbo.Employees WHERE EmployeeId = @EmployeeId;
END
GO

IF OBJECT_ID('dbo.usp_Employee_GetAll', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Employee_GetAll;
GO
CREATE PROCEDURE dbo.usp_Employee_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.*, d.DepartmentName, g.DesignationName, r.RoleName
    FROM dbo.Employees e
    INNER JOIN dbo.Departments d ON e.DepartmentId = d.DepartmentId
    INNER JOIN dbo.Designations g ON e.DesignationId = g.DesignationId
    INNER JOIN dbo.Roles r ON e.RoleId = r.RoleId
    ORDER BY e.EmployeeId DESC;
END
GO

IF OBJECT_ID('dbo.usp_Department_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Department_Insert;
GO
CREATE PROCEDURE dbo.usp_Department_Insert @DepartmentCode NVARCHAR(20), @DepartmentName NVARCHAR(100), @ManagerEmployeeId INT = NULL
AS
BEGIN
    INSERT INTO dbo.Departments(DepartmentCode, DepartmentName, ManagerEmployeeId)
    VALUES(@DepartmentCode, @DepartmentName, @ManagerEmployeeId);
END
GO

IF OBJECT_ID('dbo.usp_Attendance_CheckIn', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Attendance_CheckIn;
GO
CREATE PROCEDURE dbo.usp_Attendance_CheckIn @EmployeeId INT, @CheckInTime DATETIME
AS
BEGIN
    DECLARE @IsLate BIT = CASE WHEN CAST(@CheckInTime AS TIME) > '09:30:00' THEN 1 ELSE 0 END;
    INSERT INTO dbo.Attendance(EmployeeId, AttendanceDate, CheckInTime, IsLate)
    VALUES(@EmployeeId, CAST(@CheckInTime AS DATE), @CheckInTime, @IsLate);
END
GO

IF OBJECT_ID('dbo.usp_Attendance_CheckOut', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Attendance_CheckOut;
GO
CREATE PROCEDURE dbo.usp_Attendance_CheckOut @EmployeeId INT, @CheckOutTime DATETIME
AS
BEGIN
    UPDATE dbo.Attendance
    SET CheckOutTime = @CheckOutTime,
        WorkedHours = DATEDIFF(MINUTE, CheckInTime, @CheckOutTime) / 60.0
    WHERE EmployeeId = @EmployeeId AND AttendanceDate = CAST(@CheckOutTime AS DATE);
END
GO

IF OBJECT_ID('dbo.usp_Leave_Apply', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Leave_Apply;
GO
CREATE PROCEDURE dbo.usp_Leave_Apply
    @EmployeeId INT, @LeaveTypeId INT, @FromDate DATE, @ToDate DATE, @Days DECIMAL(5,2), @Reason NVARCHAR(500)
AS
BEGIN
    INSERT INTO dbo.LeaveApplications(EmployeeId, LeaveTypeId, FromDate, ToDate, Days, Reason)
    VALUES(@EmployeeId, @LeaveTypeId, @FromDate, @ToDate, @Days, @Reason);
END
GO

IF OBJECT_ID('dbo.usp_Leave_ApproveReject', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Leave_ApproveReject;
GO
CREATE PROCEDURE dbo.usp_Leave_ApproveReject
    @LeaveApplicationId BIGINT, @Status NVARCHAR(20), @ApprovedByEmployeeId INT
AS
BEGIN
    UPDATE dbo.LeaveApplications
    SET Status = @Status, ApprovedByEmployeeId = @ApprovedByEmployeeId, ApprovedOn = GETDATE()
    WHERE LeaveApplicationId = @LeaveApplicationId;
END
GO

IF OBJECT_ID('dbo.usp_Payroll_Process', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Payroll_Process;
GO
CREATE PROCEDURE dbo.usp_Payroll_Process
    @EmployeeId INT, @SalaryMonth INT, @SalaryYear INT, @BasicPay DECIMAL(18,2), @Bonus DECIMAL(18,2), @Deductions DECIMAL(18,2)
AS
BEGIN
    INSERT INTO dbo.Payroll(EmployeeId, SalaryMonth, SalaryYear, BasicPay, Bonus, Deductions)
    VALUES(@EmployeeId, @SalaryMonth, @SalaryYear, @BasicPay, @Bonus, @Deductions);
END
GO

IF OBJECT_ID('dbo.usp_Task_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Task_Insert;
GO
CREATE PROCEDURE dbo.usp_Task_Insert
    @Title NVARCHAR(200), @Description NVARCHAR(MAX), @AssignedToEmployeeId INT, @AssignedByEmployeeId INT,
    @Priority NVARCHAR(20), @StartDate DATE, @DueDate DATE
AS
BEGIN
    INSERT INTO dbo.Tasks(Title, Description, AssignedToEmployeeId, AssignedByEmployeeId, Priority, StartDate, DueDate)
    VALUES(@Title, @Description, @AssignedToEmployeeId, @AssignedByEmployeeId, @Priority, @StartDate, @DueDate);
END
GO

IF OBJECT_ID('dbo.usp_Asset_Assign', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Asset_Assign;
GO
CREATE PROCEDURE dbo.usp_Asset_Assign @AssetId BIGINT, @EmployeeId INT, @ExpectedReturnOn DATE = NULL, @Remarks NVARCHAR(500) = NULL
AS
BEGIN
    INSERT INTO dbo.AssetAssignments(AssetId, EmployeeId, ExpectedReturnOn, Remarks)
    VALUES(@AssetId, @EmployeeId, @ExpectedReturnOn, @Remarks);
END
GO

IF OBJECT_ID('dbo.usp_Notice_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Notice_Insert;
GO
CREATE PROCEDURE dbo.usp_Notice_Insert
    @Title NVARCHAR(250), @Body NVARCHAR(MAX), @AttachmentPath NVARCHAR(500), @PublishFrom DATE, @PublishTo DATE, @CreatedByEmployeeId INT
AS
BEGIN
    INSERT INTO dbo.Notices(Title, Body, AttachmentPath, PublishFrom, PublishTo, CreatedByEmployeeId)
    VALUES(@Title, @Body, @AttachmentPath, @PublishFrom, @PublishTo, @CreatedByEmployeeId);
END
GO

-- Sample Super Admin bootstrap (password hash/salt should be generated by app)
INSERT INTO dbo.Employees(FirstName, LastName, Email, Mobile, DateOfJoining, DepartmentId, DesignationId, RoleId, BaseSalary)
VALUES('System', 'Admin', 'admin@oms.local', '9999999999', GETDATE(), 1, 5, 1, 100000);

INSERT INTO dbo.UserCredentials(EmployeeId, UserName, PasswordHash, PasswordSalt)
VALUES(1, 'superadmin', 'CHANGE_WITH_SECURE_HASH', 'CHANGE_WITH_SECURE_SALT');
GO

IF OBJECT_ID('dbo.usp_ErrorLog_Insert', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_ErrorLog_Insert;
GO
CREATE PROCEDURE dbo.usp_ErrorLog_Insert
    @ErrorMessage NVARCHAR(MAX),
    @StackTrace NVARCHAR(MAX) = NULL,
    @Source NVARCHAR(500) = NULL,
    @LoggedBy NVARCHAR(150) = NULL
AS
BEGIN
    INSERT INTO dbo.ErrorLogs(ErrorMessage, StackTrace, Source, LoggedBy)
    VALUES(@ErrorMessage, @StackTrace, @Source, @LoggedBy);
END
GO

IF OBJECT_ID('dbo.usp_Auth_GetUserByUserName', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Auth_GetUserByUserName;
GO
CREATE PROCEDURE dbo.usp_Auth_GetUserByUserName
    @UserName NVARCHAR(100)
AS
BEGIN
    SELECT uc.UserId, uc.EmployeeId, uc.UserName, uc.PasswordHash, uc.PasswordSalt, uc.IsLocked,
           e.FirstName, e.LastName, e.Email, r.RoleName, r.RoleId
    FROM dbo.UserCredentials uc
    INNER JOIN dbo.Employees e ON uc.EmployeeId = e.EmployeeId
    INNER JOIN dbo.Roles r ON e.RoleId = r.RoleId
    WHERE uc.UserName = @UserName AND e.IsActive = 1;
END
GO

IF OBJECT_ID('dbo.usp_Auth_ResetPassword', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Auth_ResetPassword;
GO
CREATE PROCEDURE dbo.usp_Auth_ResetPassword
    @EmployeeId INT,
    @PasswordHash NVARCHAR(512),
    @PasswordSalt NVARCHAR(256)
AS
BEGIN
    UPDATE dbo.UserCredentials
    SET PasswordHash = @PasswordHash,
        PasswordSalt = @PasswordSalt,
        PasswordChangedOn = GETDATE()
    WHERE EmployeeId = @EmployeeId;
END
GO

IF OBJECT_ID('dbo.usp_Dashboard_Summary', 'P') IS NOT NULL DROP PROCEDURE dbo.usp_Dashboard_Summary;
GO
CREATE PROCEDURE dbo.usp_Dashboard_Summary
AS
BEGIN
    SELECT
      (SELECT COUNT(1) FROM dbo.Employees WHERE IsActive = 1) AS TotalEmployees,
      (SELECT COUNT(1) FROM dbo.Attendance WHERE AttendanceDate = CAST(GETDATE() AS DATE)) AS PresentToday,
      (SELECT COUNT(1) FROM dbo.LeaveApplications WHERE Status = 'Pending') AS PendingLeaveRequests,
      (SELECT ISNULL(SUM(NetPay),0) FROM dbo.Payroll WHERE SalaryMonth = MONTH(GETDATE()) AND SalaryYear = YEAR(GETDATE())) AS MonthlyPayrollCost;
END
GO
