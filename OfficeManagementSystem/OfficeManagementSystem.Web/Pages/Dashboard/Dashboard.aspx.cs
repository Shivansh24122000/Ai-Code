using System;
using OfficeManagementSystem.BLL;

public partial class Pages_Dashboard_Dashboard : BasePage
{
    private readonly DashboardBLL _dashboardBll = new DashboardBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindSummary();
        }
    }

    private void BindSummary()
    {
        var dt = _dashboardBll.GetDashboardSummary();
        if (dt.Rows.Count == 0) return;
        var row = dt.Rows[0];
        lblTotalEmployees.Text = row["TotalEmployees"].ToString();
        lblPresentToday.Text = row["PresentToday"].ToString();
        lblPendingLeave.Text = row["PendingLeaveRequests"].ToString();
        lblPayrollCost.Text = string.Format("{0:C}", row["MonthlyPayrollCost"]);
    }
}
