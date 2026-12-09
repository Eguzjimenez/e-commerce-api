using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Application.Services;
using Concre_Innova_API.Domain.Entities;
using Xunit;

namespace Concre_Innova_API.Tests;

public class MensajesDePerfilTests
{
    [Theory]
    [InlineData("InformaciÃ³n del usuario actualizada correctamente.")]
    [InlineData(null)]
    public async Task BUG003_Normaliza_la_confirmacion_del_perfil_sin_depender_del_texto_SQL(string? mensaje)
    {
        var repository = new UserRepositoryFake(new UpdateUserInfoResponseDto
            { Codigo = 1, IdUsuario = 7, Mensaje = mensaje });
        var service = new UserService(repository, null!, null!, null!, null!);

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
        var service = new UserService(repository, null!, null!, null!, null!);
        var result = await service.UpdateUserInfoAsync(new UpdateUserInfoRequest { IdUsuario = 7 });
        Assert.Equal(0, result.Codigo);
        Assert.Equal("El correo ya está registrado.", result.Mensaje);
    }

    private sealed class UserRepositoryFake(UpdateUserInfoResponseDto result) : IUserRepository
    {
        public Task<UpdateUserInfoResponseDto> UpdateUserInfoAsync(UpdateUserInfoRequest request) => Task.FromResult(result);
        public Task<IEnumerable<UserResponseDto>> GetUsersAsync() => throw new NotSupportedException();
        public Task<PaginatedResponseDto<UserResponseDto>> GetUsersPaginadosAsync(PaginationQuery pagination, string? busqueda, int? idRol) => throw new NotSupportedException();
        public Task<UserDetailResponseDto?> GetUserByIdAsync(int idUsuario) => throw new NotSupportedException();
        public Task<UserInfoResponseDto?> GetUserInfoAsync(int idUsuario) => throw new NotSupportedException();
        public Task<User> RegistrarClienteAsync(RegisterClientRequest request) => throw new NotSupportedException();
        public Task<User> InsertUserAsync(User user) => throw new NotSupportedException();
        public Task<User> UpdateUserAsync(User user) => throw new NotSupportedException();
        public Task<User> DeactivateUserAsync(int idUsuario) => throw new NotSupportedException();
    }
}
