<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="EmployeeList.aspx.cs" Inherits="Pages_Employees_EmployeeList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <h2>Employee Management</h2>
        <asp:HyperLink ID="lnkAdd" runat="server" NavigateUrl="~/Pages/Employees/EmployeeManage.aspx">Add Employee</asp:HyperLink>
        <asp:GridView ID="gvEmployees" runat="server" AutoGenerateColumns="false" CssClass="grid">
            <Columns>
                <asp:BoundField DataField="EmployeeCode" HeaderText="Employee ID" />
                <asp:BoundField DataField="FirstName" HeaderText="First Name" />
                <asp:BoundField DataField="LastName" HeaderText="Last Name" />
                <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                <asp:BoundField DataField="DesignationName" HeaderText="Designation" />
                <asp:BoundField DataField="RoleName" HeaderText="Role" />
                <asp:BoundField DataField="BaseSalary" HeaderText="Salary" DataFormatString="{0:C}" />
            </Columns>
        </asp:GridView>
    </div>
</asp:Content>
