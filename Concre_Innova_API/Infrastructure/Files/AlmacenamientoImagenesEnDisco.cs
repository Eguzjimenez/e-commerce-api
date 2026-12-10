namespace Concre_Innova_API.Infrastructure.Files
{
    /// <summary>
    /// Guarda y elimina imagenes subidas por los usuarios dentro de
    /// private-files/images/{carpetaModulo}/{idUsuario}. Es la pieza compartida por
    /// los modulos que aceptan imagenes, para no repetir el manejo de rutas.
    /// </summary>
    public class AlmacenamientoImagenesEnDisco
    {
        private static readonly SemaphoreSlim UploadGate = new(1, 1);
        private readonly string _wwwRootPath;
        private readonly string _moduloRootPath;

        public AlmacenamientoImagenesEnDisco(
            IWebHostEnvironment environment,
            string carpetaModulo)
        {
            _wwwRootPath = Path.Combine(environment.ContentRootPath, "private-files");
            CarpetaModulo = carpetaModulo;
            _moduloRootPath = Path.Combine(_wwwRootPath, "images", carpetaModulo);
        }

        public string CarpetaModulo { get; }

        /// <summary>
        /// Escribe la imagen y devuelve su ruta autenticada.
        /// </summary>
        public async Task<string> GuardarAsync(
            int idUsuario,
            byte[] contenido,
            string extension,
            CancellationToken cancellationToken)
        {
            if (!Concre_Innova_API.Shared.Helpers.ImageUploadPolicy.IsValid(contenido, extension))
                throw new InvalidDataException("La imagen no es válida o supera los 5 MB.");
            var userDirectory = Path.Combine(_moduloRootPath, idUsuario.ToString());
            Directory.CreateDirectory(userDirectory);
            await UploadGate.WaitAsync(cancellationToken);
            try
            {
                var existing = new DirectoryInfo(userDirectory).EnumerateFiles().ToArray();
                if (existing.Length >= 100 || existing.Sum(file => file.Length) + contenido.Length > 100L * 1024 * 1024)
                    throw new InvalidDataException("Se alcanzó la cuota de imágenes de este módulo.");

                var fileName = $"{Guid.NewGuid():N}{extension}";
                var physicalPath = Path.Combine(userDirectory, fileName);

                await File.WriteAllBytesAsync(physicalPath, contenido, cancellationToken);

                return $"images/{CarpetaModulo}/{idUsuario}/{fileName}";
            }
            finally { UploadGate.Release(); }
        }

        /// <summary>
        /// Elimina archivos ignorando cualquier ruta que apunte fuera de la
        /// carpeta del modulo.
        /// </summary>
        public Task EliminarAsync(
            IEnumerable<string> rutasRelativas,
            CancellationToken cancellationToken)
        {
            foreach (var rutaRelativa in rutasRelativas)
            {
                cancellationToken.ThrowIfCancellationRequested();
                EliminarArchivoDelModulo(rutaRelativa);
            }

            return Task.CompletedTask;
        }

        private void EliminarArchivoDelModulo(string rutaRelativa)
        {
            if (string.IsNullOrWhiteSpace(rutaRelativa))
                return;

            var normalizedRelativePath = rutaRelativa
                .Replace('/', Path.DirectorySeparatorChar)
                .TrimStart(Path.DirectorySeparatorChar);
            var physicalPath = Path.GetFullPath(
                Path.Combine(_wwwRootPath, normalizedRelativePath));
            var allowedRoot = Path.GetFullPath(_moduloRootPath) +
                Path.DirectorySeparatorChar;

            if (!physicalPath.StartsWith(allowedRoot, StringComparison.OrdinalIgnoreCase))
                return;

            if (File.Exists(physicalPath))
            {
                File.Delete(physicalPath);
            }
        }
    }
}
