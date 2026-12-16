# Coleta informacoes do Linux da placa CRL-200S via ADB e salva em dumps/<data>/.
# So le: nao altera nada na placa e nao copia chaves (device.conf, valetudo_config.json).
#
# Uso:  .\scripts\coletar_info.ps1

$ErrorActionPreference = 'Stop'

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    $winget = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages\Google.PlatformTools_Microsoft.Winget.Source_8wekyb3d8bbwe\platform-tools'
    if (Test-Path (Join-Path $winget 'adb.exe')) { $env:Path += ";$winget" }
    else { Write-Error 'adb nao encontrado no PATH. Veja docs/conexao-usb.md.' }
}

$raiz    = Split-Path -Parent $PSScriptRoot
$destino = Join-Path $raiz ("dumps\" + (Get-Date -Format 'yyyy-MM-dd_HHmmss'))
New-Item -ItemType Directory -Force $destino | Out-Null

# Comandos sem aspas duplas: o PowerShell 5.1 as estraga ao passar para o adb.
$comandos = [ordered]@{
    'uname'      = 'uname -a'
    'cpuinfo'    = 'cat /proc/cpuinfo'
    'meminfo'    = 'cat /proc/meminfo'
    'cmdline'    = 'cat /proc/cmdline'
    'partitions' = 'cat /proc/partitions'
    'mounts'     = 'cat /proc/mounts'
    'df'         = 'df -h'
    'processos'  = 'for p in /proc/[0-9]*; do echo ${p#/proc/} $(tr ''\0'' '' '' < $p/cmdline 2>/dev/null); done'
    'dmesg'      = 'dmesg'
    'dev'        = 'ls -l /dev'
    'i2c'        = 'for d in /sys/bus/i2c/devices/*; do echo $d $(cat $d/name 2>/dev/null); done'
    'lsmod'      = 'lsmod'
    'ifconfig'   = 'ifconfig -a'
    'os-release' = 'cat /etc/openwrt_release'
    'modelo'     = 'grep ^model /etc/miio/device.conf'
    'inittab'    = 'cat /etc/inittab'
    'rc.d'       = 'ls -l /etc/rc.d'
    'rc.local'   = 'cat /etc/rc.local'
    'usr-sbin'   = 'ls -l /usr/sbin'
    'udisk'      = 'ls -lR /mnt/UDISK'
    'manifest'   = 'cat /mnt/UDISK/MANIFEST'
    'rosie-status' = 'sh /mnt/UDISK/rosie.sh status'
}

adb wait-for-device

# Cada comando grava num arquivo em /tmp da placa (sem PTY: sem \r e sem cores)
# e a pasta inteira vem de uma vez com adb pull, que copia os bytes sem alterar.
$remoto = '/tmp/coleta'
adb shell "rm -rf $remoto; mkdir -p $remoto" | Out-Null
foreach ($nome in $comandos.Keys) {
    Write-Host "-> $nome"
    adb shell "{ $($comandos[$nome]); } > $remoto/$nome.txt 2>&1" | Out-Null
}
adb pull "$remoto/." $destino | Out-Null
adb shell "rm -rf $remoto" | Out-Null

Write-Host "Pronto: $destino"
