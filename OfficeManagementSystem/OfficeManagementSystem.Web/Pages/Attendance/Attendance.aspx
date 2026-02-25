<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="Attendance.aspx.cs" Inherits="Pages_Attendance_Attendance" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="container">
    <h2>Attendance</h2>
    <asp:Label ID="lblStatus" runat="server"></asp:Label><br/>
    <asp:Button ID="btnCheckIn" runat="server" Text="Check In" OnClick="btnCheckIn_Click" />
    <asp:Button ID="btnCheckOut" runat="server" Text="Check Out" OnClick="btnCheckOut_Click" />
    <p>Biometric integration: future scope placeholder (hardware SDK integration point).</p>
</div>
</asp:Content>
