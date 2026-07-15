

#Requires -Version 7.0
<#
    Desfaz a alteracao feita por Set-CmdAutorun.ps1, devolvendo a
    entrada AutoRun do CMD (Command Processor) no registry do usuario
    (HKCU) ao estado em que se encontrava antes, quer ela existisse
    antes, quer nao. Le o estado anterior de autorun-backup.json.
#>

$ErrorActionPreference = 'Stop'

$keyPath = 'HKCU:\Software\Microsoft\Command Processor'
$valueName = 'AutoRun'
$backupPath = Join-Path -Path $PSScriptRoot -ChildPath 'autorun-backup.json'

if (-not (Test-Path -Path $backupPath)) {
    throw "Arquivo de backup '$backupPath' nao encontrado. Execute Set-CmdAutorun.ps1 antes de desfazer, ou restaure manualmente."
}

$backup = Get-Content -Path $backupPath -Raw | ConvertFrom-Json

if ($backup.ValueExisted) {
    if (-not (Test-Path -Path $keyPath)) {
        New-Item -Path $keyPath -Force | Out-Null
    }
    New-ItemProperty -Path $keyPath -Name $valueName -Value $backup.PreviousValue -PropertyType String -Force | Out-Null
    Write-Host "Valor anterior de '$valueName' restaurado: $($backup.PreviousValue)"
}
elseif ($backup.KeyExisted) {
    if (Test-Path -Path $keyPath) {
        Remove-ItemProperty -Path $keyPath -Name $valueName -ErrorAction SilentlyContinue
    }
    Write-Host "Entrada '$valueName' removida (a chave nao possuia essa entrada antes)."
}
else {
    if (Test-Path -Path $keyPath) {
        Remove-Item -Path $keyPath -Force -Recurse
    }
    Write-Host "Chave '$keyPath' removida (nao existia antes da alteracao)."
}

Remove-Item -Path $backupPath -Force
Write-Host "AutoRun restaurado ao estado original."
