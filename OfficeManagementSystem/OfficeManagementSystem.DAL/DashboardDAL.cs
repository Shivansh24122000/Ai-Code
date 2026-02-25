using System.Data;

namespace OfficeManagementSystem.DAL
{
    public class DashboardDAL
    {
        public DataTable GetSummary()
        {
            return DbHelper.ExecuteDataTable("usp_Dashboard_Summary");
        }
    }
}
