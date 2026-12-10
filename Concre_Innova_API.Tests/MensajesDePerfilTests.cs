using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Application.Services;
using Concre_Innova_API.Domain.Entities;
using Xunit;
using Concre_Innova_API.Application.Interfaces.Services;
using System.Security.Claims;

namespace Concre_Innova_API.Tests;

public class MensajesDePerfilTests
{
    [Theory]
    [InlineData(null, false)]
    [InlineData("incorrecta", false)]
    [InlineData("ActualSegura42!", true)]
    public async Task Cambiar_credenciales_exige_la_contrasena_actual(string? current, bool allowed)
    {
        var repository = new UserRepositoryFake(new UpdateUserInfoResponseDto { Codigo = 1 });
        var service = new UserService(repository, null!, null!, null!, null!, new SessionFake());
        var result = await service.UpdateUserInfoAsync(new UpdateUserInfoRequest {
            IdUsuario = 7, Contrasena = "NuevaSegura42!", ContrasenaActual = current });
        Assert.Equal(allowed ? 1 : 0, result.Codigo);
        Assert.Equal(allowed, result.ReautenticacionRequerida);
        Assert.Equal(allowed, repository.Updated);
    }

    [Fact]
    public async Task Cambiar_correo_tambien_exige_reautenticacion()
    {
        var repository = new UserRepositoryFake(new UpdateUserInfoResponseDto { Codigo = 1 });
        var service = new UserService(repository, null!, null!, null!, null!, new SessionFake());
        var result = await service.UpdateUserInfoAsync(new UpdateUserInfoRequest {
            IdUsuario = 7, Correo = "nuevo@example.test" });
        Assert.Equal(0, result.Codigo);
        Assert.False(repository.Updated);
    }

    [Fact]
    public async Task Una_contrasena_debil_no_llega_al_repositorio()
    {
        var repository = new UserRepositoryFake(new UpdateUserInfoResponseDto { Codigo = 1 });
        var service = new UserService(repository, null!, null!, null!, null!, new SessionFake());
        var result = await service.UpdateUserInfoAsync(new UpdateUserInfoRequest {
            IdUsuario = 7, Contrasena = "123", ContrasenaActual = "ActualSegura42!" });
        Assert.Equal(0, result.Codigo);
        Assert.False(repository.Updated);
    }

    private sealed class SessionFake : ISessionSecurityService
    {
        public Task<bool> VerifyPasswordAsync(int id, string password) => Task.FromResult(password == "ActualSegura42!");
        public Task<bool> ValidateAsync(ClaimsPrincipal principal) => throw new NotSupportedException();
        public Task RevokeAsync(int id) => throw new NotSupportedException();
    }
    [Theory]
    [InlineData("InformaciÃ³n del usuario actualizada correctamente.")]
    [InlineData(null)]
    public async Task BUG003_Normaliza_la_confirmacion_del_perfil_sin_depender_del_texto_SQL(string? mensaje)
    {
        var repository = new UserRepositoryFake(new UpdateUserInfoResponseDto
            { Codigo = 1, IdUsuario = 7, Mensaje = mensaje });
        var service = new UserService(repository, null!, null!, null!, null!, null!);

        var result = await service.UpdateUserInfoAsync(new UpdateUserInfoRequest { IdUsuario = 7 });

        Assert.Equal("Información del usuario actualizada correctamente.", result.Mensaje);
        Assert.Equal(1, result.Codigo);
        Assert.Equal(7, result.IdUsuario);
    }

    [Fact]
    public async Task BUG003_Conserva_los_errores_de_validacion()
    {
        var repository = new UserRepositoryFake(new UpdateUserInfoResponseDto
            { Codigo = 0, Mensaje = "El correo ya está registrado." });
        var service = new UserService(repository, null!, null!, null!, null!, null!);
        var result = await service.UpdateUserInfoAsync(new UpdateUserInfoRequest { IdUsuario = 7 });
        Assert.Equal(0, result.Codigo);
        Assert.Equal("El correo ya está registrado.", result.Mensaje);
    }

    private sealed class UserRepositoryFake(UpdateUserInfoResponseDto result) : IUserRepository
    {
        public bool Updated { get; private set; }
        public Task<UpdateUserInfoResponseDto> UpdateUserInfoAsync(UpdateUserInfoRequest request) { Updated = true; return Task.FromResult(result); }
        public Task<IEnumerable<UserResponseDto>> GetUsersAsync() => throw new NotSupportedException();
        public Task<PaginatedResponseDto<UserResponseDto>> GetUsersPaginadosAsync(PaginationQuery pagination, string? busqueda, int? idRol) => throw new NotSupportedException();
        public Task<UserDetailResponseDto?> GetUserByIdAsync(int idUsuario) => throw new NotSupportedException();
        public Task<UserInfoResponseDto?> GetUserInfoAsync(int idUsuario) => Task.FromResult<UserInfoResponseDto?>(new() { Correo = "actual@example.test" });
        public Task<User> RegistrarClienteAsync(RegisterClientRequest request) => throw new NotSupportedException();
        public Task<User> InsertUserAsync(User user) => throw new NotSupportedException();
        public Task<User> UpdateUserAsync(User user, int actorId) => throw new NotSupportedException();
        public Task<User> DeactivateUserAsync(int idUsuario, int actorId) => throw new NotSupportedException();
    }
}
