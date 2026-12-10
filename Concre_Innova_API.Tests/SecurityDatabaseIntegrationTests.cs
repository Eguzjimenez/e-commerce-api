using System.Security.Claims;
using System.Data;
using Concre_Innova_API.Infrastructure.Data;
using Concre_Innova_API.Infrastructure.Repositories.Login;
using Concre_Innova_API.Infrastructure.Repositories.Users;
using Concre_Innova_API.Infrastructure.Security;
using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Shared.Helpers;
using Microsoft.Data.SqlClient;
using Xunit;

namespace Concre_Innova_API.Tests;

public sealed class SecurityDatabaseFactAttribute : FactAttribute
{
    public SecurityDatabaseFactAttribute()
    {
        if (string.IsNullOrEmpty(Environment.GetEnvironmentVariable("SECURITY_TEST_SQL")))
            Skip = "Requires the isolated SQL Server fixture in security CI.";
    }
}

public class SecurityDatabaseIntegrationTests
{
    private sealed class Factory : ISqlConnectionFactory
    {
        public bool HasConnectionString => true;
        public SqlConnection CreateConnection() => new(Environment.GetEnvironmentVariable("SECURITY_TEST_SQL")!);
    }

    private readonly Factory _factory = new();
    private async Task<object?> Sql(string sql, params (string, object)[] parameters)
    {
        await using var conn = _factory.CreateConnection();
        await conn.OpenAsync();
        await using var cmd = new SqlCommand(sql, conn);
        foreach (var (name, value) in parameters) cmd.Parameters.AddWithValue(name, value);
        return await cmd.ExecuteScalarAsync();
    }

    private async Task<(int Id, string Email)> Create(string hash)
    {
        var email = $"{Guid.NewGuid():N}@example.test";
        var id = Convert.ToInt32(await Sql("INSERT dbo.Usuarios(Nombre,Apellido,Correo,ContrasenaHash,Telefono,IdRol) OUTPUT INSERTED.IdUsuario VALUES('QA','Fixture',@Email,@Hash,'88888888',3);", ("@Email", email), ("@Hash", hash)));
        return (id, email);
    }

    private static ClaimsPrincipal Principal(int id, string stamp, int role = 3) => new(new ClaimsIdentity(new[] {
        new Claim(ClaimTypes.NameIdentifier,id.ToString()), new Claim("idRol",role.ToString()),
        new Claim("security_stamp",stamp), new Claim("session_started",DateTimeOffset.UtcNow.ToUnixTimeSeconds().ToString()) }, "test"));

    [SecurityDatabaseFact]
    public async Task Legacy_login_upgrades_the_hash_and_creates_a_valid_revocable_session()
    {
        var legacy = Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.ASCII.GetBytes("LegacyPassword42!")));
        var user = await Create(legacy);
        var login = await new LoginRepository(_factory).LoginAsync(user.Email, "LegacyPassword42!");
        Assert.Equal(1, login.Codigo);
        var stored = (string)(await Sql("SELECT ContrasenaHash FROM dbo.Usuarios WHERE IdUsuario=@Id", ("@Id",user.Id)))!;
        Assert.StartsWith(PasswordHashing.Prefix, stored);
        var security = new SessionSecurityService(_factory);
        Assert.True(await security.ValidateAsync(Principal(user.Id, login.SecurityStamp!)));
        await security.RevokeAsync(user.Id);
        Assert.False(await security.ValidateAsync(Principal(user.Id, login.SecurityStamp!)));
    }

    [SecurityDatabaseFact]
    public async Task Role_change_and_deactivation_invalidate_existing_tokens()
    {
        var user = await Create(PasswordHashing.Hash("Password42!"));
        var login = await new LoginRepository(_factory).LoginAsync(user.Email,"Password42!");
        var security = new SessionSecurityService(_factory);
        await Sql("UPDATE dbo.Usuarios SET IdRol=2 WHERE IdUsuario=@Id",("@Id",user.Id));
        Assert.False(await security.ValidateAsync(Principal(user.Id,login.SecurityStamp!)));
        await Sql("UPDATE dbo.Usuarios SET IdRol=4 WHERE IdUsuario=@Id",("@Id",user.Id));
        Assert.Equal(0,(await new LoginRepository(_factory).LoginAsync(user.Email,"Password42!")).Codigo);
    }

    [SecurityDatabaseFact]
    public async Task Registration_stores_the_adaptive_hash_without_double_hashing_it_in_SQL()
    {
        var password = "RegistroSeguro42!";
        var email = $"{Guid.NewGuid():N}@example.test";
        var result = await new UserRepository(_factory).RegistrarClienteAsync(new RegisterClientRequest {
            Nombre="QA",Apellido="Fixture",Correo=email,Contrasena=password,Telefono="88888888",Direccion="Fixture" });
        Assert.Equal(1,result.Codigo);
        var hash = (string)(await Sql("SELECT ContrasenaHash FROM dbo.Usuarios WHERE Correo=@Email",("@Email",email)))!;
        Assert.StartsWith(PasswordHashing.Prefix,hash);
        Assert.True(PasswordHashing.Verify(password,hash));
    }

    [SecurityDatabaseFact]
    public async Task Password_reset_revokes_the_old_session_and_accepts_only_the_new_password()
    {
        var user = await Create(PasswordHashing.Hash("AnteriorSegura42!"));
        var login = await new LoginRepository(_factory).LoginAsync(user.Email,"AnteriorSegura42!");
        Assert.Equal(1,(await new PasswordResetRepository(_factory).ResetPasswordAsync(user.Id,"NuevaSegura42!")).Codigo);
        Assert.False(await new SessionSecurityService(_factory).ValidateAsync(Principal(user.Id,login.SecurityStamp!)));
        Assert.Equal(0,(await new LoginRepository(_factory).LoginAsync(user.Email,"AnteriorSegura42!")).Codigo);
        Assert.Equal(1,(await new LoginRepository(_factory).LoginAsync(user.Email,"NuevaSegura42!")).Codigo);
    }
}
