<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Dashboard.aspx.cs" Inherits="Pages_Dashboard_Dashboard" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container">
        <h2>Dashboard</h2>
        <div class="card">Total Employees: <asp:Label ID="lblTotalEmployees" runat="server" /></div>
        <div class="card">Present Today: <asp:Label ID="lblPresentToday" runat="server" /></div>
        <div class="card">Pending Leave Requests: <asp:Label ID="lblPendingLeave" runat="server" /></div>
        <div class="card">Monthly Payroll Cost: <asp:Label ID="lblPayrollCost" runat="server" /></div>
        <p>Department distribution chart placeholder (use Chart.js in production deployment).</p>
    </div>
</asp:Content>
