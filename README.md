# Gestion du menu contextuel "Ouvrir avec Code"

Ce dossier contient un script PowerShell conçu pour ajouter ou supprimer facilement l'option **"Ouvrir avec Code"** du menu contextuel de l'Explorateur Windows.

Il permet d'ouvrir n'importe quel fichier, dossier, ou même de lancer VS Code à la racine d'un dossier en cours de visualisation d'un simple clic droit.

## Objectif du script

Le but de ce script est de restaurer une fonctionnalité parfois perdue lors des mises à jour de Visual Studio Code. Il modifie le registre Windows pour l'**utilisateur actuel uniquement**, ce qui présente deux avantages majeurs :

1. **Aucun droit administrateur n'est requis.**
2. Les modifications n'affectent que votre session, pas celles des autres utilisateurs de la machine.

-----

## Utilisation

### Prérequis

* **Windows 10** ou **Windows 11**.
* **Visual Studio Code** doit être installé.
* **PowerShell** (installé par défaut sur Windows).

### Instructions

Vous pouvez exécuter le script depuis n'importe quel terminal PowerShell.

1. **Ouvrez un terminal PowerShell normal.**

      * Appuyez sur la touche `Windows`, tapez `PowerShell`, puis cliquez sur "Windows PowerShell".
      * *Il n'est pas nécessaire de l'exécuter en tant qu'administrateur.*

2. **Naviguez jusqu'au dossier du script.**

      * Utilisez la commande `cd` (Change Directory). Par exemple, si le script est sur votre Bureau :

        ```powershell
        cd $env:USERPROFILE\Desktop
        ```

3. **Autorisez l'exécution du script (pour la session actuelle).**

      * Par sécurité, PowerShell bloque l'exécution des scripts locaux. Exécutez la commande suivante pour lever cette restriction temporairement :

        ```powershell
        Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
        ```

4. **Exécutez le script avec l'action souhaitée.**

      * **Pour AJOUTER le menu contextuel :**

        ```powershell
        .\vscode-context-menu.ps1 -Action Ajouter
        ```

        *(Si vous ne mettez pas de paramètre, `-Action Ajouter` est l'option par défaut.)*

      * **Pour SUPPRIMER le menu contextuel :**

        ```powershell
        .\vscode-context-menu.ps1 -Action Supprimer
        ```

Les modifications sont **instantanées** ! Vous pouvez immédiatement faire un clic droit sur un fichier ou un dossier pour vérifier.
