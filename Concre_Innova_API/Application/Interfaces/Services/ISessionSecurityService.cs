using System.Security.Claims;

namespace Concre_Innova_API.Application.Interfaces.Services;

public interface ISessionSecurityService
{
    Task<bool> ValidateAsync(ClaimsPrincipal principal);
    Task<bool> VerifyPasswordAsync(int userId, string password);
    Task RevokeAsync(int userId);
}
