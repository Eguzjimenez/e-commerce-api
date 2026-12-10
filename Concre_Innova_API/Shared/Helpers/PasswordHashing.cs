using System.Security.Cryptography;
using System.Text;

namespace Concre_Innova_API.Shared.Helpers;

public static class PasswordHashing
{
    public const string Prefix = "$PBKDF2$";
    public const int Iterations = 600_000;

    public static string Hash(string password)
    {
        var salt = RandomNumberGenerator.GetBytes(16);
        var key = Rfc2898DeriveBytes.Pbkdf2(password, salt, Iterations, HashAlgorithmName.SHA256, 32);
        return $"{Prefix}{Iterations}${Convert.ToBase64String(salt)}${Convert.ToBase64String(key)}";
    }

    public static bool Verify(string password, string encoded)
    {
        try
        {
            if (!encoded.StartsWith(Prefix, StringComparison.Ordinal))
            {
                // SQL Server's existing VARCHAR/CP1252 credentials are upgraded on login.
                var encoding = CodePagesEncodingProvider.Instance.GetEncoding(1252)!;
                return encoded.Length == 64 && CryptographicOperations.FixedTimeEquals(
                    SHA256.HashData(encoding.GetBytes(password)), Convert.FromHexString(encoded));
            }
            var parts = encoded.Split('$');
            if (parts.Length != 5 || !int.TryParse(parts[2], out var iterations) ||
                iterations < Iterations || iterations > 2_000_000) return false;
            var salt = Convert.FromBase64String(parts[3]);
            var expected = Convert.FromBase64String(parts[4]);
            if (salt.Length != 16 || expected.Length != 32) return false;
            return CryptographicOperations.FixedTimeEquals(expected,
                Rfc2898DeriveBytes.Pbkdf2(password, salt, iterations, HashAlgorithmName.SHA256, 32));
        }
        catch (FormatException) { return false; }
    }
}
