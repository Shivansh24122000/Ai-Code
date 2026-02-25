using System;
using OfficeManagementSystem.DAL;

namespace OfficeManagementSystem.BLL
{
    public class LeaveBLL
    {
        private readonly LeaveDAL _leaveDal = new LeaveDAL();

        public void ApplyLeave(int employeeId, int leaveTypeId, DateTime fromDate, DateTime toDate, string reason)
        {
            var days = (decimal)(toDate.Date - fromDate.Date).TotalDays + 1;
            _leaveDal.ApplyLeave(employeeId, leaveTypeId, fromDate, toDate, days, reason);
        }

        public void ApproveReject(long leaveApplicationId, string status, int approverEmployeeId)
        {
            _leaveDal.ApproveReject(leaveApplicationId, status, approverEmployeeId);
        }
    }
}
