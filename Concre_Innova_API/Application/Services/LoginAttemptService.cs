using Concre_Innova_API.Application.Interfaces.Services;
using System.Collections.Concurrent;

namespace Concre_Innova_API.Application.Services
{
    public class LoginAttemptService : ILoginAttemptService
    {
        private const int MaximumFailedAttempts = 5;
        private static readonly TimeSpan LockoutDuration = TimeSpan.FromMinutes(15);
        private static readonly ConcurrentDictionary<string, LoginAttemptState> AttemptsByEmail =
            new(StringComparer.OrdinalIgnoreCase);

        public bool IsBlocked(string email, out DateTime? blockedUntil)
        {
            blockedUntil = null;
            var normalizedEmail = NormalizeEmail(email);

            if (!AttemptsByEmail.TryGetValue(normalizedEmail, out var state))
                return false;

            if (state.LastAttempt < DateTime.UtcNow.Subtract(LockoutDuration))
            {
                AttemptsByEmail.TryRemove(normalizedEmail, out _);
                return false;
            }

            if (state.BlockedUntil is null)
                return false;

            if (state.BlockedUntil <= DateTime.UtcNow)
            {
                AttemptsByEmail.TryRemove(normalizedEmail, out _);
                return false;
            }

            blockedUntil = state.BlockedUntil;
            return true;
        }

        public void RecordFailedAttempt(string email)
        {
            var normalizedEmail = NormalizeEmail(email);
            var cutoff = DateTime.UtcNow.Subtract(LockoutDuration);
            foreach (var pair in AttemptsByEmail)
                if (pair.Value.LastAttempt < cutoff) AttemptsByEmail.TryRemove(pair);

            AttemptsByEmail.AddOrUpdate(
                normalizedEmail,
                _ => new LoginAttemptState { FailedAttempts = 1 },
                (_, current) =>
                {
                    var failures = current.FailedAttempts + 1;
                    return new LoginAttemptState
                    {
                        FailedAttempts = failures,
                        BlockedUntil = failures >= MaximumFailedAttempts ? DateTime.UtcNow.Add(LockoutDuration) : null
                    };
                });
        }

        public void ResetAttempts(string email)
        {
            AttemptsByEmail.TryRemove(NormalizeEmail(email), out _);
        }

        private static string NormalizeEmail(string email)
        {
            return string.IsNullOrWhiteSpace(email) ? string.Empty : email.Trim().ToLowerInvariant();
        }

        private class LoginAttemptState
        {
            public DateTime LastAttempt { get; } = DateTime.UtcNow;
            public int FailedAttempts { get; set; }
            public DateTime? BlockedUntil { get; set; }
        }
    }
}
