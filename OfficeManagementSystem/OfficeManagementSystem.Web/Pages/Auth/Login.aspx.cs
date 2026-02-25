using System;
using OfficeManagementSystem.BLL;

public partial class Pages_Auth_Login : System.Web.UI.Page
{
    private readonly AuthBLL _authBll = new AuthBLL();

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        try
        {
            var user = _authBll.Login(txtUserName.Text.Trim(), txtPassword.Text);
            if (user == null)
            {
                lblMessage.Text = "Invalid credentials.";
                return;
            }

            Session["UserName"] = user["UserName"].ToString();
            Session["RoleName"] = user["RoleName"].ToString();
            Session["EmployeeId"] = Convert.ToInt32(user["EmployeeId"]);

            Response.Redirect("~/Pages/Dashboard/Dashboard.aspx", true);
        }
        catch (Exception ex)
        {
            OfficeManagementSystem.DAL.Logger.LogError(ex.Message, ex.StackTrace, ex.Source, txtUserName.Text.Trim());
            lblMessage.Text = "Unable to login.";
        }
    }
}
