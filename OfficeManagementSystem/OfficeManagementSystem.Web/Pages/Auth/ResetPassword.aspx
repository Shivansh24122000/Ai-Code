<%@ Page Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeFile="ResetPassword.aspx.cs" Inherits="Pages_Auth_ResetPassword" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="container">
<h2>Reset Password</h2>
<asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" /><br/>
<asp:Button ID="btnReset" runat="server" Text="Reset" OnClick="btnReset_Click" /><br/>
<asp:Label ID="lblMsg" runat="server"></asp:Label>
</div>
</asp:Content>
