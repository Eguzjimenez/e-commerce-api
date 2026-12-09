using Concre_Innova_API.Application.DTOs.Responses;

namespace Concre_Innova_API.Application.Interfaces.Services
{
    public interface IEstadisticasService
    {
        Task<EstadisticasResumenResponseDto> ObtenerResumenAsync();
        Task<EstadisticasDashboardResponseDto> ObtenerDashboardAsync();
        Task<IEnumerable<ClienteFrecuenteResponseDto>> ObtenerClientesFrecuentesAsync(
            int top, DateTime? fechaDesde = null, DateTime? fechaHasta = null, int? idCategoria = null);
        Task<IEnumerable<EstadisticaCategoriaResponseDto>> ObtenerPorCategoriaAsync();
        Task<IEnumerable<ProductoDestacadoResponseDto>> ObtenerProductosDestacadosAsync(int top);
    }
}
