using System;
using System.Data;
using OfficeManagementSystem.DAL;

namespace OfficeManagementSystem.BLL
{
    public class EmployeeBLL
    {
        private readonly EmployeeDAL _employeeDal = new EmployeeDAL();

        public DataTable GetAllEmployees()
        {
            return _employeeDal.GetAll();
        }

        public int CreateEmployee(string firstName, string lastName, string email, string mobile, DateTime? dob, DateTime doj,
            int departmentId, int designationId, int roleId, decimal baseSalary)
        {
            if (string.IsNullOrWhiteSpace(firstName) || string.IsNullOrWhiteSpace(email))
            {
                throw new ArgumentException("First name and email are required.");
            }

            return _employeeDal.Insert(firstName, lastName, email, mobile, dob, doj, departmentId, designationId, roleId, baseSalary);
        }

        public void UpdateEmployee(int employeeId, string firstName, string lastName, string email, string mobile,
            int departmentId, int designationId, int roleId, decimal baseSalary, bool isActive)
        {
            _employeeDal.Update(employeeId, firstName, lastName, email, mobile, departmentId, designationId, roleId, baseSalary, isActive);
        }

        public void DeactivateEmployee(int employeeId)
        {
            _employeeDal.Delete(employeeId);
        }
    }
}
