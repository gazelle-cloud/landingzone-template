$Location = $env:Location
$DenySettingsMode = $env:DenySettingsMode
$ActionOnUnmanage = $env:ActionOnUnmanage
$environment = $env:environment
$GitHubOrganizationName = $env:GitHubOrganizationName
$GitHubRepositoryName = $env:GitHubRepositoryName
$DenySettingsApplyToChildScopes = [bool]::Parse($env:DenySettingsApplyToChildScopes)


$deploymentStackParameters = @{
    DenySettingsMode               = $DenySettingsMode
    Location                       = $Location
    ActionOnUnmanage               = $ActionOnUnmanage
    DenySettingsApplyToChildScopes = $DenySettingsApplyToChildScopes
    Verbose                        = $true
    Force                          = $true
}

function New-LandingZoneDeployment {
    param (
        [Parameter(Mandatory = $true)]
        [hashtable]$dynamicValues,

        [ValidateSet("stack", "classic")]
        [string]$DeploymentType = "stack"
    )

    if ($DeploymentType -eq "stack") {
        $Parameters = $deploymentStackParameters + $dynamicValues
        $deployment = Deploy-LandingZoneStack  $Parameters
    }
    elseif ($DeploymentType -eq "classic") {
        $deployment = Deploy-LandingZone $dynamicValues
    }
    else {
        throw "Invalid DeploymentType specified. Use 'stack' or 'classic'."
    }

    Set-GitHubEnvironmentVariables $deployment.outputs.GitHubEnvironmentVariables
    Set-GitHubRepositoryVariables $deployment.outputs.GitHubRepositoryVariables
    Set-GitHubActionsVariables $deployment.outputs.GitHubActionsVariables
}


function Deploy-LandingZoneStack {
    param (
        [Parameter(Mandatory = $true)]
        $Parameters
    )
    $StackDeployment = New-AzSubscriptionDeploymentStack @Parameters
    $StackDeployment | ConvertTo-Json | ConvertFrom-Json
}

function Deploy-LandingZone {
    param (
        [Parameter(Mandatory = $true)]
        $dynamicValues
    )
    $ClassicDeployment = New-AzSubscriptionDeployment @dynamicValues
    $ClassicDeployment | ConvertTo-Json | ConvertFrom-Json
}

function Set-GitHubActionsVariables {
    param (
        $ActionsVariables
    )
    Write-Output "GitHub Actions environment variables:"
    foreach ($item in $ActionsVariables.Value.PSObject.Properties) {
        Write-Output "-------------------------"
        Write-Output "$($item.Name)=$($item.Value)"
        "$($item.Name)=$($item.Value)" >> $env:GITHUB_ENV
    }
}

function Set-GitHubRepositoryVariables {
    param (
        $RepositoryVariables
    )
    Write-Output "GitHub repository variables:"
    foreach ($item in $RepositoryVariables.Value.PSObject.Properties) {
        Write-Output "$($item.Name):$($item.Value)"
        gh variable set "$($item.Name)" `
            --body "$($item.Value)" `
            --repo $GitHubOrganizationName/$GitHubRepositoryName
    }
}

function Set-GitHubEnvironmentVariables {
    param (
        $EnvironmentVariables
    )
    Write-Output "GitHub repository environment variables:"
    foreach ($item in $EnvironmentVariables.Value.PSObject.Properties) {
        Write-Output "$($item.Name):$($item.Value)"
        gh variable set "$($item.Name)" `
            --body "$($item.Value)" `
            --env $Environment `
            --repo $GitHubOrganizationName/$GitHubRepositoryName
    }
}