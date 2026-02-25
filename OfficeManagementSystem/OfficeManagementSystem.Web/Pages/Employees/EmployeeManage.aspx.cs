using System;
using System.IO;
using OfficeManagementSystem.BLL;

public partial class Pages_Employees_EmployeeManage : BasePage
{
    private readonly EmployeeBLL _employeeBll = new EmployeeBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        AuthorizeRoles("Super Admin", "HR");
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        try
        {
            var employeeId = _employeeBll.CreateEmployee(
                txtFirstName.Text.Trim(),
                txtLastName.Text.Trim(),
                txtEmail.Text.Trim(),
                txtMobile.Text.Trim(),
                null,
                DateTime.Today,
                Convert.ToInt32(txtDepartmentId.Text),
                Convert.ToInt32(txtDesignationId.Text),
                Convert.ToInt32(txtRoleId.Text),
                Convert.ToDecimal(txtSalary.Text));

            SaveFile(fuAadhar, "Aadhar", employeeId);
            SaveFile(fuPan, "PAN", employeeId);
            SaveFile(fuResume, "Resume", employeeId);

            lblMsg.Text = "Employee created successfully.";
        }
        catch (Exception ex)
        {
            OfficeManagementSystem.DAL.Logger.LogError(ex.Message, ex.StackTrace, ex.Source, Session["UserName"].ToString());
            lblMsg.Text = "Unable to save employee.";
        }
    }

    private void SaveFile(System.Web.UI.WebControls.FileUpload upload, string docType, int employeeId)
    {
        if (!upload.HasFile) return;

        var folder = Server.MapPath("~/Uploads/Documents/" + employeeId + "/");
        if (!Directory.Exists(folder)) Directory.CreateDirectory(folder);
        var path = Path.Combine(folder, docType + "_" + Path.GetFileName(upload.FileName));
        upload.SaveAs(path);
        // Document metadata insert should be added through EmployeeDocumentDAL (can be extended similarly).
    }
}
