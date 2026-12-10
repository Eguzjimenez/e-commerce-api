using System.Security.Claims;
using System.Text.Json;
using Concre_Innova_API.Controllers;
using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Services;
using Concre_Innova_API.Application.Security;
using Concre_Innova_API.Application.Validators;
using Concre_Innova_API.Domain.Entities;
using Concre_Innova_API.Infrastructure.Security;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Xunit;
namespace Concre_Innova_API.Tests;
public class DesignAuthorizationTests
{
    private static ControllerContext Context(int role=1) => new() { HttpContext = new DefaultHttpContext {
        User = new ClaimsPrincipal(new ClaimsIdentity(new[] { new Claim(ClaimTypes.NameIdentifier,"7"),
            new Claim("idRol",role.ToString()),new Claim(ClaimTypes.Role,role==1?"Administrador":"Cliente") },"test")) } };
    private static UsersController Users(int role=1) => new(null!,new RequestUserContextService(),new Audit(),new UserRequestValidator(),new Permissions()) { ControllerContext=Context(role) };
    [Theory]
    [InlineData(1)]
    [InlineData(3)]
    public async Task Full_profile_is_owner_only_even_for_admin(int role)
    {
        Assert.Equal(403,Assert.IsType<ObjectResult>((await Users(role).GetUserInfo(8)).Result).StatusCode);
        Assert.Equal(403,Assert.IsType<ObjectResult>((await Users(role).UpdateUserInfo(new() {IdUsuario=8})).Result).StatusCode);
    }
    [Fact]
    public async Task Admin_cannot_choose_another_persons_password()
    {
        var result=await Users().NewUser(new() {Correo="other@example.test",Contrasena="ChosenByAdmin42!",IdRol=1});
        Assert.Equal(403,Assert.IsType<ObjectResult>(result.Result).StatusCode);
    }
    [Fact]
    public async Task Admin_cannot_change_own_role_or_deactivate_self()
    {
        Assert.IsType<BadRequestObjectResult>(await Users().UpdateUser(new() {IdUsuario=7,IdRol=4}));
        Assert.IsType<BadRequestObjectResult>(await Users().DeactivateUser(7));
    }
    [Theory]
    [InlineData("contrasena")]
    [InlineData("correo")]
    [InlineData("nombre")]
    public void Role_endpoint_rejects_personal_fields(string field)
    {
        var json="{\"idUsuario\":8,\"idRol\":3,\""+field+"\":\"forbidden\"}";
        Assert.Throws<JsonException>(()=>JsonSerializer.Deserialize<UpdateUserRequest>(json,new JsonSerializerOptions(JsonSerializerDefaults.Web)));
    }
    [Fact]
    public void Password_is_never_serialized_from_domain_user()
    {
        Assert.DoesNotContain("secret",JsonSerializer.Serialize(new User {Contrasena="secret"}));
    }
    [Fact]
    public async Task Browser_cannot_forge_authoritative_audit_events()
    {
        var controller=new BitacoraController(null!,new RequestUserContextService(),new Permissions(),new Audit()) {ControllerContext=Context(3)};
        Assert.Equal(403,Assert.IsType<ObjectResult>(await controller.Register(new() {IdUsuario=8,Operacion="UPDATE"})).StatusCode);
    }
    private sealed class Audit : IAuditService
    {
        public Task RecordLoginAttemptAsync(int? id,string email,bool ok,string ip,string description)=>Task.CompletedTask;
        public Task RecordAsync(RequestUserContext context,string module,string operation,string description)=>Task.CompletedTask;
    }
    private sealed class Permissions : IPermissionService
    {
        public Task<bool> RoleHasPermissionAsync(int role,string code)=>Task.FromResult(role==1);
        public Task<IEnumerable<RolePermissionsResponseDto>> GetRolePermissionsAsync()=>throw new NotSupportedException();
        public Task<RolePermissionsResponseDto?> GetRolePermissionsAsync(int role)=>throw new NotSupportedException();
        public Task<OperacionResponseDto> UpdateRolePermissionsAsync(UpdateRolePermissionsRequest request)=>throw new NotSupportedException();
    }
}
