using System;
using OfficeManagementSystem.BLL;

public partial class Pages_Auth_ResetPassword : BasePage
{
    private readonly AuthBLL _authBll = new AuthBLL();

    protected void btnReset_Click(object sender, EventArgs e)
    {
        _authBll.ResetPassword(CurrentEmployeeId, txtNewPassword.Text);
        lblMsg.Text = "Password updated.";
    }
}
