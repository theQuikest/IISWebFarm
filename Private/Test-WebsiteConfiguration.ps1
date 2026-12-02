function Test-WebsiteConfiguration {
<#
.SYNOPSIS
Validates IIS website configuration.
.DESCRIPTION
Validates a discovered IIS website configuration.

The function validates:

* Website state
* Application Pool assignment
* Website bindings
.PARAMETER Website
Discovered IIS website.
.INPUTS
[IISWebsite]
.OUTPUTS
[WebsiteValidationResult]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

    [CmdletBinding()]
    param (
        [Parameter(
            Mandatory,
            ValueFromPipeline,
            ValueFromPipelineByPropertyName
        )]
        [IISWebsite]
        $Website
    ) #param

    BEGIN {
        Write-Verbose ('Initializing website configuration validation.')
    } #BEGIN

    PROCESS {
        Write-Verbose ("Testing website [$($Website.WebsiteName)].")

        Write-Verbose ("Website state [$($Website.State)].")

        # Validate website state.
        if ($Website.State -ne 'Started') {
            Write-Verbose ('Website is not started.')

            return (
                [WebsiteValidationResult]::new(
                    $Website.ComputerName,
                    $false,
                    'Website is not started.',
                    $Website.WebsiteName,
                    $Website.PhysicalPath,
                    $Website.State,
                    [IISWebsiteBinding[]]@(),
                    $Website.ApplicationPool
                )
            )
        } #if

        Write-Verbose ("Application Pool [$($Website.ApplicationPool)].")

        # Validate Application Pool assignment.
        if (
            [string]::IsNullOrWhiteSpace(
                $Website.ApplicationPool
            )
        ) {
            Write-Verbose ('Website has no Application Pool assigned.')

            return (
                [WebsiteValidationResult]::new(
                    $Website.ComputerName,
                    $false,
                    'Website has no Application Pool assigned.',
                    $Website.WebsiteName,
                    $Website.PhysicalPath,
                    $Website.State,
                    [IISWebsiteBinding[]]@(),
                    ''
                )
            )
        } #if

        Write-Verbose ("Website contains [$($Website.Bindings.Count)] binding(s).")

        # Validate bindings.
        if (
            $null -eq $Website.Bindings -or
            $Website.Bindings.Count -eq 0
        ) {
            Write-Verbose ('Website has no bindings configured.')

            return (
                [WebsiteValidationResult]::new(
                    $Website.ComputerName,
                    $false,
                    'Website has no bindings configured.',
                    $Website.WebsiteName,
                    $Website.PhysicalPath,
                    $Website.State,
                    [IISWebsiteBinding[]]@(),
                    $Website.ApplicationPool
                )
            )
        } #if

        Write-Verbose ('Website configuration validation succeeded.')

        return (
            [WebsiteValidationResult]::new(
                $Website.ComputerName,

                $true,

                'Website configuration validation succeeded.',

                $Website.WebsiteName,

                $Website.PhysicalPath,

                $Website.State,

                $Website.Bindings,

                $Website.ApplicationPool
            )
        )
    } #PROCESS

    END {
        Write-Verbose ('Website configuration validation completed.')
    } #END
} #function Test-WebsiteConfiguration