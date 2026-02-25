using System;
using System.Data;
using System.Data.SqlClient;

namespace OfficeManagementSystem.DAL
{
    public class EmployeeDAL
    {
        public DataTable GetAll()
        {
            return DbHelper.ExecuteDataTable("usp_Employee_GetAll");
        }

        public DataTable GetById(int employeeId)
        {
            return DbHelper.ExecuteDataTable("usp_Employee_GetById", new SqlParameter("@EmployeeId", employeeId));
        }

        public int Insert(string firstName, string lastName, string email, string mobile, DateTime? dob, DateTime doj,
            int departmentId, int designationId, int roleId, decimal baseSalary)
        {
            var result = DbHelper.ExecuteScalar("usp_Employee_Insert",
                new SqlParameter("@FirstName", firstName),
                new SqlParameter("@LastName", lastName),
                new SqlParameter("@Email", email),
                new SqlParameter("@Mobile", mobile),
                new SqlParameter("@DateOfBirth", (object)dob ?? DBNull.Value),
                new SqlParameter("@DateOfJoining", doj),
                new SqlParameter("@DepartmentId", departmentId),
                new SqlParameter("@DesignationId", designationId),
                new SqlParameter("@RoleId", roleId),
                new SqlParameter("@BaseSalary", baseSalary));
            return Convert.ToInt32(result);
        }

        public int Update(int employeeId, string firstName, string lastName, string email, string mobile, int departmentId,
            int designationId, int roleId, decimal baseSalary, bool isActive)
        {
            return DbHelper.ExecuteNonQuery("usp_Employee_Update",
                new SqlParameter("@EmployeeId", employeeId),
                new SqlParameter("@FirstName", firstName),
                new SqlParameter("@LastName", lastName),
                new SqlParameter("@Email", email),
                new SqlParameter("@Mobile", mobile),
                new SqlParameter("@DepartmentId", departmentId),
                new SqlParameter("@DesignationId", designationId),
                new SqlParameter("@RoleId", roleId),
                new SqlParameter("@BaseSalary", baseSalary),
                new SqlParameter("@IsActive", isActive));
        }

        public int Delete(int employeeId)
        {
            return DbHelper.ExecuteNonQuery("usp_Employee_Delete", new SqlParameter("@EmployeeId", employeeId));
        }
    }
}
