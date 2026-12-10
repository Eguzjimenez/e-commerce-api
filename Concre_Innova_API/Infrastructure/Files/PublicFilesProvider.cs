using Microsoft.Extensions.FileProviders;
using Microsoft.Extensions.Primitives;

namespace Concre_Innova_API.Infrastructure.Files;

// Enforce the boundary at the file provider as well as the HTTP path, including
// duplicate separators and dot segments that a filesystem might normalize.
public sealed class PublicFilesProvider(IFileProvider inner) : IFileProvider
{
    public static bool IsPrivate(string path)
    {
        var segments = new List<string>();
        foreach (var segment in path.Replace('\\', '/').Split('/', StringSplitOptions.RemoveEmptyEntries))
        {
            if (segment == ".") continue;
            if (segment == "..")
            {
                if (segments.Count == 0) return true;
                segments.RemoveAt(segments.Count - 1);
            }
            else segments.Add(segment);
        }
        return segments.Count >= 2 && segments[0].Equals("images", StringComparison.OrdinalIgnoreCase) &&
            new[] { "comprobantes", "cotizaciones", "visualizaciones" }.Contains(segments[1], StringComparer.OrdinalIgnoreCase);
    }

    public IFileInfo GetFileInfo(string subpath) => IsPrivate(subpath) ? new NotFoundFileInfo(subpath) : inner.GetFileInfo(subpath);
    public IDirectoryContents GetDirectoryContents(string subpath) => IsPrivate(subpath) ? NotFoundDirectoryContents.Singleton : inner.GetDirectoryContents(subpath);
    public IChangeToken Watch(string filter) => NullChangeToken.Singleton;
}
