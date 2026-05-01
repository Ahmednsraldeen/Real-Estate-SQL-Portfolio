-- ============================================
-- Real Estate SQL Portfolio
-- 01 - Create Tables
-- ============================================

-- إنشاء قاعدة البيانات
CREATE DATABASE realstate;
GO
USE realstate;
GO

-- ============================================
-- 1. جدول المشاريع
-- ============================================
CREATE TABLE dbo.realstate_Projects (
    ProjectID       INT PRIMARY KEY IDENTITY,
    ProjectName     NVARCHAR(100),
    Location        NVARCHAR(100),
    StartDate       DATE,
    Handover        DATE,
    TotalUnits      INT,
    Status          NVARCHAR(20)   -- Active/Completed
);

-- ============================================
-- 2. جدول الوحدات
-- ============================================
CREATE TABLE dbo.realstate_Units (
    UnitID          INT PRIMARY KEY IDENTITY,
    ProjectID       INT FOREIGN KEY REFERENCES dbo.realstate_Projects(ProjectID),
    UnitNumber      NVARCHAR(20),
    Type            NVARCHAR(20),  -- Studio/1BR/2BR/3BR
    Floor           INT,
    Area            DECIMAL(10,2),
    Price           DECIMAL(15,2),
    Status          NVARCHAR(20)   -- Available/Sold/Reserved
);

-- ============================================
-- 3. جدول العملاء
-- ============================================
CREATE TABLE dbo.realstate_Clients (
    ClientID        INT PRIMARY KEY IDENTITY,
    ClientName      NVARCHAR(100),
    Phone           NVARCHAR(20),
    Email           NVARCHAR(100),
    Nationality     NVARCHAR(50),
    City            NVARCHAR(50)
);

-- ============================================
-- 4. جدول المبيعات
-- ============================================
CREATE TABLE dbo.realstate_Sales (
    SaleID          INT PRIMARY KEY IDENTITY,
    UnitID          INT FOREIGN KEY REFERENCES dbo.realstate_Units(UnitID),
    ClientID        INT FOREIGN KEY REFERENCES dbo.realstate_Clients(ClientID),
    SaleDate        DATE,
    SalePrice       DECIMAL(15,2),
    PaymentMethod   NVARCHAR(20),  -- Cash/Installment
    Status          NVARCHAR(20)   -- Completed/Pending
);

-- ============================================
-- 5. جدول العقود
-- ============================================
CREATE TABLE dbo.realstate_Contracts (
    ContractID      INT PRIMARY KEY IDENTITY,
    SaleID          INT FOREIGN KEY REFERENCES dbo.realstate_Sales(SaleID),
    StartDate       DATE,
    EndDate         DATE,
    ContractValue   DECIMAL(15,2),
    Status          NVARCHAR(20)   -- Active/Expired/Cancelled
);
