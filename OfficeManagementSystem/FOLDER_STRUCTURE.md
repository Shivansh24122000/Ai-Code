# Recommended Folder Structure

```
OfficeManagementSystem/
├── Database/
│   └── OMS_Database.sql
├── OfficeManagementSystem.DAL/
│   ├── DbHelper.cs
│   ├── Logger.cs
│   ├── AuthDAL.cs
│   ├── EmployeeDAL.cs
│   ├── AttendanceDAL.cs
│   ├── LeaveDAL.cs
│   └── DashboardDAL.cs
├── OfficeManagementSystem.BLL/
│   ├── SecurityHelper.cs
│   ├── AuthBLL.cs
│   ├── EmployeeBLL.cs
│   ├── AttendanceBLL.cs
│   ├── LeaveBLL.cs
│   └── DashboardBLL.cs
└── OfficeManagementSystem.Web/
    ├── App_Code/
    │   └── BasePage.cs
    ├── Content/
    │   └── site.css
    ├── Pages/
    │   ├── Auth/ (Login, Profile, ResetPassword)
    │   ├── Dashboard/
    │   ├── Employees/
    │   ├── Departments/
    │   ├── Attendance/
    │   ├── Leave/
    │   ├── Payroll/
    │   ├── Tasks/
    │   ├── Assets/
    │   ├── Notices/
    │   └── Shared/
    ├── Uploads/
    ├── Logs/
    ├── Site.Master (+ code-behind)
    ├── Global.asax
    └── web.config
```
