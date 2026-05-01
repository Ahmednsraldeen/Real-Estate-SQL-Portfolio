-- ============================================
-- Real Estate SQL Portfolio
-- 04 - Views
-- ============================================

USE realstate;
GO

-- ============================================
-- View 1: الوحدات المتاحة
-- ============================================
CREATE OR ALTER VIEW dbo.vw_available_units AS
SELECT
    p.ProjectName   AS اسم_المشروع,
    u.UnitNumber    AS رقم_الوحدة,
    u.Type          AS النوع,
    u.Floor         AS الطابق,
    u.Area          AS المساحة,
    u.Price         AS السعر
FROM dbo.realstate_Units u
INNER JOIN dbo.realstate_Projects p
    ON u.ProjectID = p.ProjectID
WHERE u.Status = N'Available';
GO

-- ============================================
-- View 2: تقرير المبيعات الكامل
-- ============================================
CREATE OR ALTER VIEW dbo.vw_sales_report AS
SELECT
    c.ClientName        AS اسم_العميل,
    c.Nationality       AS الجنسية,
    p.ProjectName       AS اسم_المشروع,
    p.Location          AS الموقع,
    u.UnitNumber        AS رقم_الوحدة,
    u.Type              AS نوع_الوحدة,
    s.SalePrice         AS قيمة_البيع,
    s.SaleDate          AS تاريخ_البيع,
    s.PaymentMethod     AS طريقة_الدفع,
    s.Status            AS الحالة
FROM dbo.realstate_Sales s
INNER JOIN dbo.realstate_Clients c
    ON s.ClientID = c.ClientID
INNER JOIN dbo.realstate_Units u
    ON s.UnitID = u.UnitID
INNER JOIN dbo.realstate_Projects p
    ON u.ProjectID = p.ProjectID;
GO

-- ============================================
-- View 3: العقود المنتهية
-- ============================================
CREATE OR ALTER VIEW dbo.vw_expiring_contracts AS
SELECT
    c.ClientName                                        AS اسم_العميل,
    p.ProjectName                                       AS اسم_المشروع,
    u.UnitNumber                                        AS رقم_الوحدة,
    con.StartDate                                       AS بداية_العقد,
    con.EndDate                                         AS نهاية_العقد,
    con.ContractValue                                   AS قيمة_العقد,
    DATEDIFF(DAY, GETDATE(), con.EndDate)               AS أيام_متبقية,
    CASE
        WHEN DATEDIFF(DAY, GETDATE(), con.EndDate) < 0  THEN N'منتهي'
        WHEN DATEDIFF(DAY, GETDATE(), con.EndDate) < 90 THEN N'ينتهي قريباً'
        ELSE N'نشط'
    END                                                 AS حالة_العقد
FROM dbo.realstate_Contracts con
INNER JOIN dbo.realstate_Sales s
    ON con.SaleID = s.SaleID
INNER JOIN dbo.realstate_Clients c
    ON s.ClientID = c.ClientID
INNER JOIN dbo.realstate_Units u
    ON s.UnitID = u.UnitID
INNER JOIN dbo.realstate_Projects p
    ON u.ProjectID = p.ProjectID;
GO

-- ============================================
-- View 4: أداء المشاريع
-- ============================================
CREATE OR ALTER VIEW dbo.vw_project_performance AS
SELECT
    p.ProjectName                                               AS اسم_المشروع,
    p.Location                                                  AS الموقع,
    p.Status                                                    AS حالة_المشروع,
    COUNT(u.UnitID)                                             AS إجمالي_الوحدات,
    SUM(CASE WHEN u.Status = N'Sold'      THEN 1 ELSE 0 END)   AS وحدات_مباعة,
    SUM(CASE WHEN u.Status = N'Available' THEN 1 ELSE 0 END)   AS وحدات_متاحة,
    SUM(CASE WHEN u.Status = N'Reserved'  THEN 1 ELSE 0 END)   AS وحدات_محجوزة,
    ROUND(SUM(CASE WHEN u.Status = N'Sold' THEN 1.0 ELSE 0 END)
        / COUNT(u.UnitID) * 100, 2)                             AS نسبة_البيع
FROM dbo.realstate_Projects p
INNER JOIN dbo.realstate_Units u
    ON p.ProjectID = u.ProjectID
GROUP BY p.ProjectName, p.Location, p.Status;
GO
