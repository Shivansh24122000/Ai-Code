using System;
public partial class Pages_Assets_Assets : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        AuthorizeRoles("Super Admin", "HR", "Manager");
    }
}
