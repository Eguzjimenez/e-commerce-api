using Concre_Innova_API.Application.Interfaces.Services;
using Concre_Innova_API.Application.Security;
using Concre_Innova_API.Domain.Constants;
using Microsoft.AspNetCore.Mvc;

namespace Concre_Innova_API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class EstadisticasController : ControllerBase
    {
        private readonly IEstadisticasService _estadisticasService;
        private readonly IRequestUserContextService _requestUserContextService;
        private readonly IAuditService _auditService;
        private readonly IPermissionService _permissionService;

        public EstadisticasController(
            IEstadisticasService estadisticasService,
            IRequestUserContextService requestUserContextService,
            IAuditService auditService,
            IPermissionService permissionService)
        {
            _estadisticasService = estadisticasService;
            _requestUserContextService = requestUserContextService;
            _auditService = auditService;
            _permissionService = permissionService;
        }

        [HttpGet("resumen")]
        public async Task<ActionResult> ObtenerResumen()
        {
            var userContext = _requestUserContextService.GetCurrentUser(HttpContext);
            var denied = await RequirePermissionAsync(userContext, "ACCESS");
            if (denied != null)
                return denied;

            try
            {
                var resumen = await _estadisticasService.ObtenerResumenAsync();
                return Ok(resumen);
            }
            catch (Exception)
            {
                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    new { message = "Error al obtener el resumen de estadisticas." });
            }
        }

        [HttpGet("dashboard")]
        public async Task<ActionResult> ObtenerDashboard()
        {
            var userContext = _requestUserContextService.GetCurrentUser(HttpContext);
            var denied = await RequirePermissionAsync(userContext, "ACCESS");
            if (denied != null)
                return denied;

            try
            {
                var dashboard = await _estadisticasService.ObtenerDashboardAsync();
                return Ok(dashboard);
            }
            catch (Exception)
            {
                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    new { message = "Error al obtener los indicadores del panel." });
            }
        }

        [HttpGet("clientes-frecuentes")]
        public async Task<ActionResult> ObtenerClientesFrecuentes(
            [FromQuery] int top = 10,
            [FromQuery] DateTime? fechaDesde = null,
            [FromQuery] DateTime? fechaHasta = null,
            [FromQuery] int? idCategoria = null)
        {
            var userContext = _requestUserContextService.GetCurrentUser(HttpContext);
            var denied = await RequirePermissionAsync(userContext, "ACCESS");
            if (denied != null)
                return denied;

            try
            {
                var clientes = await _estadisticasService.ObtenerClientesFrecuentesAsync(
                    top, fechaDesde, fechaHasta, idCategoria);
                return Ok(clientes);
            }
            catch (ArgumentException ex)
            {
                return BadRequest(new { message = ex.Message });
            }
            catch (Exception)
            {
                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    new { message = "Error al obtener los clientes frecuentes." });
            }
        }

        [HttpGet("categorias")]
        public async Task<ActionResult> ObtenerPorCategoria()
        {
            var userContext = _requestUserContextService.GetCurrentUser(HttpContext);
            var denied = await RequirePermissionAsync(userContext, "ACCESS");
            if (denied != null)
                return denied;

            try
            {
                var categorias = await _estadisticasService.ObtenerPorCategoriaAsync();
                return Ok(categorias);
            }
            catch (Exception)
            {
                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    new { message = "Error al obtener las estadisticas por categoría." });
            }
        }

        [HttpGet("productos-destacados")]
        public async Task<ActionResult> ObtenerProductosDestacados([FromQuery] int top = 5)
        {
            var userContext = _requestUserContextService.GetCurrentUser(HttpContext);
            var denied = await RequirePermissionAsync(userContext, "ACCESS");
            if (denied != null)
                return denied;

            try
            {
                var productos = await _estadisticasService.ObtenerProductosDestacadosAsync(top);
                return Ok(productos);
            }
            catch (Exception)
            {
                return StatusCode(
                    StatusCodes.Status500InternalServerError,
                    new { message = "Error al obtener los productos destacados." });
            }
        }

        private async Task<ActionResult?> RequirePermissionAsync(
            RequestUserContext userContext,
            string operation)
        {
            if (!userContext.IsAuthenticated || !userContext.RoleId.HasValue)
                return Unauthorized(new { message = "Debe iniciar sesión para acceder a este recurso." });

            var hasPermission = await _permissionService.RoleHasPermissionAsync(
                userContext.RoleId.Value,
                PermissionCodes.EstadisticasVer);

            if (hasPermission)
                return null;

            await _auditService.RecordAsync(
                userContext,
                "Estadisticas",
                "DENIED",
                $"Intento no autorizado de {operation} con permiso {PermissionCodes.EstadisticasVer}.");

            return StatusCode(
                StatusCodes.Status403Forbidden,
                new { message = "No tiene permisos para realizar esta acción." });
        }
    }
}
