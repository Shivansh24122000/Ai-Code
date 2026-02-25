using System;
using OfficeManagementSystem.BLL;
public partial class Pages_Leave_Leave : BasePage
{
    private readonly LeaveBLL _leaveBll = new LeaveBLL();

    protected void btnApply_Click(object sender, EventArgs e)
    {
        _leaveBll.ApplyLeave(CurrentEmployeeId,
            Convert.ToInt32(ddlLeaveType.SelectedValue),
            DateTime.Parse(txtFromDate.Text),
            DateTime.Parse(txtToDate.Text),
            txtReason.Text.Trim());
        lblMsg.Text = "Leave applied successfully.";
    }
}
