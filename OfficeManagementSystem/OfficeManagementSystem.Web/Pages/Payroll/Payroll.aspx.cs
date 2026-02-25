using System;
public partial class Pages_Payroll_Payroll : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthorizeRoles("Super Admin", "HR");
    }
}
