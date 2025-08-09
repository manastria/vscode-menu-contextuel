<#
.SYNOPSIS
    (Version 4 - Finale) Ajoute ou supprime les entrées "Ouvrir avec Code".
    Utilise -LiteralPath pour une exécution instantanée sans délai.

.DESCRIPTION
    Ce script utilise le paramètre -LiteralPath pour les chemins de registre contenant des
    caractères spéciaux (*), afin d'éviter la recherche par joker et le délai qui en résulte.

.PARAMETER Action
    Spécifie l'action à effectuer. 'Ajouter' ou 'Supprimer'.
#>

[CmdletBinding()]
param(
    [ValidateSet('Ajouter', 'Supprimer')]
    [string]$Action = 'Ajouter'
)

#region Configuration
Write-Host "--- Configuration ---"
# Recherche de l'exécutable de VS Code
$vsCodePaths = @(
    "$env:LOCALAPPDATA\Programs\Microsoft VS Code\Code.exe",
    "$env:ProgramFiles\Microsoft VS Code\Code.exe",
    "$env:USERPROFILE\AppData\Local\Programs\Microsoft VS Code\Code.exe"
)

$vsCodeExecutable = $null
foreach ($path in $vsCodePaths) {
    if (Test-Path $path) {
        $vsCodeExecutable = $path
        Write-Host "✅ VS Code trouvé : $vsCodeExecutable" -ForegroundColor Green
        break
    }
}

if (-not $vsCodeExecutable) {
    Write-Error "❌ Impossible de trouver 'Code.exe'. Veuillez vérifier les chemins dans la variable `$vsCodePaths."
    exit 1
}

$menuText = "Ouvrir avec Code"
$vsCodeIcon = "$vsCodeExecutable,0"
#endregion

# --- Exécution de l'action ---
if ($Action -eq 'Ajouter') {
    Write-Host "`n🚀 Ajout des entrées du menu contextuel..." -ForegroundColor Cyan

    try {
        # --- 1. Pour tous les FICHIERS (*) ---
        Write-Host "  - Traitement de l'entrée pour les fichiers..."
        $literalKeyPath = "Registry::HKEY_CURRENT_USER\Software\Classes\*\shell\VSCode"
        # CORRECTION : Utilisation de -LiteralPath pour ne pas interpréter le '*'
        if (-not (Test-Path -LiteralPath $literalKeyPath)) {
            New-Item -LiteralPath $literalKeyPath -Force | Out-Null
        }
        Set-ItemProperty -LiteralPath $literalKeyPath -Name "(Default)" -Value $menuText | Out-Null
        Set-ItemProperty -LiteralPath $literalKeyPath -Name "Icon" -Value $vsCodeIcon | Out-Null
        
        $literalCommandPath = "$literalKeyPath\command"
        if (-not (Test-Path -LiteralPath $literalCommandPath)) {
            New-Item -LiteralPath $literalCommandPath -Force | Out-Null
        }
        Set-ItemProperty -LiteralPath $literalCommandPath -Name "(Default)" -Value "`"$vsCodeExecutable`" `"%1`"" | Out-Null
        Write-Host "    ... OK" -ForegroundColor Green

        # --- 2. Pour les DOSSIERS (pas de caractères spéciaux, -Path est OK) ---
        Write-Host "  - Traitement de l'entrée pour les dossiers..."
        $keyPath = "Registry::HKEY_CURRENT_USER\Software\Classes\Directory\shell\VSCode"
        if (-not (Test-Path $keyPath)) {
            New-Item -Path $keyPath -Force | Out-Null
        }
        Set-ItemProperty -Path $keyPath -Name "(Default)" -Value $menuText | Out-Null
        Set-ItemProperty -Path $keyPath -Name "Icon" -Value $vsCodeIcon | Out-Null
        $commandPath = "$keyPath\command"
        if (-not (Test-Path $commandPath)) {
            New-Item -Path $commandPath -Force | Out-Null
        }
        Set-ItemProperty -Path $commandPath -Name "(Default)" -Value "`"$vsCodeExecutable`" `"%1`"" | Out-Null
        Write-Host "    ... OK" -ForegroundColor Green

        # --- 3. Pour le FOND DE DOSSIER (pas de caractères spéciaux, -Path est OK) ---
        Write-Host "  - Traitement de l'entrée pour le fond de dossier..."
        $keyPath = "Registry::HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\VSCode"
        if (-not (Test-Path $keyPath)) {
            New-Item -Path $keyPath -Force | Out-Null
        }
        Set-ItemProperty -Path $keyPath -Name "(Default)" -Value $menuText | Out-Null
        Set-ItemProperty -Path $keyPath -Name "Icon" -Value $vsCodeIcon | Out-Null
        $commandPath = "$keyPath\command"
        if (-not (Test-Path $commandPath)) {
            New-Item -Path $commandPath -Force | Out-Null
        }
        Set-ItemProperty -Path $commandPath -Name "(Default)" -Value "`"$vsCodeExecutable`" `"%V`"" | Out-Null
        Write-Host "    ... OK" -ForegroundColor Green

        Write-Host "`n✅ Opération terminée avec succès !" -ForegroundColor Green
    }
    catch {
        Write-Error "❌ Une erreur critique est survenue : $_"
    }

}
elseif ($Action -eq 'Supprimer') {
    Write-Host "`n🗑️ Suppression des entrées du menu contextuel..." -ForegroundColor Cyan

    # CORRECTION : On utilise aussi -LiteralPath pour la suppression de la clé contenant '*'
    $literalPathToRemove = "Registry::HKEY_CURRENT_USER\Software\Classes\*\shell\VSCode"
    Write-Host "  - Vérification de la clé : $literalPathToRemove"
    if (Test-Path -LiteralPath $literalPathToRemove) {
        Remove-Item -LiteralPath $literalPathToRemove -Recurse -Force
        Write-Host "    ... Supprimée" -ForegroundColor Green
    } else {
        Write-Host "    ... N'existe pas, ignorée" -ForegroundColor Yellow
    }

    $otherPathsToRemove = @(
        "Registry::HKEY_CURRENT_USER\Software\Classes\Directory\shell\VSCode",
        "Registry::HKEY_CURRENT_USER\Software\Classes\Directory\Background\shell\VSCode"
    )
    foreach ($keyPath in $otherPathsToRemove) {
        Write-Host "  - Vérification de la clé : $keyPath"
        if (Test-Path $keyPath) {
            Remove-Item -Path $keyPath -Recurse -Force
            Write-Host "    ... Supprimée" -ForegroundColor Green
        } else {
            Write-Host "    ... N'existe pas, ignorée" -ForegroundColor Yellow
        }
    }
    Write-Host "`n✅ Suppression terminée avec succès !" -ForegroundColor Green
}
