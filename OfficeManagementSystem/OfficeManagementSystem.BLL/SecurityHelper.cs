using System;
using System.Security.Cryptography;
using System.Text;

namespace OfficeManagementSystem.BLL
{
    public static class SecurityHelper
    {
        public static string GenerateSalt()
        {
            var bytes = new byte[32];
            using (var rng = new RNGCryptoServiceProvider())
            {
                rng.GetBytes(bytes);
            }
            return Convert.ToBase64String(bytes);
        }

        public static string HashPassword(string password, string salt)
        {
            using (var sha256 = SHA256.Create())
            {
                var bytes = Encoding.UTF8.GetBytes(password + salt);
                return Convert.ToBase64String(sha256.ComputeHash(bytes));
            }
        }
    }
}
