using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Domain.Entities;

namespace Concre_Innova_API.Application.Interfaces.Repositories
{
    public interface IUserRepository
    {
        Task<IEnumerable<UserResponseDto>> GetUsersAsync();
        Task<PaginatedResponseDto<UserResponseDto>> GetUsersPaginadosAsync(PaginationQuery pagination, string? busqueda, int? idRol);
        Task<UserDetailResponseDto?> GetUserByIdAsync(int idUsuario);
        Task<UserInfoResponseDto?> GetUserInfoAsync(int idUsuario);
        Task<User> RegistrarClienteAsync(RegisterClientRequest request);
        Task<User> InsertUserAsync(User user);
        Task<User> UpdateUserAsync(User user, int actorId);
        Task<UpdateUserInfoResponseDto> UpdateUserInfoAsync(UpdateUserInfoRequest request);
        Task<User> DeactivateUserAsync(int idUsuario, int actorId);
    }
}
