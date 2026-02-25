using System;
using System.Data.SqlClient;

namespace OfficeManagementSystem.DAL
{
    public class AttendanceDAL
    {
        public int CheckIn(int employeeId, DateTime checkInTime)
        {
            return DbHelper.ExecuteNonQuery("usp_Attendance_CheckIn",
                new SqlParameter("@EmployeeId", employeeId),
                new SqlParameter("@CheckInTime", checkInTime));
        }

        public int CheckOut(int employeeId, DateTime checkOutTime)
        {
            return DbHelper.ExecuteNonQuery("usp_Attendance_CheckOut",
                new SqlParameter("@EmployeeId", employeeId),
                new SqlParameter("@CheckOutTime", checkOutTime));
        }
    }
}
