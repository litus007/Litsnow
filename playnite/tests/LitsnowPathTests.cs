using System;
using System.IO;
using System.Linq;
using Litsnow.Playnite.Services;

public static class LitsnowPathTests
{
    public static void Run()
    {
        var candidates = LitsnowPath.GetDefaultCandidatePaths().ToList();
        var local = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        Require(candidates[0] == Path.Combine(local, "Litsnow", "bin", "Litsnow.exe"),
            "The current per-user Qt installation must be tried first");
        Require(candidates.Contains(Path.Combine(local, "Programs", "Litsnow", "bin", "Litsnow.exe")),
            "Missing the per-user Programs Qt layout");
        foreach (var folder in new[] { Environment.SpecialFolder.ProgramFiles, Environment.SpecialFolder.ProgramFilesX86 })
        {
            var directory = Environment.GetFolderPath(folder);
            if (string.IsNullOrWhiteSpace(directory))
            {
                continue;
            }
            foreach (var channel in new[] { "Litsnow", "Litsnow Nightly", "Litsnow Supporter" })
            {
                Require(candidates.Contains(Path.Combine(directory, channel, "bin", "Litsnow.exe")),
                    "Missing Qt MSI layout: " + directory + "/" + channel);
            }
            Require(candidates.Contains(Path.Combine(directory, "Litsnow", "Litsnow.exe")),
                "Existing executable discovery candidates must be preserved");
        }
        foreach (var directory in new[] { local, Path.Combine(local, "Programs") })
        {
            Require(candidates.Contains(Path.Combine(directory, "Litsnow", "Litsnow.exe")),
                "Existing per-user discovery candidates must be preserved");
        }

        var root = Path.Combine(Path.GetTempPath(), "litsnow-path-tests-" + Guid.NewGuid().ToString("N"));
        try
        {
            Directory.CreateDirectory(Path.Combine(root, "custom install", "bin"));
            var configured = Path.Combine(root, "custom install", "bin", "Litsnow.exe");
            File.WriteAllText(configured, "fixture");
            Require(LitsnowPath.ResolveExecutablePath(configured) == configured,
                "An existing explicitly configured executable must take precedence");
            var expected = candidates.FirstOrDefault(File.Exists);
            foreach (var invalid in new[] { null, "", " ", root, Path.Combine(root, "missing.exe") })
            {
                Require(LitsnowPath.ResolveExecutablePath(invalid) == expected,
                    "Invalid configured paths must fall back to the default candidates");
            }
            foreach (var name in new[] { "Litsnow 1.0.2", "Litsnow 1.0.10", "Litsnow Nightly", "Litsnow Supporter", "Litsnow unrelated" })
            {
                var bin = Path.Combine(root, name, "bin");
                Directory.CreateDirectory(bin);
                File.WriteAllText(Path.Combine(bin, "Litsnow.exe"), "fixture");
            }
            var machine = LitsnowPath.GetMachineCandidatePaths(root).ToList();
            Require(machine.Where(File.Exists).First() == Path.Combine(root, "Litsnow 1.0.10", "bin", "Litsnow.exe"),
                "Versioned stable MSI installations must be detected in numeric version order");
            Require(machine.Contains(Path.Combine(root, "Litsnow Nightly", "bin", "Litsnow.exe")),
                "Nightly MSI installation was not detected");
            Require(machine.Contains(Path.Combine(root, "Litsnow Supporter", "bin", "Litsnow.exe")),
                "Supporter MSI installation was not detected");
            Require(!machine.Contains(Path.Combine(root, "Litsnow unrelated", "bin", "Litsnow.exe")),
                "An unrelated directory was accepted as a versioned installation");
            Require(!LitsnowPath.GetMachineCandidatePaths("").Any(),
                "Missing system directories must not produce relative candidates");
            Require(LitsnowPath.GetMachineCandidatePaths(Path.Combine(root, "absent")).Any(),
                "Missing installation directories must not throw");
        }
        finally
        {
            if (Directory.Exists(root))
            {
                Directory.Delete(root, true);
            }
        }
    }

    private static void Require(bool condition, string message)
    {
        if (!condition)
        {
            throw new InvalidOperationException(message);
        }
    }
}
