using Concre_Innova_API.Domain.Entities;
using Concre_Innova_API.Domain.Constants;
using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Application.Interfaces.Services;
using System.Security.Claims;
using Concre_Innova_API.Shared.Helpers;

namespace Concre_Innova_API.Application.Services
{
    public class UserService : IUserService
    {
        private readonly IUserRepository _userRepository;
        private readonly ILoginRepository _loginRepository;
        private readonly IRecoveryRepository _recoveryRepository;
        private readonly IPasswordResetRepository _passwordResetRepository;
        private readonly ITokenService _tokenService;
        private readonly ISessionSecurityService _sessionSecurity;

        public UserService(
            IUserRepository repo,
            ILoginRepository loginRepo,
            IRecoveryRepository recoveryRepo,
            IPasswordResetRepository passwordResetRepo,
            ITokenService tokenService,
            ISessionSecurityService sessionSecurity)
        {
            _userRepository = repo;
            _loginRepository = loginRepo;
            _recoveryRepository = recoveryRepo;
            _passwordResetRepository = passwordResetRepo;
            _tokenService = tokenService;
            _sessionSecurity = sessionSecurity;
        }

        public async Task<UserLogin> LoginAsync(string correo, string contrasena)
        {
            var result = await _loginRepository.LoginAsync(correo, contrasena);

            if (result.Codigo == 1 &&
                result.IdUsuario.HasValue &&
                result.IdRol.HasValue)
            {
                result.NombreRol = AppRoles.GetName(result.IdRol);
                result.Token = _tokenService.GenerateToken(CreateLoginClaims(result));
            }

            return result;
        }

        public Task<UserLogin> ValidateEmailAsync(string correo)
        {
            return _recoveryRepository.ValidateEmailAsync(correo);
        }

        public Task<RecoveryCodeGenerationResponseDto> GenerateRecoveryTokenAsync(int idUsuario, string correo)
        {
            return _recoveryRepository.GenerateRecoveryTokenAsync(idUsuario, correo);
        }

        public Task<RecoveryCodeVerificationResponseDto> ValidateRecoveryCodeAsync(string correo, string codigo)
        {
            return _recoveryRepository.ValidateRecoveryCodeAsync(correo, codigo);
        }

        public Task<UserLogin> ValidateRecoveryTokenAsync(string token)
        {
            return _recoveryRepository.ValidateRecoveryTokenAsync(token);
        }

        public Task<IEnumerable<UserResponseDto>> GetUsersAsync()
        {
            return _userRepository.GetUsersAsync();
        }

        public Task<PaginatedResponseDto<UserResponseDto>> GetUsersPaginadosAsync(
            PaginationQuery pagination,
            string? busqueda,
            int? idRol)
        {
            return _userRepository.GetUsersPaginadosAsync(pagination, busqueda, idRol);
        }

        public Task<UserDetailResponseDto?> GetUserByIdAsync(int idUsuario)
        {
            return _userRepository.GetUserByIdAsync(idUsuario);
        }

        public Task<UserInfoResponseDto?> GetUserInfoAsync(int idUsuario)
        {
            return _userRepository.GetUserInfoAsync(idUsuario);
        }

        public Task<UserLogin> ResetPasswordAsync(int idUsuario, string nuevaContrasena)
        {
            return _passwordResetRepository.ResetPasswordAsync(idUsuario, nuevaContrasena);
        }

        public async Task<UserLogin> ResetPasswordAsync(string recoveryToken, string nuevaContrasena)
        {
            var tokenResult = await _recoveryRepository.ConsumeRecoveryTokenAsync(recoveryToken);

            if (tokenResult.Codigo != 1 || !tokenResult.IdUsuario.HasValue)
            {
                return tokenResult;
            }

            var resetResult = await _passwordResetRepository.ResetPasswordAsync(
                tokenResult.IdUsuario.Value,
                nuevaContrasena);

            if (resetResult.Codigo == 1)
            {
                resetResult.IdUsuario = tokenResult.IdUsuario;
            }

            return resetResult;
        }

        public Task<User> RegistrarClienteAsync(RegisterClientRequest request)
        {
            return _userRepository.RegistrarClienteAsync(request);
        }

        public Task<User> InsertUserAsync(User user)
        {
            return _userRepository.InsertUserAsync(user);
        }

        public Task<User> UpdateUserAsync(User user, int actorId)
        {
            return _userRepository.UpdateUserAsync(user, actorId);
        }

        public async Task<UpdateUserInfoResponseDto> UpdateUserInfoAsync(UpdateUserInfoRequest request)
        {
            var changesPassword = !string.IsNullOrWhiteSpace(request.Contrasena);
            var changesEmail = !string.IsNullOrWhiteSpace(request.Correo) &&
                !string.Equals((await _userRepository.GetUserInfoAsync(request.IdUsuario))?.Correo,
                    request.Correo.Trim(), StringComparison.OrdinalIgnoreCase);
            if (changesPassword)
            {
                var error = PasswordPolicyValidator.GetValidationMessage(request.Contrasena);
                if (error != null) return new UpdateUserInfoResponseDto { Codigo = 0, Mensaje = error };
            }
            if ((changesPassword || changesEmail) &&
                !await _sessionSecurity.VerifyPasswordAsync(request.IdUsuario, request.ContrasenaActual ?? ""))
                return new UpdateUserInfoResponseDto { Codigo = 0, Mensaje = "Verifica tu contraseña actual para cambiar el correo o la contraseña." };
            var result = await _userRepository.UpdateUserInfoAsync(request);
            if (result.Codigo == 1)
            {
                result.Mensaje = "Información del usuario actualizada correctamente.";
                result.ReautenticacionRequerida = changesPassword || changesEmail;
            }
            return result;
        }

        public Task<User> DeactivateUserAsync(int idUsuario, int actorId)
        {
            return _userRepository.DeactivateUserAsync(idUsuario, actorId);
        }

        private static IEnumerable<Claim> CreateLoginClaims(UserLogin user)
        {
            var roleName = AppRoles.GetName(user.IdRol);

            return new[]
            {
                new Claim(ClaimTypes.NameIdentifier, user.IdUsuario!.Value.ToString()),
                new Claim(ClaimTypes.Role, roleName),
                new Claim("idRol", user.IdRol!.Value.ToString()),
                new Claim("nombreRol", roleName)
                ,new Claim("security_stamp", user.SecurityStamp ?? "")
                ,new Claim("session_started", DateTimeOffset.UtcNow.ToUnixTimeSeconds().ToString())
            };
        }
    }
}
