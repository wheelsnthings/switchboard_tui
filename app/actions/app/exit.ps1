function Invoke-AppExit {
    param($Context)

    $script:AppState.Running = $false
}
