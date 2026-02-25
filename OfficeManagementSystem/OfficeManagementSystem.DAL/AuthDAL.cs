using System.Data;
using System.Data.SqlClient;

namespace OfficeManagementSystem.DAL
{
    public class AuthDAL
    {
        public DataTable ValidateUser(string userName)
        {
            return DbHelper.ExecuteDataTable("usp_Auth_GetUserByUserName", new SqlParameter("@UserName", userName));
        }

        public int UpdatePassword(int employeeId, string hash, string salt)
        {
            return DbHelper.ExecuteNonQuery("usp_Auth_ResetPassword",
                new SqlParameter("@EmployeeId", employeeId),
                new SqlParameter("@PasswordHash", hash),
                new SqlParameter("@PasswordSalt", salt));
        }
    }
}
