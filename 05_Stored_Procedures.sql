-- ============================================
-- Real Estate SQL Portfolio
-- 05 - Stored Procedures
-- ============================================

USE realstate;
GO

-- ============================================
-- SP 1: مبيعات حسب المشروع
-- ============================================
CREATE OR ALTER PROCEDURE dbo.sp_SalesByProject
    @ProjectName NVARCHAR(100)
AS
BEGIN
    SELECT
        c.ClientName        AS اسم_العميل,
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
        ON u.ProjectID = p.ProjectID
    WHERE p.ProjectName = @ProjectName
    ORDER BY s.SaleDate DESC;
END;
GO

-- تشغيل المثال
-- EXEC dbo.sp_SalesByProject N'مشروع النخيل';

-- ============================================
-- SP 2: سجل العميل الكامل
-- ============================================
CREATE OR ALTER PROCEDURE dbo.sp_ClientHistory
    @ClientName NVARCHAR(100)
AS
BEGIN
    SELECT
        c.ClientName        AS اسم_العميل,
        c.Nationality       AS الجنسية,
        c.City              AS المدينة,
        p.ProjectName       AS المشروع,
        u.UnitNumber        AS رقم_الوحدة,
        u.Type              AS نوع_الوحدة,
        s.SalePrice         AS قيمة_الشراء,
        s.SaleDate          AS تاريخ_الشراء,
        con.EndDate         AS نهاية_العقد,
        DATEDIFF(DAY, GETDATE(), con.EndDate) AS أيام_متبقية
    FROM dbo.realstate_Clients c
    INNER JOIN dbo.realstate_Sales s
        ON c.ClientID = s.ClientID
    INNER JOIN dbo.realstate_Units u
        ON s.UnitID = u.UnitID
    INNER JOIN dbo.realstate_Projects p
        ON u.ProjectID = p.ProjectID
    LEFT JOIN dbo.realstate_Contracts con
        ON s.SaleID = con.SaleID
    WHERE c.ClientName = @ClientName;
END;
GO

-- تشغيل المثال
-- EXEC dbo.sp_ClientHistory N'سارة علي';

-- ============================================
-- SP 3: تقرير الإدارة الشامل
-- ============================================
CREATE OR ALTER PROCEDURE dbo.sp_ExecutiveReport
AS
BEGIN
    -- 1. إجمالي المبيعات
    SELECT
        COUNT(*)            AS عدد_الصفقات,
        SUM(SalePrice)      AS إجمالي_المبيعات,
        AVG(SalePrice)      AS متوسط_الصفقة,
        MAX(SalePrice)      AS أعلى_صفقة,
        MIN(SalePrice)      AS أدنى_صفقة
    FROM dbo.realstate_Sales;

    -- 2. أداء المشاريع
    SELECT * FROM dbo.vw_project_performance
    ORDER BY نسبة_البيع DESC;

    -- 3. تصنيف العملاء
    SELECT
        c.ClientName,
        SUM(s.SalePrice)    AS إجمالي_المشتريات,
        CASE
            WHEN SUM(s.SalePrice) > 1000000 THEN N'VIP'
            WHEN SUM(s.SalePrice) > 500000  THEN N'Normal'
            ELSE N'New'
        END                 AS التصنيف
    FROM dbo.realstate_Sales s
    INNER JOIN dbo.realstate_Clients c
        ON s.ClientID = c.ClientID
    GROUP BY c.ClientName
    ORDER BY إجمالي_المشتريات DESC;

    -- 4. تقرير المبيعات الكامل
    SELECT * FROM dbo.vw_sales_report
    ORDER BY تاريخ_البيع DESC;
END;
GO

-- تشغيل التقرير الشامل
-- EXEC dbo.sp_ExecutiveReport;
