using System.Data;
using System.Security.Claims;
using Concre_Innova_API.Application.Interfaces.Services;
using Concre_Innova_API.Infrastructure.Data;
using Concre_Innova_API.Shared.Helpers;
using Microsoft.Data.SqlClient;

namespace Concre_Innova_API.Infrastructure.Security;

public class SessionSecurityService(ISqlConnectionFactory factory) : ISessionSecurityService
{
    public static bool HasValidLifetime(ClaimsPrincipal principal, DateTimeOffset now) =>
        long.TryParse(principal.FindFirstValue("session_started"), out var started) &&
        started <= now.ToUnixTimeSeconds() && started >= now.AddHours(-8).ToUnixTimeSeconds();

    public async Task<bool> ValidateAsync(ClaimsPrincipal principal)
    {
        if (!HasValidLifetime(principal, DateTimeOffset.UtcNow) ||
            !int.TryParse(principal.FindFirstValue(ClaimTypes.NameIdentifier), out var id) ||
            !int.TryParse(principal.FindFirstValue("idRol"), out var role) ||
            !Guid.TryParse(principal.FindFirstValue("security_stamp"), out var stamp)) return false;
        await using var conn = factory.CreateConnection();
        await using var cmd = new SqlCommand(
            "SELECT COUNT(1) FROM dbo.Usuarios WHERE IdUsuario=@Id AND IdRol=@Role AND IdRol<>4 AND SecurityStamp=@Stamp;", conn);
        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;
        cmd.Parameters.Add("@Role", SqlDbType.Int).Value = role;
        cmd.Parameters.Add("@Stamp", SqlDbType.UniqueIdentifier).Value = stamp;
        await conn.OpenAsync();
        return Convert.ToInt32(await cmd.ExecuteScalarAsync()) == 1;
    }

    public async Task<bool> VerifyPasswordAsync(int userId, string password)
    {
        if (string.IsNullOrEmpty(password)) return false;
        await using var conn = factory.CreateConnection();
        await using var cmd = new SqlCommand("SELECT ContrasenaHash FROM dbo.Usuarios WHERE IdUsuario=@Id AND IdRol<>4;", conn);
        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = userId;
        await conn.OpenAsync();
        return await cmd.ExecuteScalarAsync() is string hash && PasswordHashing.Verify(password, hash);
    }

    public async Task RevokeAsync(int userId)
    {
        await using var conn = factory.CreateConnection();
        await using var cmd = new SqlCommand("UPDATE dbo.Usuarios SET SecurityStamp=NEWID() WHERE IdUsuario=@Id;", conn);
        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = userId;
        await conn.OpenAsync();
        await cmd.ExecuteNonQueryAsync();
    }
}
