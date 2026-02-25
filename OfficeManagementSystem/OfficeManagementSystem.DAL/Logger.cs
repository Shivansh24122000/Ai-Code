using System;
using System.Data.SqlClient;

namespace OfficeManagementSystem.DAL
{
    public static class Logger
    {
        public static void LogError(string message, string stackTrace, string source, string loggedBy)
        {
            try
            {
                DbHelper.ExecuteNonQuery("usp_ErrorLog_Insert",
                    new SqlParameter("@ErrorMessage", message),
                    new SqlParameter("@StackTrace", (object)stackTrace ?? DBNull.Value),
                    new SqlParameter("@Source", (object)source ?? DBNull.Value),
                    new SqlParameter("@LoggedBy", (object)loggedBy ?? DBNull.Value));
            }
            catch
            {
                // Final fallback: Avoid throwing from logger.
            }
        }
    }
}
