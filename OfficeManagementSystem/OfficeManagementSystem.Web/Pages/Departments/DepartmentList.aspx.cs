using System;
public partial class Pages_Departments_DepartmentList : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthorizeRoles("Super Admin", "HR", "Manager");
    }
}
