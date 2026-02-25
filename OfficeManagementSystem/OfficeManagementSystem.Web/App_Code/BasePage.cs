using System;
using System.Web;
using System.Web.UI;

public class BasePage : Page
{
    protected string CurrentRole
    {
        get { return Convert.ToString(Session["RoleName"]); }
    }

    protected int CurrentEmployeeId
    {
        get { return Session["EmployeeId"] == null ? 0 : Convert.ToInt32(Session["EmployeeId"]); }
    }

    protected override void OnLoad(EventArgs e)
    {
        base.OnLoad(e);
        if (Session["UserName"] == null)
        {
            Response.Redirect("~/Pages/Auth/Login.aspx", true);
        }
    }

    protected void AuthorizeRoles(params string[] roles)
    {
        if (roles == null || roles.Length == 0) return;

        var role = CurrentRole;
        foreach (var allowed in roles)
        {
            if (string.Equals(role, allowed, StringComparison.OrdinalIgnoreCase))
            {
                return;
            }
        }

        Response.Redirect("~/Pages/Shared/Unauthorized.aspx", true);
    }
}
