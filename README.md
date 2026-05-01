# 🏠 Real Estate SQL Portfolio

## 📋 وصف المشروع
تحليل بيانات عقارية شاملة باستخدام SQL Server
يغطي كل مراحل تحليل البيانات من إنشاء الجداول حتى التقارير النهائية

## 🛠️ الأدوات المستخدمة
- SQL Server 2019
- SQL Server Management Studio (SSMS)

## 🗂️ هيكل المشروع
```
Real-Estate-SQL-Portfolio/
├── 01_Create_Tables.sql
├── 02_Insert_Data.sql
├── 03_Analysis_Queries.sql
├── 04_Views.sql
├── 05_Stored_Procedures.sql
└── README.md
```

## ⭐ Star Schema
```
         Clients
             ↑
             |
Projects ──Sales──── Units
             |
             ↓
         Contracts
```

## 📊 الجداول
| الجدول | الوصف |
|--------|-------|
| realstate_Projects | بيانات المشاريع العقارية |
| realstate_Units | الوحدات السكنية |
| realstate_Clients | بيانات العملاء |
| realstate_Sales | عمليات البيع |
| realstate_Contracts | العقود |

## 📈 التحليلات
- ✅ إجمالي المبيعات والإيرادات
- ✅ أداء كل مشروع ونسبة البيع
- ✅ تصنيف العملاء VIP/Normal/Good
- ✅ متابعة العقود المنتهية
- ✅ تقرير شامل للإدارة
