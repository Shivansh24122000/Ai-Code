<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="EmployeeManage.aspx.cs" Inherits="Pages_Employees_EmployeeManage" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <h2>Add Employee</h2>
        <asp:Label ID="lblMsg" runat="server"></asp:Label><br/>
        <asp:TextBox ID="txtFirstName" runat="server" Placeholder="First Name" /><br/>
        <asp:TextBox ID="txtLastName" runat="server" Placeholder="Last Name" /><br/>
        <asp:TextBox ID="txtEmail" runat="server" Placeholder="Email" /><br/>
        <asp:TextBox ID="txtMobile" runat="server" Placeholder="Mobile" /><br/>
        <asp:TextBox ID="txtSalary" runat="server" Placeholder="Base Salary" /><br/>
        <asp:TextBox ID="txtDepartmentId" runat="server" Placeholder="Department Id" /><br/>
        <asp:TextBox ID="txtDesignationId" runat="server" Placeholder="Designation Id" /><br/>
        <asp:TextBox ID="txtRoleId" runat="server" Placeholder="Role Id" /><br/>
        <asp:FileUpload ID="fuAadhar" runat="server" /><br/>
        <asp:FileUpload ID="fuPan" runat="server" /><br/>
        <asp:FileUpload ID="fuResume" runat="server" /><br/>
        <asp:Button ID="btnSave" runat="server" Text="Save" OnClick="btnSave_Click" />
    </div>
</asp:Content>
