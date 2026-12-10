namespace Concre_Innova_API.Shared.Helpers;

public static class ImageUploadPolicy
{
    public const int MaximumBytes = 5 * 1024 * 1024;
    public static bool IsValid(ReadOnlySpan<byte> data, string extension)
    {
        if (data.Length == 0 || data.Length > MaximumBytes) return false;
        return extension.ToLowerInvariant() switch
        {
            ".jpg" or ".jpeg" => data.Length > 3 && data[0] == 0xff && data[1] == 0xd8 && data[2] == 0xff,
            ".png" => data.StartsWith(new byte[] { 137, 80, 78, 71, 13, 10, 26, 10 }),
            ".webp" => data.Length >= 12 && data[..4].SequenceEqual("RIFF"u8) && data.Slice(8, 4).SequenceEqual("WEBP"u8),
            ".gif" => data.StartsWith("GIF87a"u8) || data.StartsWith("GIF89a"u8),
            _ => false
        };
    }
}
