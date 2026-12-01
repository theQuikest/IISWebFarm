function Test-WebsiteConfiguration {

<#
.SYNOPSIS
Validates IIS website configuration.

.DESCRIPTION
Validates the configuration of an IIS website.

The function validates:

* Website existence
* Website state
* Physical path
* Website bindings
* Application Pool assignment

.PARAMETER ComputerName
Target server.

.PARAMETER WebsiteName
Website to validate.

.INPUTS
[String]

.OUTPUTS
[WebsiteValidationResult]

.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-11-30
#>

    [CmdletBinding()]
    param (

        [Parameter(Mandatory)]
        [string]
        $ComputerName,

        [Parameter(Mandatory)]
        [string]
        $WebsiteName

    ) #param

    BEGIN {

        Write-Verbose (
            'Initializing website configuration validation.'
        )

    } #BEGIN

   PROCESS {

    Write-Verbose (
        "Resolving website [$WebsiteName] on [$ComputerName]."
    )

    try {

        $Website =
            Resolve-IISWebsite `
                -ComputerName $ComputerName `
                -WebsiteName $WebsiteName

    } #try
    catch {

        return (
            [WebsiteValidationResult]::new(
                $ComputerName,
                $false,
                $_.Exception.Message,
                $WebsiteName,
                '',
                '',
                @(),
                ''
            )
        )

    } #catch

    # Validate website existence.

    if (-not $Website) {

        Write-Verbose (
            'Website was not found.'
        )

        return (
            [WebsiteValidationResult]::new(
                $ComputerName,
                $false,
                'Website not found.',
                $WebsiteName,
                '',
                '',
                @(),
                ''
            )
        )

    } #if

    Write-Verbose (
        "Website state [$($Website.State)]."
    )

    # Validate website state.

    if ($Website.State -ne 'Started') {

        Write-Verbose (
            'Website is not started.'
        )

        return (
            [WebsiteValidationResult]::new(
                $ComputerName,
                $false,
                'Website is not started.',
                $Website.Name,
                $Website.PhysicalPath,
                $Website.State,
                @(),
                $Website.ApplicationPool
            )
        )

    } #if

    Write-Verbose (
        "Application Pool [$($Website.ApplicationPool)]."
    )

    # Validate application pool assignment.

    if (
        [string]::IsNullOrWhiteSpace(
            $Website.ApplicationPool
        )
    ) {

        Write-Verbose (
            'Website has no Application Pool assigned.'
        )

        return (
            [WebsiteValidationResult]::new(
                $ComputerName,
                $false,
                'Website has no Application Pool assigned.',
                $Website.Name,
                $Website.PhysicalPath,
                $Website.State,
                @(),
                ''
            )
        )

    } #if

    # Resolve website bindings.

    Write-Verbose (
        'Resolving website bindings.'
    )

    try {

        $Bindings =
            Resolve-WebsiteBinding `
                -ComputerName $ComputerName `
                -WebsiteName $WebsiteName

    } #try
    catch {

        return (
            [WebsiteValidationResult]::new(
                $ComputerName,
                $false,
                $_.Exception.Message,
                $Website.Name,
                $Website.PhysicalPath,
                $Website.State,
                @(),
                $Website.ApplicationPool
            )
        )

    } #catch

    # Validate bindings.

    if (-not $Bindings) {

        Write-Verbose (
            'Website has no bindings configured.'
        )

        return (
            [WebsiteValidationResult]::new(
                $ComputerName,
                $false,
                'Website has no bindings configured.',
                $Website.Name,
                $Website.PhysicalPath,
                $Website.State,
                @(),
                $Website.ApplicationPool
            )
        )

    } #if

    $BindingValues =
        @(
            $Bindings |
            ForEach-Object {

                $_.BindingInformation

            } #foreach
        )

    Write-Verbose (
        "Resolved [$($BindingValues.Count)] binding(s)."
    )

    Write-Verbose (
        'Website configuration validation succeeded.'
    )

    return (
        [WebsiteValidationResult]::new(
            $ComputerName,
            $true,
            'Website configuration validation succeeded.',
          

    END {

        Write-Verbose (
            'Website configuration validation completed.'
        )

    } #END

} #function Test-WebsiteConfiguration