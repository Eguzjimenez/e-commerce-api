using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Application.Services;
using Xunit;

namespace Concre_Innova_API.Tests;

public class EstadisticasServiceTests
{
    [Fact]
    public async Task Propaga_filtros_y_normaliza_fechas_sin_perder_el_resultado()
    {
        var repository = new EstadisticasRepositoryFake();
        var service = new EstadisticasService(repository);
        var desde = new DateTime(2026, 8, 1, 12, 30, 0);
        var hasta = new DateTime(2026, 8, 31, 20, 15, 0);

        var result = await service.ObtenerClientesFrecuentesAsync(8, desde, hasta, 3);

        Assert.Equal((8, desde.Date, hasta.Date, 3), repository.Filtros);
        Assert.Same(repository.Clientes, result);
    }

    [Fact]
    public async Task Mantiene_la_consulta_sin_filtros_y_el_top_por_defecto()
    {
        var repository = new EstadisticasRepositoryFake();
        await new EstadisticasService(repository).ObtenerClientesFrecuentesAsync(0);
        Assert.Equal((10, (DateTime?)null, (DateTime?)null, (int?)null), repository.Filtros);
    }

    [Fact]
    public async Task Admite_una_sola_fecha()
    {
        var repository = new EstadisticasRepositoryFake();
        var hasta = new DateTime(2026, 12, 9);
        await new EstadisticasService(repository).ObtenerClientesFrecuentesAsync(5, fechaHasta: hasta);
        Assert.Equal((5, (DateTime?)null, hasta, (int?)null), repository.Filtros);
    }

    [Theory]
    [InlineData(0)]
    [InlineData(-1)]
    public async Task Rechaza_categorias_invalidas_sin_consultar_la_base(int idCategoria)
    {
        var repository = new EstadisticasRepositoryFake();
        await Assert.ThrowsAsync<ArgumentException>(() =>
            new EstadisticasService(repository).ObtenerClientesFrecuentesAsync(10, idCategoria: idCategoria));
        Assert.False(repository.Consultado);
    }

    [Fact]
    public async Task Rechaza_el_rango_invertido_sin_consultar_la_base()
    {
        var repository = new EstadisticasRepositoryFake();
        await Assert.ThrowsAsync<ArgumentException>(() => new EstadisticasService(repository)
            .ObtenerClientesFrecuentesAsync(10, new DateTime(2026, 9, 1), new DateTime(2026, 8, 1)));
        Assert.False(repository.Consultado);
    }

    [Fact]
    public async Task Rechaza_la_fecha_final_que_desbordaria_el_limite_sql()
    {
        var repository = new EstadisticasRepositoryFake();
        await Assert.ThrowsAsync<ArgumentException>(() => new EstadisticasService(repository)
            .ObtenerClientesFrecuentesAsync(10, fechaHasta: DateTime.MaxValue));
        Assert.False(repository.Consultado);
    }

    private sealed class EstadisticasRepositoryFake : IEstadisticasRepository
    {
        public bool Consultado { get; private set; }
        public (int Top, DateTime? Desde, DateTime? Hasta, int? Categoria) Filtros { get; private set; }
        public IEnumerable<ClienteFrecuenteResponseDto> Clientes { get; } =
            new[] { new ClienteFrecuenteResponseDto { IdCliente = 7, CantidadPedidos = 2 } };

        public Task<IEnumerable<ClienteFrecuenteResponseDto>> ObtenerClientesFrecuentesAsync(
            int top, DateTime? fechaDesde = null, DateTime? fechaHasta = null, int? idCategoria = null)
        {
            Consultado = true;
            Filtros = (top, fechaDesde, fechaHasta, idCategoria);
            return Task.FromResult(Clientes);
        }

        public Task<EstadisticasResumenResponseDto> ObtenerResumenAsync() => throw new NotSupportedException();
        public Task<EstadisticasDashboardResponseDto> ObtenerDashboardAsync() => throw new NotSupportedException();
        public Task<IEnumerable<EstadisticaCategoriaResponseDto>> ObtenerPorCategoriaAsync() => throw new NotSupportedException();
        public Task<IEnumerable<ProductoDestacadoResponseDto>> ObtenerProductosDestacadosAsync(int top) => throw new NotSupportedException();
    }
}
