using System.Security.Claims;
using Concre_Innova_API.Controllers;
using Concre_Innova_API.Infrastructure.Security;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Xunit;

namespace Concre_Innova_API.Tests;

public class PrivateFileAuthorizationTests
{
    [Theory]
    [InlineData("comprobantes")]
    [InlineData("cotizaciones")]
    [InlineData("visualizaciones")]
    public async Task A_client_cannot_read_another_clients_private_files(string module)
    {
        var controller = new PrivateFilesController(null!, new RequestUserContextService(), null!) {
            ControllerContext = new ControllerContext { HttpContext = new DefaultHttpContext {
                User = new ClaimsPrincipal(new ClaimsIdentity(new[] {
                    new Claim(ClaimTypes.NameIdentifier,"7"),new Claim("idRol","3"),
                    new Claim(ClaimTypes.Role,"Cliente") }, "test")) } } };
        // No permission service is needed for visualizations; other modules deny
        // clients via a service that explicitly rejects all permissions.
        controller = new PrivateFilesController(null!,new RequestUserContextService(),new DenyPermissions()) {
            ControllerContext = controller.ControllerContext };
        Assert.IsType<ForbidResult>(await controller.Download(module,8,$"{Guid.NewGuid():N}.png"));
    }

    private sealed class DenyPermissions : Concre_Innova_API.Application.Interfaces.Services.IPermissionService
    {
        public Task<bool> RoleHasPermissionAsync(int role,string code) => Task.FromResult(false);
        public Task<IEnumerable<Concre_Innova_API.Application.DTOs.Responses.RolePermissionsResponseDto>> GetRolePermissionsAsync() => throw new NotSupportedException();
        public Task<Concre_Innova_API.Application.DTOs.Responses.RolePermissionsResponseDto?> GetRolePermissionsAsync(int role) => throw new NotSupportedException();
        public Task<Concre_Innova_API.Application.DTOs.Responses.OperacionResponseDto> UpdateRolePermissionsAsync(Concre_Innova_API.Application.DTOs.Requests.UpdateRolePermissionsRequest request) => throw new NotSupportedException();
    }
}
