# Setup Instructions

## 1) Database Setup
1. Open SQL Server Management Studio.
2. Connect to server: `LAPTOP-325`.
3. Run `Database/OMS_Database.sql` completely against master.
4. Verify DB `Shivansh` is created.

## 2) Solution Setup
1. Create a Visual Studio solution with three projects:
   - `OfficeManagementSystem.Web` (ASP.NET Web Forms .NET Framework 4.5)
   - `OfficeManagementSystem.BLL` (Class Library .NET Framework 4.5)
   - `OfficeManagementSystem.DAL` (Class Library .NET Framework 4.5)
2. Add project references:
   - `Web -> BLL`
   - `BLL -> DAL`
3. Ensure `Web.config` has:
   - `Server=LAPTOP-325;Database=Shivansh;Trusted_Connection=True;`

## 3) Authentication Bootstrap
1. After first run, update seed user password hash/salt in `UserCredentials`.
2. Use `AuthBLL.ResetPassword` flow to store secure hash.

## 4) Uploads and Logs
1. Grant write access to application pool identity for:
   - `OfficeManagementSystem.Web/Uploads`
   - `OfficeManagementSystem.Web/Logs`

## 5) Production Hardening Checklist
- Enable HTTPS bindings.
- Set `<compilation debug="false"/>`.
- Configure custom error pages and centralized logging sink.
- Add SMTP for alerts and password recovery emails.
- Use IIS request filtering and anti-forgery measures.
- Implement scheduled payroll and report jobs with Windows Task Scheduler / SQL Agent.
