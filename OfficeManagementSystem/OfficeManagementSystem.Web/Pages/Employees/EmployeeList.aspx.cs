using System;
using OfficeManagementSystem.BLL;

public partial class Pages_Employees_EmployeeList : BasePage
{
    private readonly EmployeeBLL _employeeBll = new EmployeeBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthorizeRoles("Super Admin", "HR", "Manager");
        if (!IsPostBack)
        {
            gvEmployees.DataSource = _employeeBll.GetAllEmployees();
            gvEmployees.DataBind();
        }
    }
}
