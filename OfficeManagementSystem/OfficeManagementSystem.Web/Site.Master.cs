using System;
using System.Web.Security;

namespace OfficeManagementSystem.Web
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            lblUser.Text = Session["UserName"] == null ? "" : "Welcome, " + Session["UserName"];
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            FormsAuthentication.SignOut();
            Response.Redirect("~/Pages/Auth/Login.aspx", true);
        }
    }
}
