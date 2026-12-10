using Concre_Innova_API.Application.Interfaces.Services;
using Concre_Innova_API.Domain.Constants;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Text.RegularExpressions;

namespace Concre_Innova_API.Controllers;

[ApiController]
[Authorize]
public class PrivateFilesController(IWebHostEnvironment environment,
    IRequestUserContextService users, IPermissionService permissions) : ControllerBase
{
    public static bool IsPrivatePath(PathString path) =>
        path.StartsWithSegments("/images/comprobantes", StringComparison.OrdinalIgnoreCase) ||
        path.StartsWithSegments("/images/cotizaciones", StringComparison.OrdinalIgnoreCase) ||
        path.StartsWithSegments("/images/visualizaciones", StringComparison.OrdinalIgnoreCase);

    [HttpGet("images/{module}/{owner:int}/{fileName}")]
    public async Task<IActionResult> Download(string module, int owner, string fileName)
    {
        if (module is not ("comprobantes" or "cotizaciones" or "visualizaciones") || owner <= 0 ||
            !Regex.IsMatch(fileName, @"\A[a-fA-F0-9]{32}\.(jpg|jpeg|png|webp|gif)\z", RegexOptions.CultureInvariant))
            return NotFound();
        var user = users.GetCurrentUser(HttpContext);
        if (!user.IsAuthenticated || !user.UserId.HasValue) return Unauthorized();
        var permission = PermissionCodes.PedidosVer;
        var quotationStaff = module == "cotizaciones" && AppRoles.RolesGestionCotizaciones.Split(',').Contains(user.RoleName);
        var canReadOther = quotationStaff || (module == "comprobantes" && user.RoleId.HasValue &&
            (await permissions.RoleHasPermissionAsync(user.RoleId.Value, permission) ||
             await permissions.RoleHasPermissionAsync(user.RoleId.Value, PermissionCodes.FacturasVer)));
        if (user.UserId != owner && !canReadOther) return Forbid();
        var relative = Path.Combine("images", module, owner.ToString(), fileName);
        var path = Path.Combine(environment.ContentRootPath, "private-files", relative);
        // Legacy files are still protected by this controller; static middleware skips these paths.
        if (!System.IO.File.Exists(path))
            path = Path.Combine(environment.WebRootPath ?? Path.Combine(environment.ContentRootPath, "wwwroot"), relative);
        if (!System.IO.File.Exists(path)) return NotFound();
        Response.Headers.CacheControl = "no-store";
        Response.Headers.XContentTypeOptions = "nosniff";
        var type = Path.GetExtension(fileName) switch { ".png" => "image/png", ".webp" => "image/webp", ".gif" => "image/gif", _ => "image/jpeg" };
        return PhysicalFile(path, type);
    }
}
