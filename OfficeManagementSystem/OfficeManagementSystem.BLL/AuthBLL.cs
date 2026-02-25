using System;
using System.Data;
using OfficeManagementSystem.DAL;

namespace OfficeManagementSystem.BLL
{
    public class AuthBLL
    {
        private readonly AuthDAL _authDal = new AuthDAL();

        public DataRow Login(string userName, string password)
        {
            var dt = _authDal.ValidateUser(userName);
            if (dt.Rows.Count == 0)
            {
                return null;
            }

            var user = dt.Rows[0];
            var hash = SecurityHelper.HashPassword(password, user["PasswordSalt"].ToString());
            return hash == user["PasswordHash"].ToString() ? user : null;
        }

        public void ResetPassword(int employeeId, string newPassword)
        {
            var salt = SecurityHelper.GenerateSalt();
            var hash = SecurityHelper.HashPassword(newPassword, salt);
            _authDal.UpdatePassword(employeeId, hash, salt);
        }
    }
}
