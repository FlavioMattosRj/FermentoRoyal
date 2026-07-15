#Requires -Version 7.0
<#
    Lista o conteudo da entrada AutoRun do CMD (Command Processor)
    no registry do usuario atual (HKCU), caso exista.
#>

$ErrorActionPreference = 'Stop'

$keyPath = 'HKCU:\Software\Microsoft\Command Processor'
$valueName = 'AutoRun'

if (Test-Path -Path $keyPath) {
    $item = Get-ItemProperty -Path $keyPath -Name $valueName -ErrorAction SilentlyContinue
    if ($null -ne $item -and $item.PSObject.Properties.Name -contains $valueName) {
        Write-Host "Chave: $keyPath"
        Write-Host "Valor ($valueName): $($item.$valueName)"
    }
    else {
        Write-Host "A chave '$keyPath' existe, mas nao possui a entrada '$valueName'."
    }
}
else {
    Write-Host "A chave '$keyPath' nao existe no registry do usuario."
}
