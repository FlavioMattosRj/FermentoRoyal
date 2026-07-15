#Requires -Version 7.0
<#
    Define a entrada AutoRun do CMD (Command Processor) no registry do
    usuario atual (HKCU) para executar fermento-royal.bat.

    Antes de alterar, salva o estado anterior da chave/valor em
    autorun-backup.json (na mesma pasta) para permitir desfazer a
    alteracao com Undo-CmdAutorun.ps1.
#>

$ErrorActionPreference = 'Stop'

$keyPath = 'HKCU:\Software\Microsoft\Command Processor'
$valueName = 'AutoRun'
$batPath = Join-Path -Path $PSScriptRoot -ChildPath 'fermento-royal.bat'
$backupPath = Join-Path -Path $PSScriptRoot -ChildPath 'autorun-backup.json'

if (-not (Test-Path -Path $batPath)) {
    throw "Nao foi possivel encontrar '$batPath'. Certifique-se de que fermento-royal.bat esta na mesma pasta."
}

$keyExisted = Test-Path -Path $keyPath
$valueExisted = $false
$previousValue = $null

if ($keyExisted) {
    $item = Get-ItemProperty -Path $keyPath -Name $valueName -ErrorAction SilentlyContinue
    if ($null -ne $item -and $item.PSObject.Properties.Name -contains $valueName) {
        $valueExisted = $true
        $previousValue = $item.$valueName
    }
}

$backup = [ordered]@{
    KeyExisted     = $keyExisted
    ValueExisted   = $valueExisted
    PreviousValue  = $previousValue
    BackedUpAt     = (Get-Date).ToString('o')
}
$backup | ConvertTo-Json | Set-Content -Path $backupPath -Encoding utf8

if (-not $keyExisted) {
    New-Item -Path $keyPath -Force | Out-Null
}

$autorunCommand = '"' + $batPath + '"'
New-ItemProperty -Path $keyPath -Name $valueName -Value $autorunCommand -PropertyType String -Force | Out-Null

Write-Host "AutoRun definido em '$keyPath' para executar: $autorunCommand"
Write-Host "Estado anterior salvo em '$backupPath'."
