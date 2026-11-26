[CmdletBinding()]
param(
    [ValidateRange(1, 30)]
    [int]$DaysBack = 7,

    [string]$OutputDirectory = (Join-Path $PSScriptRoot "..\evidence\collected")
)

$ErrorActionPreference = "Stop"

$requiredModules = @(
    "Microsoft.Graph.Authentication",
    "Microsoft.Graph.Identity.SignIns"
)

foreach ($moduleName in $requiredModules) {
    if (-not (Get-Module -ListAvailable -Name $moduleName)) {
        throw "Modulo ausente: $moduleName. Instale os modulos listados no README."
    }
}

Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Identity.SignIns

New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$scopes = @("AuditLog.Read.All", "Policy.Read.All")
Connect-MgGraph -Scopes $scopes -NoWelcome

try {
    $startTime = (Get-Date).ToUniversalTime().AddDays(-$DaysBack)
    $filter = "createdDateTime ge $($startTime.ToString('yyyy-MM-ddTHH:mm:ssZ'))"
    $timestamp = (Get-Date).ToUniversalTime().ToString("yyyyMMddTHHmmssZ")

    $signIns = Get-MgAuditLogSignIn -Filter $filter -All
    $signInRows = foreach ($signIn in $signIns) {
        [pscustomobject]@{
            CreatedDateTime          = $signIn.CreatedDateTime
            Application              = $signIn.AppDisplayName
            ClientApp                = $signIn.ClientAppUsed
            IsInteractive            = $signIn.IsInteractive
            Status                   = $signIn.Status.ErrorCode
            FailureReason            = $signIn.Status.FailureReason
            AuthenticationRequirement = $signIn.AuthenticationRequirement
            ConditionalAccessStatus  = $signIn.ConditionalAccessStatus
            RiskLevelDuringSignIn    = $signIn.RiskLevelDuringSignIn
        }
    }

    $policies = Get-MgIdentityConditionalAccessPolicy -All
    $policyRows = foreach ($policy in $policies) {
        [pscustomobject]@{
            DisplayName    = $policy.DisplayName
            State          = $policy.State
            Conditions     = ($policy.Conditions | ConvertTo-Json -Depth 20 -Compress)
            GrantControls  = ($policy.GrantControls | ConvertTo-Json -Depth 20 -Compress)
            SessionControls = ($policy.SessionControls | ConvertTo-Json -Depth 20 -Compress)
        }
    }

    $signInPath = Join-Path $OutputDirectory "sign-ins-$timestamp.csv"
    $policyPath = Join-Path $OutputDirectory "conditional-access-$timestamp.csv"

    $signInRows | Export-Csv -NoTypeInformation -Encoding utf8 -Path $signInPath
    $policyRows | Export-Csv -NoTypeInformation -Encoding utf8 -Path $policyPath

    Write-Host "Sign-ins exportados: $(@($signInRows).Count)"
    Write-Host "Politicas exportadas: $(@($policyRows).Count)"
    Write-Host "Arquivos salvos em: $((Resolve-Path $OutputDirectory).Path)"
}
finally {
    Disconnect-MgGraph | Out-Null
}
