using System;
using OfficeManagementSystem.DAL;

namespace OfficeManagementSystem.BLL
{
    public class AttendanceBLL
    {
        private readonly AttendanceDAL _attendanceDal = new AttendanceDAL();

        public void MarkCheckIn(int employeeId)
        {
            _attendanceDal.CheckIn(employeeId, DateTime.Now);
        }

        public void MarkCheckOut(int employeeId)
        {
            _attendanceDal.CheckOut(employeeId, DateTime.Now);
        }
    }
}
