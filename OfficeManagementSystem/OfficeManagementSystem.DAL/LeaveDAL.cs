using System;
using System.Data.SqlClient;

namespace OfficeManagementSystem.DAL
{
    public class LeaveDAL
    {
        public int ApplyLeave(int employeeId, int leaveTypeId, DateTime fromDate, DateTime toDate, decimal days, string reason)
        {
            return DbHelper.ExecuteNonQuery("usp_Leave_Apply",
                new SqlParameter("@EmployeeId", employeeId),
                new SqlParameter("@LeaveTypeId", leaveTypeId),
                new SqlParameter("@FromDate", fromDate),
                new SqlParameter("@ToDate", toDate),
                new SqlParameter("@Days", days),
                new SqlParameter("@Reason", reason));
        }

        public int ApproveReject(long leaveApplicationId, string status, int approvedByEmployeeId)
        {
            return DbHelper.ExecuteNonQuery("usp_Leave_ApproveReject",
                new SqlParameter("@LeaveApplicationId", leaveApplicationId),
                new SqlParameter("@Status", status),
                new SqlParameter("@ApprovedByEmployeeId", approvedByEmployeeId));
        }
    }
}
