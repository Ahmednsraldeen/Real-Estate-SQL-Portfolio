-- ============================================
-- Real Estate SQL Portfolio
-- 03 - Analysis Queries
-- ============================================

USE realstate;
GO

-- ============================================
-- SECTION 1: استكشاف البيانات
-- ============================================

-- عدد المشاريع
SELECT COUNT(*) AS عدد_المشاريع
FROM dbo.realstate_Projects;

-- عدد الوحدات المتاحة
SELECT COUNT(*) AS عدد_الوحدات_المتاحة
FROM dbo.realstate_Units
WHERE Status = N'Available';

-- تحقق من القيم الفارغة
SELECT
    SUM(CASE WHEN ProjectName IS NULL THEN 1 ELSE 0 END) AS فارغ_ProjectName,
    SUM(CASE WHEN Location    IS NULL THEN 1 ELSE 0 END) AS فارغ_Location,
    SUM(CASE WHEN Status      IS NULL THEN 1 ELSE 0 END) AS فارغ_Status
FROM dbo.realstate_Projects;

-- ============================================
-- SECTION 2: تحليل أساسي
-- ============================================

-- إجمالي المبيعات
SELECT
    COUNT(*)            AS عدد_الصفقات,
    SUM(SalePrice)      AS إجمالي_المبيعات,
    AVG(SalePrice)      AS متوسط_الصفقة,
    MAX(SalePrice)      AS أعلى_صفقة,
    MIN(SalePrice)      AS أدنى_صفقة
FROM dbo.realstate_Sales;

-- توزيع الوحدات حسب الحالة
SELECT
    Status              AS الحالة,
    COUNT(*)            AS العدد,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS النسبة
FROM dbo.realstate_Units
GROUP BY Status
ORDER BY العدد DESC;

-- ============================================
-- SECTION 3: تحليل متقدم
-- ============================================

-- مبيعات كل مشروع
SELECT
    p.ProjectName       AS المشروع,
    COUNT(*)            AS عدد_الصفقات,
    SUM(s.SalePrice)    AS إجمالي_المبيعات,
    AVG(s.SalePrice)    AS متوسط_السعر
FROM dbo.realstate_Sales s
INNER JOIN dbo.realstate_Units u
    ON s.UnitID = u.UnitID
INNER JOIN dbo.realstate_Projects p
    ON u.ProjectID = p.ProjectID
GROUP BY p.ProjectName
ORDER BY إجمالي_المبيعات DESC;

-- تصنيف العملاء
SELECT
    c.ClientName,
    SUM(s.SalePrice)    AS إجمالي_المشتريات,
    CASE
        WHEN SUM(s.SalePrice) > 1000000 THEN N'VIP'
        WHEN SUM(s.SalePrice) > 500000  THEN N'Normal'
        ELSE N'New'
    END                 AS تصنيف_العميل
FROM dbo.realstate_Sales s
INNER JOIN dbo.realstate_Clients c
    ON s.ClientID = c.ClientID
GROUP BY c.ClientName
ORDER BY إجمالي_المشتريات DESC;

-- طريقة الدفع الأكثر استخداماً
SELECT
    PaymentMethod       AS طريقة_الدفع,
    COUNT(*)            AS العدد,
    SUM(SalePrice)      AS الإجمالي
FROM dbo.realstate_Sales
GROUP BY PaymentMethod
ORDER BY العدد DESC;

-- نسبة البيع لكل مشروع
SELECT
    p.ProjectName,
    COUNT(u.UnitID)     AS إجمالي_الوحدات,
    SUM(CASE WHEN u.Status = N'Sold'      THEN 1 ELSE 0 END) AS مباع,
    SUM(CASE WHEN u.Status = N'Available' THEN 1 ELSE 0 END) AS متاح,
    SUM(CASE WHEN u.Status = N'Reserved'  THEN 1 ELSE 0 END) AS محجوز,
    ROUND(SUM(CASE WHEN u.Status = N'Sold' THEN 1.0 ELSE 0 END)
        / COUNT(u.UnitID) * 100, 2)                          AS نسبة_البيع
FROM dbo.realstate_Projects p
INNER JOIN dbo.realstate_Units u
    ON p.ProjectID = u.ProjectID
GROUP BY p.ProjectName
ORDER BY نسبة_البيع DESC;

-- العقود المنتهية قريباً
SELECT
    c.ClientName,
    p.ProjectName,
    con.EndDate,
    DATEDIFF(DAY, GETDATE(), con.EndDate) AS أيام_متبقية,
    CASE
        WHEN DATEDIFF(DAY, GETDATE(), con.EndDate) < 0   THEN N'منتهي'
        WHEN DATEDIFF(DAY, GETDATE(), con.EndDate) < 90  THEN N'ينتهي قريباً'
        ELSE N'نشط'
    END AS حالة_العقد
FROM dbo.realstate_Contracts con
INNER JOIN dbo.realstate_Sales s
    ON con.SaleID = s.SaleID
INNER JOIN dbo.realstate_Clients c
    ON s.ClientID = c.ClientID
INNER JOIN dbo.realstate_Units u
    ON s.UnitID = u.UnitID
INNER JOIN dbo.realstate_Projects p
    ON u.ProjectID = p.ProjectID
ORDER BY أيام_متبقية ASC;
