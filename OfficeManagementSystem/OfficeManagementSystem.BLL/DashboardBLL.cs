using System.Data;
using OfficeManagementSystem.DAL;

namespace OfficeManagementSystem.BLL
{
    public class DashboardBLL
    {
        private readonly DashboardDAL _dashboardDal = new DashboardDAL();

        public DataTable GetDashboardSummary()
        {
            return _dashboardDal.GetSummary();
        }
    }
}
