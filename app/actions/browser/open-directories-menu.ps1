function Invoke-BrowserOpenDirectoriesMenu {
    param($Context)

    Open-Menu -Menu (Get-DirectoriesMenu)
}
