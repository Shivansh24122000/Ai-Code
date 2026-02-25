<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Leave.aspx.cs" Inherits="Pages_Leave_Leave" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="container">
    <h2>Leave Management</h2>
    <asp:DropDownList ID="ddlLeaveType" runat="server">
        <asp:ListItem Value="1">Casual</asp:ListItem>
        <asp:ListItem Value="2">Sick</asp:ListItem>
        <asp:ListItem Value="3">Paid</asp:ListItem>
        <asp:ListItem Value="4">Work From Home</asp:ListItem>
    </asp:DropDownList><br/>
    <asp:TextBox ID="txtFromDate" runat="server" Placeholder="From Date (yyyy-mm-dd)" /><br/>
    <asp:TextBox ID="txtToDate" runat="server" Placeholder="To Date (yyyy-mm-dd)" /><br/>
    <asp:TextBox ID="txtReason" runat="server" TextMode="MultiLine" /><br/>
    <asp:Button ID="btnApply" runat="server" Text="Apply Leave" OnClick="btnApply_Click" /><br/>
    <asp:Label ID="lblMsg" runat="server"></asp:Label>
</div>
</asp:Content>
