using System;
using System.Collections.Generic;
using System.IO;

namespace Litsnow.Playnite.Services
{
    internal static class LitsnowPath
    {
        public static IEnumerable<string> GetDefaultCandidatePaths()
        {
            var localAppData = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
            yield return Path.Combine(localAppData, "Litsnow", "bin", "Litsnow.exe");
            yield return Path.Combine(localAppData, "Programs", "Litsnow", "bin", "Litsnow.exe");
            yield return Path.Combine(localAppData, "Programs", "Litsnow", "Litsnow.exe");
            yield return Path.Combine(localAppData, "Litsnow", "Litsnow.exe");

            var programFiles = Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles);
            foreach (var candidate in GetMachineCandidatePaths(programFiles))
            {
                yield return candidate;
            }

            var programFilesX86 = Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86);
            foreach (var candidate in GetMachineCandidatePaths(programFilesX86))
            {
                yield return candidate;
            }
        }

        internal static IEnumerable<string> GetMachineCandidatePaths(string directory)
        {
            if (string.IsNullOrWhiteSpace(directory))
            {
                yield break;
            }
            yield return Path.Combine(directory, "Litsnow", "bin", "Litsnow.exe");
            var versioned = new List<KeyValuePair<Version, string>>();
            try
            {
                if (Directory.Exists(directory))
                {
                    foreach (var path in Directory.GetDirectories(directory, "Litsnow *"))
                    {
                        if (Version.TryParse(Path.GetFileName(path).Substring("Litsnow ".Length), out var version))
                        {
                            versioned.Add(new KeyValuePair<Version, string>(version, path));
                        }
                    }
                }
            }
            catch (IOException)
            {
                versioned.Clear();
            }
            catch (UnauthorizedAccessException)
            {
                versioned.Clear();
            }
            versioned.Sort((left, right) => right.Key.CompareTo(left.Key));
            foreach (var installation in versioned)
            {
                yield return Path.Combine(installation.Value, "bin", "Litsnow.exe");
            }
            foreach (var name in new[] { "Litsnow Nightly", "Litsnow Supporter" })
            {
                yield return Path.Combine(directory, name, "bin", "Litsnow.exe");
            }
            yield return Path.Combine(directory, "Litsnow", "Litsnow.exe");
        }

        public static string ResolveExecutablePath(string configuredPath)
        {
            if (!string.IsNullOrWhiteSpace(configuredPath) && File.Exists(configuredPath))
            {
                return configuredPath;
            }

            foreach (var candidate in GetDefaultCandidatePaths())
            {
                if (File.Exists(candidate))
                {
                    return candidate;
                }
            }

            return null;
        }
    }
}
