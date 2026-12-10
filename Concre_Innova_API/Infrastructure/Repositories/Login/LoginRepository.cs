using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Infrastructure.Data;
using Concre_Innova_API.Domain.Entities;
using Concre_Innova_API.Domain.Constants;
using Concre_Innova_API.Shared.Helpers;
using Microsoft.Data.SqlClient;
using System.Data;

namespace Concre_Innova_API.Infrastructure.Repositories.Login;

public class LoginRepository(ISqlConnectionFactory factory) : ILoginRepository
{
    private static readonly string DummyHash = PasswordHashing.Hash(Guid.NewGuid().ToString());

    public async Task<UserLogin> LoginAsync(string correo, string contrasena)
    {
        var denied = new UserLogin { Codigo = 0, Mensaje = "Correo o contraseña no válidos." };
        await using var conn = factory.CreateConnection();
        await conn.OpenAsync();
        int id, role;
        string hash, stamp;
        await using (var cmd = new SqlCommand(
            "SELECT IdUsuario,IdRol,ContrasenaHash,SecurityStamp FROM dbo.Usuarios WHERE Correo=@Email AND IdRol<>4;", conn))
        {
            cmd.Parameters.Add("@Email", SqlDbType.VarChar, 150).Value = correo.Trim();
            await using var reader = await cmd.ExecuteReaderAsync();
            if (!await reader.ReadAsync()) { PasswordHashing.Verify(contrasena, DummyHash); return denied; }
            id = reader.GetInt32(0); role = reader.GetInt32(1);
            hash = reader.GetString(2); stamp = reader.GetGuid(3).ToString();
        }
        if (!PasswordHashing.Verify(contrasena, hash))
        {
            if (!hash.StartsWith(PasswordHashing.Prefix, StringComparison.Ordinal)) PasswordHashing.Verify(contrasena, DummyHash);
            return denied;
        }
        if (!hash.StartsWith(PasswordHashing.Prefix, StringComparison.Ordinal))
        {
            await using var upgrade = new SqlCommand(
                "UPDATE dbo.Usuarios SET ContrasenaHash=@Hash WHERE IdUsuario=@Id AND ContrasenaHash=@Old AND IdRol=@Role;", conn);
            upgrade.Parameters.Add("@Hash", SqlDbType.VarChar, 255).Value = PasswordHashing.Hash(contrasena);
            upgrade.Parameters.Add("@Old", SqlDbType.VarChar, 255).Value = hash;
            upgrade.Parameters.Add("@Id", SqlDbType.Int).Value = id;
            upgrade.Parameters.Add("@Role", SqlDbType.Int).Value = role;
            if (await upgrade.ExecuteNonQueryAsync() != 1) return denied;
            await using var current = new SqlCommand("SELECT SecurityStamp FROM dbo.Usuarios WHERE IdUsuario=@Id AND IdRol=@Role;", conn);
            current.Parameters.Add("@Id", SqlDbType.Int).Value = id;
            current.Parameters.Add("@Role", SqlDbType.Int).Value = role;
            if (await current.ExecuteScalarAsync() is not Guid updatedStamp) return denied;
            stamp = updatedStamp.ToString();
        }
        return new UserLogin { Codigo = 1, Mensaje = "Inicio de sesión exitoso.", IdUsuario = id,
            IdRol = role, NombreRol = AppRoles.GetName(role), SecurityStamp = stamp };
    }
}
