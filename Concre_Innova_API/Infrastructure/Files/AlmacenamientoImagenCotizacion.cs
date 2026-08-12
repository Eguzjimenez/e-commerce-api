using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.Interfaces.Services;
using Concre_Innova_API.Application.Models;

namespace Concre_Innova_API.Infrastructure.Files
{
    public class AlmacenamientoImagenCotizacion : IAlmacenamientoImagenCotizacion
    {
        private const string CarpetaModulo = "cotizaciones";

        private readonly AlmacenamientoImagenesEnDisco _almacenamiento;

        public AlmacenamientoImagenCotizacion(IWebHostEnvironment environment)
        {
            _almacenamiento = new AlmacenamientoImagenesEnDisco(environment, CarpetaModulo);
        }

        public async Task<CotizacionImagenAlmacenada> GuardarAsync(
            int idUsuario,
            CotizacionImagenUploadDto imagen,
            string extension,
            CancellationToken cancellationToken)
        {
            var rutaArchivo = await _almacenamiento.GuardarAsync(
                idUsuario,
                imagen.Contenido,
                extension,
                cancellationToken);

            return new CotizacionImagenAlmacenada
            {
                RutaArchivo = rutaArchivo,
                NombreOriginal = Path.GetFileName(imagen.NombreOriginal),
                TipoContenido = imagen.TipoContenido,
                TamanoBytes = imagen.Contenido.LongLength
            };
        }

        public Task EliminarAsync(
            IEnumerable<string> rutasRelativas,
            CancellationToken cancellationToken)
        {
            return _almacenamiento.EliminarAsync(rutasRelativas, cancellationToken);
        }
    }
}
