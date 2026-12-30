/*
  Advanced Taxi System - Initial SQL Server schema
  Design convention: relationships are queried with JOIN; no FOREIGN KEY constraints.
  Target: SQL Server 2019+.
*/
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF DB_ID(N'AdvancedTaxiDB') IS NULL
    CREATE DATABASE AdvancedTaxiDB;
GO
USE AdvancedTaxiDB;
GO

CREATE TABLE dbo.Companies (
    CompanyId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyName NVARCHAR(200) NOT NULL,
    PhoneNumber NVARCHAR(30) NULL,
    Email NVARCHAR(200) NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Companies_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Companies_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO

CREATE TABLE dbo.Branches (
    BranchId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyId INT NOT NULL,
    BranchName NVARCHAR(200) NOT NULL,
    Address NVARCHAR(500) NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Branches_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Branches_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO

CREATE TABLE dbo.Users (
    UserId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyId INT NULL,
    BranchId INT NULL,
    FullName NVARCHAR(200) NOT NULL,
    PhoneNumber NVARCHAR(30) NOT NULL,
    Email NVARCHAR(200) NULL,
    PasswordHash NVARCHAR(500) NOT NULL,
    UserType TINYINT NOT NULL, -- 1 Admin, 2 Dispatcher, 3 Driver, 4 Passenger
    IsActive BIT NOT NULL CONSTRAINT DF_Users_IsActive DEFAULT (1),
    IsPhoneVerified BIT NOT NULL CONSTRAINT DF_Users_IsPhoneVerified DEFAULT (0),
    LastLoginAt DATETIME2(0) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Users_CreatedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0) NULL
);
GO
CREATE UNIQUE INDEX UX_Users_PhoneNumber ON dbo.Users(PhoneNumber);
CREATE INDEX IX_Users_Company_Branch ON dbo.Users(CompanyId, BranchId);
GO

CREATE TABLE dbo.Roles (
    RoleId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    RoleName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(300) NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Roles_IsActive DEFAULT (1)
);
GO
CREATE TABLE dbo.Permissions (
    PermissionId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    PermissionCode NVARCHAR(150) NOT NULL,
    PermissionName NVARCHAR(200) NOT NULL,
    ModuleName NVARCHAR(100) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Permissions_IsActive DEFAULT (1)
);
GO
CREATE UNIQUE INDEX UX_Permissions_Code ON dbo.Permissions(PermissionCode);
GO
CREATE TABLE dbo.UserRoles (
    UserRoleId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UserId BIGINT NOT NULL,
    RoleId INT NOT NULL,
    AssignedAt DATETIME2(0) NOT NULL CONSTRAINT DF_UserRoles_AssignedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE INDEX IX_UserRoles_UserId ON dbo.UserRoles(UserId);
GO
CREATE TABLE dbo.RolePermissions (
    RolePermissionId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    RoleId INT NOT NULL,
    PermissionId INT NOT NULL,
    IsAllowed BIT NOT NULL CONSTRAINT DF_RolePermissions_IsAllowed DEFAULT (1)
);
GO
CREATE TABLE dbo.UserPermissions (
    UserPermissionId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UserId BIGINT NOT NULL,
    PermissionId INT NOT NULL,
    IsAllowed BIT NOT NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_UserPermissions_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO

CREATE TABLE dbo.Passengers (
    PassengerId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UserId BIGINT NOT NULL,
    DefaultPickupAddress NVARCHAR(500) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Passengers_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE TABLE dbo.Drivers (
    DriverId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UserId BIGINT NOT NULL,
    CompanyId INT NOT NULL,
    BranchId INT NULL,
    DriverLicenseNumber NVARCHAR(100) NULL,
    IsAvailable BIT NOT NULL CONSTRAINT DF_Drivers_IsAvailable DEFAULT (0),
    IsVerified BIT NOT NULL CONSTRAINT DF_Drivers_IsVerified DEFAULT (0),
    AverageRating DECIMAL(3,2) NOT NULL CONSTRAINT DF_Drivers_AverageRating DEFAULT (0),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Drivers_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE INDEX IX_Drivers_Company_Available ON dbo.Drivers(CompanyId, IsAvailable, IsVerified);
GO
CREATE TABLE dbo.Vehicles (
    VehicleId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyId INT NOT NULL,
    PlateNumber NVARCHAR(30) NOT NULL,
    Make NVARCHAR(80) NULL,
    Model NVARCHAR(80) NULL,
    ModelYear SMALLINT NULL,
    Color NVARCHAR(50) NULL,
    SeatCount TINYINT NOT NULL CONSTRAINT DF_Vehicles_SeatCount DEFAULT (4),
    IsActive BIT NOT NULL CONSTRAINT DF_Vehicles_IsActive DEFAULT (1),
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Vehicles_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE UNIQUE INDEX UX_Vehicles_Company_Plate ON dbo.Vehicles(CompanyId, PlateNumber);
GO
CREATE TABLE dbo.DriverVehicles (
    DriverVehicleId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DriverId BIGINT NOT NULL,
    VehicleId BIGINT NOT NULL,
    AssignedFrom DATETIME2(0) NOT NULL CONSTRAINT DF_DriverVehicles_From DEFAULT (SYSUTCDATETIME()),
    AssignedTo DATETIME2(0) NULL,
    IsCurrent BIT NOT NULL CONSTRAINT DF_DriverVehicles_IsCurrent DEFAULT (1)
);
GO
CREATE INDEX IX_DriverVehicles_Current ON dbo.DriverVehicles(DriverId, IsCurrent);
GO

CREATE TABLE dbo.RideStatuses (
    RideStatusId TINYINT NOT NULL PRIMARY KEY,
    StatusCode VARCHAR(30) NOT NULL,
    StatusName NVARCHAR(80) NOT NULL
);
GO
INSERT INTO dbo.RideStatuses(RideStatusId, StatusCode, StatusName) VALUES
(1,'REQUESTED',N'بانتظار قبول السائق'),
(2,'ACCEPTED',N'تم قبول الطلب'),
(3,'DRIVER_ARRIVED',N'وصل السائق'),
(4,'IN_PROGRESS',N'الرحلة جارية'),
(5,'COMPLETED',N'مكتملة'),
(6,'CANCELLED',N'ملغاة'),
(7,'NO_DRIVER',N'لا يوجد سائق متاح');
GO

CREATE TABLE dbo.RideRequests (
    RideRequestId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyId INT NOT NULL,
    PassengerId BIGINT NOT NULL,
    PickupAddress NVARCHAR(500) NOT NULL,
    PickupLatitude DECIMAL(10,7) NOT NULL,
    PickupLongitude DECIMAL(10,7) NOT NULL,
    DropoffAddress NVARCHAR(500) NOT NULL,
    DropoffLatitude DECIMAL(10,7) NOT NULL,
    DropoffLongitude DECIMAL(10,7) NOT NULL,
    EstimatedDistanceKm DECIMAL(10,2) NULL,
    EstimatedDurationMinutes INT NULL,
    EstimatedFare DECIMAL(18,2) NULL,
    CurrencyCode CHAR(3) NOT NULL CONSTRAINT DF_RideRequests_Currency DEFAULT ('IQD'),
    RideStatusId TINYINT NOT NULL CONSTRAINT DF_RideRequests_Status DEFAULT (1),
    RequestedAt DATETIME2(0) NOT NULL CONSTRAINT DF_RideRequests_RequestedAt DEFAULT (SYSUTCDATETIME()),
    UpdatedAt DATETIME2(0) NULL
);
GO
CREATE INDEX IX_RideRequests_Company_Status_Date ON dbo.RideRequests(CompanyId, RideStatusId, RequestedAt DESC);
CREATE INDEX IX_RideRequests_Passenger_Date ON dbo.RideRequests(PassengerId, RequestedAt DESC);
GO

CREATE TABLE dbo.Trips (
    TripId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    RideRequestId BIGINT NOT NULL,
    CompanyId INT NOT NULL,
    PassengerId BIGINT NOT NULL,
    DriverId BIGINT NOT NULL,
    VehicleId BIGINT NULL,
    RideStatusId TINYINT NOT NULL,
    AcceptedAt DATETIME2(0) NULL,
    DriverArrivedAt DATETIME2(0) NULL,
    StartedAt DATETIME2(0) NULL,
    CompletedAt DATETIME2(0) NULL,
    CancelledAt DATETIME2(0) NULL,
    CancellationReason NVARCHAR(500) NULL,
    ActualDistanceKm DECIMAL(10,2) NULL,
    ActualDurationMinutes INT NULL,
    FinalFare DECIMAL(18,2) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Trips_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE INDEX IX_Trips_Driver_Status ON dbo.Trips(DriverId, RideStatusId, CreatedAt DESC);
CREATE INDEX IX_Trips_Passenger_Date ON dbo.Trips(PassengerId, CreatedAt DESC);
GO

CREATE TABLE dbo.DriverLocations (
    DriverLocationId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DriverId BIGINT NOT NULL,
    Latitude DECIMAL(10,7) NOT NULL,
    Longitude DECIMAL(10,7) NOT NULL,
    Heading SMALLINT NULL,
    SpeedKph DECIMAL(6,2) NULL,
    RecordedAt DATETIME2(0) NOT NULL CONSTRAINT DF_DriverLocations_RecordedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE INDEX IX_DriverLocations_Driver_Date ON dbo.DriverLocations(DriverId, RecordedAt DESC);
GO

CREATE TABLE dbo.PaymentMethods (
    PaymentMethodId TINYINT NOT NULL PRIMARY KEY,
    MethodCode VARCHAR(30) NOT NULL,
    MethodName NVARCHAR(80) NOT NULL
);
GO
INSERT INTO dbo.PaymentMethods VALUES
(1,'CASH',N'نقداً'),
(2,'WALLET',N'المحفظة'),
(3,'CARD',N'بطاقة إلكترونية');
GO
CREATE TABLE dbo.Payments (
    PaymentId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TripId BIGINT NOT NULL,
    PassengerId BIGINT NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    CurrencyCode CHAR(3) NOT NULL CONSTRAINT DF_Payments_Currency DEFAULT ('IQD'),
    PaymentMethodId TINYINT NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL CONSTRAINT DF_Payments_Status DEFAULT ('PENDING'),
    ProviderReference NVARCHAR(200) NULL,
    PaidAt DATETIME2(0) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Payments_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE INDEX IX_Payments_Trip ON dbo.Payments(TripId);
GO

CREATE TABLE dbo.TripRatings (
    TripRatingId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TripId BIGINT NOT NULL,
    PassengerId BIGINT NOT NULL,
    DriverId BIGINT NOT NULL,
    Rating TINYINT NOT NULL,
    Comment NVARCHAR(1000) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_TripRatings_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO
CREATE INDEX IX_TripRatings_Driver ON dbo.TripRatings(DriverId, CreatedAt DESC);
GO
