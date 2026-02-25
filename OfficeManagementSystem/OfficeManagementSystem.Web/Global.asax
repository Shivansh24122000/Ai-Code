<%@ Application Language="C#" %>
<script runat="server">
    protected void Application_Error(object sender, EventArgs e)
    {
        var ex = Server.GetLastError();
        OfficeManagementSystem.DAL.Logger.LogError(ex.Message, ex.StackTrace, ex.Source, "System");
    }
</script>
