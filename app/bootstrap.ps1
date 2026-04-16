$appRoot = $PSScriptRoot

$coreFiles = @(
    'core\logging.ps1'
    'core\filesystem.ps1'
    'core\dependencies.ps1'
    'core\state.ps1'
    'core\window.ps1'
    'core\terminal.ps1'
    'core\browser.ps1'
    'core\actions.ps1'
    'core\modules.ps1'
    'core\menus.ps1'
    'core\navigation.ps1'
    'core\renderer.ps1'
    'core\app.ps1'
)

foreach ($relativePath in $coreFiles) {
    . (Join-Path $appRoot $relativePath)
}
