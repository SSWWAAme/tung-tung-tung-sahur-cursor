param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'tung-tung-tung-sahur-cursor-Windows.zip'
    $expected = '25bb848e8d5a59488ea7656743b95adcb5327b8f66f02532d2d0140d4f94df8d'
    $parts = @(
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.001','562ac1be89f65bec43e0734aaadc864532ccd54ed0c220cc22ff8afdb1614a19')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.002','b48583cd61a782e78886d9ee4e5c4dce33ff77790ac0c703988616fa5b33d32a')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.003','bb21afcfd35a68cefa529d039c7c875f5e184c0405a87fe2e40352f617f3da4f')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.004','e0f92c1c4ce47a8b1013749aca1c317dad41164b370b4d3596ae926c3608d46e')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.005','e0aa49c0c3c9c518dcebd86bf58e09c4868ed06be58ba484174c4a2ac52dde68')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.006','70971c4d7f6a882149508ff4e1b2009da3cdab704bdcc1e3323441ff5379578e')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.007','2816f56634dfc1ae999bcf49a4ec86ca31631fbfb485047183e9cf62d6decf69')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.008','30e1bec75a867b1389bf636cf82f15ff4de48a1a38da1ac00ffe3de38a4da229')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.009','2573038d11069c594391eefa5f6ea4bc85b5584cb6a786ca86e5276fd94abc2c')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.010','b1b452f70864c5b6dd9319eb7fb3d3fca9e0257b60b6dfdf32c47c44cc55e5c1')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.011','f030069f3dec42e24f410800196de4251f464387e7d3d349f1bab8d40a19c832')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.012','b6eda0d29c52d8d2c727e4bf18022c90e6bbf145bcddb24d06aed50b18299965')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.013','89a580249ec91bfb72873a4696ca75630f1dac8c8412508cebf0da3a0eaf323f')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.014','e63f6cfe3520a5f41fe9547736121da3d2c9aee61dda3cb0ef18f4a20dfd7252')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.015','2c5b5a466575ca828a4715ec4835fb1b801c784d9748975721633b622bb7126b')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.016','28e73883755f2d726eeabfbf97fd3041afc29bf157935c4ea8b015906455cabd')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.017','33ae4ee9dc7b39dd41310a61f836080cc65bcc836f90342068daf408a11493f1')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.018','920f649b24598cb70ff06b3d81dd6f803998bfe7a5f16b76f3691704b3fca04c')
        ,@('tung-tung-tung-sahur-cursor-Windows.zip.019','42f17676e0e246f18c4c359c5b2af21f23a840b55f54362de12f9c20fd36e593')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\tung-tung-tung-sahur-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/tung-tung-tung-sahur-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
