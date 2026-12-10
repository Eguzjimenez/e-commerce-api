using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Concre_Innova_API.Shared.Helpers;
using Concre_Innova_API.Infrastructure.Security;
using Concre_Innova_API.Controllers;
using Microsoft.AspNetCore.Http;
using Xunit;

namespace Concre_Innova_API.Tests;

public class SecurityHardeningTests
{
    [Theory]
    [InlineData("/images//comprobantes/7/file.png")]
    [InlineData("/images/./cotizaciones/7/file.png")]
    [InlineData("/images/productos/../visualizaciones/7/file.png")]
    [InlineData("\\images\\comprobantes\\7\\file.png")]
    public void File_provider_blocks_normalized_private_paths(string path)
    {
        var provider = new Concre_Innova_API.Infrastructure.Files.PublicFilesProvider(
            new Microsoft.Extensions.FileProviders.NullFileProvider());
        Assert.True(Concre_Innova_API.Infrastructure.Files.PublicFilesProvider.IsPrivate(path));
        Assert.False(provider.GetFileInfo(path).Exists);
        Assert.False(Concre_Innova_API.Infrastructure.Files.PublicFilesProvider.IsPrivate("images/productos/public.png"));
    }

    [Fact]
    public void Password_hashes_have_unique_salts_and_reject_wrong_passwords()
    {
        var first = PasswordHashing.Hash("ContraseñaSegura42!");
        var second = PasswordHashing.Hash("ContraseñaSegura42!");
        Assert.NotEqual(first, second);
        Assert.True(PasswordHashing.Verify("ContraseñaSegura42!", first));
        Assert.False(PasswordHashing.Verify("OtraContraseña42!", first));
    }

    [Fact]
    public void Legacy_SQL_hash_is_verified_for_upgrade_including_CP1252_characters()
    {
        var encoding = CodePagesEncodingProvider.Instance.GetEncoding(1252)!;
        var hash = Convert.ToHexString(SHA256.HashData(encoding.GetBytes("Contraseña42!")));
        Assert.True(PasswordHashing.Verify("Contraseña42!", hash));
        Assert.False(PasswordHashing.Verify("Incorrecta42!", hash));
    }

    [Theory]
    [InlineData("$PBKDF2$1$bad$bad")]
    [InlineData("$PBKDF2$999999999$bad$bad")]
    [InlineData("not-a-hash")]
    public void Malformed_hashes_are_rejected_without_unbounded_work(string hash) =>
        Assert.False(PasswordHashing.Verify("Contraseña42!", hash));

    [Theory]
    [InlineData(-9, false)]
    [InlineData(-7, true)]
    [InlineData(1, false)]
    public void Refresh_cannot_extend_a_session_beyond_its_absolute_limit(int hours, bool allowed)
    {
        var now = DateTimeOffset.UtcNow;
        var principal = new ClaimsPrincipal(new ClaimsIdentity(new[] {
            new Claim("session_started", now.AddHours(hours).ToUnixTimeSeconds().ToString()) }, "test"));
        Assert.Equal(allowed, SessionSecurityService.HasValidLifetime(principal, now));
    }

    [Theory]
    [InlineData("/images/comprobantes/7/file.png", true)]
    [InlineData("/images/cotizaciones/7/file.png", true)]
    [InlineData("/images/visualizaciones/7/file.png", true)]
    [InlineData("/images/productos/public.png", false)]
    [InlineData("/images/comprobantes-falso/public.png", false)]
    public void Static_middleware_never_serves_private_directories(string path, bool expected) =>
        Assert.Equal(expected, PrivateFilesController.IsPrivatePath(new PathString(path)));

    [Fact]
    public void Upload_rejects_HTML_disguised_as_an_image_and_excess_size()
    {
        Assert.False(ImageUploadPolicy.IsValid("<script>alert(1)</script>"u8, ".jpg"));
        Assert.False(ImageUploadPolicy.IsValid(new byte[ImageUploadPolicy.MaximumBytes + 1], ".png"));
        Assert.True(ImageUploadPolicy.IsValid(new byte[] { 137,80,78,71,13,10,26,10 }, ".png"));
    }
}
