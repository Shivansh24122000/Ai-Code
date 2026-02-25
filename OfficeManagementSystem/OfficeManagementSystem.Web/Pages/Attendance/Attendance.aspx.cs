using System;
using OfficeManagementSystem.BLL;
public partial class Pages_Attendance_Attendance : BasePage
{
    private readonly AttendanceBLL _attendanceBll = new AttendanceBLL();

    protected void btnCheckIn_Click(object sender, EventArgs e)
    {
        _attendanceBll.MarkCheckIn(CurrentEmployeeId);
        lblStatus.Text = "Check-in marked.";
    }

    protected void btnCheckOut_Click(object sender, EventArgs e)
    {
        _attendanceBll.MarkCheckOut(CurrentEmployeeId);
        lblStatus.Text = "Check-out marked.";
    }
}
