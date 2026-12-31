param([Parameter(Mandatory)][ValidateSet('Debug','Release')][string]$Configuration)
$ErrorActionPreference = 'Stop'
$executable = (Get-Process -Id $PID).Path
if ($executable -ne $env:CI_PWSH) { throw "Unexpected CI shell: $executable" }
Write-Host "Image $env:ImageOS $env:ImageVersion | Windows $([Environment]::OSVersion.Version) | PowerShell $($PSVersionTable.PSVersion) $executable"
Write-Host "Archive module $((Get-Command Compress-Archive).Module.Version)"

# Query the opened directory, including the actual target of a volume mount point.
Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Text;
using Microsoft.Win32.SafeHandles;
public static class CiVolume {
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    static extern SafeFileHandle CreateFile(string name, uint access, uint share,
        IntPtr security, uint disposition, uint flags, IntPtr template);
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true, ExactSpelling=true)]
    static extern bool GetVolumeInformationByHandleW(SafeFileHandle handle, IntPtr label,
        uint labelSize, out uint serial, out uint maxLength, out uint flags, StringBuilder fs, uint fsSize);
    public static string FileSystem(string path) {
        using (var handle = CreateFile(path, 0x80, 7, IntPtr.Zero, 3, 0x02000000, IntPtr.Zero)) {
            if (handle.IsInvalid) throw new Win32Exception(Marshal.GetLastWin32Error());
            var fs = new StringBuilder(64);
            uint serial, maxLength, flags;
            if (!GetVolumeInformationByHandleW(handle, IntPtr.Zero, 0, out serial, out maxLength,
                out flags, fs, (uint)fs.Capacity)) throw new Win32Exception(Marshal.GetLastWin32Error());
            return fs.ToString();
        }
    }
}
'@
function Get-DirectoryFileSystem([string]$Directory) {
    $path = (Get-Item -LiteralPath $Directory).FullName
    $fs = [CiVolume]::FileSystem($path)
    Write-Host "$path | $fs"
    return $fs
}
Write-Host 'GITHUB_WORKSPACE'
$null = Get-DirectoryFileSystem $env:GITHUB_WORKSPACE
Write-Host 'RUNNER_TEMP'
$null = Get-DirectoryFileSystem $env:RUNNER_TEMP
$testRoot = $null
foreach ($parent in @($env:RUNNER_TEMP, [IO.Path]::GetTempPath(), (Join-Path $env:LOCALAPPDATA 'Temp')) | Select-Object -Unique) {
    if ((Test-Path -LiteralPath $parent -PathType Container) -and (Get-DirectoryFileSystem $parent) -eq 'NTFS') {
        # Keep room for legacy .NET Framework fixture and backup filenames.
        $testRoot = (New-Item -ItemType Directory -Path (Join-Path $parent ([IO.Path]::GetRandomFileName()))).FullName
        break
    }
}
if (!$testRoot -or (Get-DirectoryFileSystem $testRoot) -ne 'NTFS') { throw 'Regression fixtures require a verified NTFS directory.' }

$msbuild = (Get-Command msbuild.exe -CommandType Application).Source
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
$instances = & $vswhere -products '*' -version '[18.0,19.0)' -format json | Out-String | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw 'Visual Studio discovery failed.' }
$instance = @($instances | Where-Object { $msbuild.StartsWith(($_.installationPath + '\'), [StringComparison]::OrdinalIgnoreCase) })
if ($instance.Count -ne 1) { throw "Cannot identify the stable Visual Studio installation for $msbuild." }
Write-Host "Visual Studio $($instance[0].installationVersion) | MSBuild $msbuild"
& $msbuild -nologo -version
if ($LASTEXITCODE -ne 0) { throw 'Cannot read MSBuild version.' }
$csc = Join-Path (Split-Path $msbuild) 'Roslyn/csc.exe'
Write-Host "Compiler $csc"
& $csc -version
if ($LASTEXITCODE -ne 0) { throw 'Cannot read compiler version.' }
$framework = Join-Path ${env:ProgramFiles(x86)} 'Reference Assemblies/Microsoft/Framework/.NETFramework/v4.8/mscorlib.dll'
if (!(Test-Path -LiteralPath $framework -PathType Leaf)) { throw 'Missing .NET Framework 4.8 targeting pack.' }
Write-Host "Reference assembly $framework"
& $msbuild "$PSScriptRoot/../src/MusicBee.LrclibLyrics/MusicBee.LrclibLyrics.csproj" -nologo "/p:Configuration=$Configuration" /p:Platform=AnyCPU /p:DistributionBuild=true '-getProperty:Configuration,Platform,PlatformTarget,TargetFrameworkVersion,LangVersion,DefineConstants,Optimize,Deterministic'
if ($LASTEXITCODE -ne 0) { throw 'Cannot evaluate the distribution build configuration.' }
"TEMP=$testRoot", "TMP=$testRoot", "LRCLIB_FIXTURE_ROOT=$testRoot" | Out-File -LiteralPath $env:GITHUB_ENV -Encoding utf8 -Append
