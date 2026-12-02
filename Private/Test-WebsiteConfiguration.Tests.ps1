<#
.SYNOPSIS
Pester tests for Test-WebsiteConfiguration.
.DESCRIPTION
Validates website configuration validation.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

Describe 'Test-WebsiteConfiguration' {
    # Load required classes and function.
    BeforeAll {
        $ModuleRoot =
            Split-Path `
                -Parent `
                $PSScriptRoot

        . "$ModuleRoot\Classes\BaseResult.ps1"
        . "$ModuleRoot\Classes\ValidationResult.ps1"
        . "$ModuleRoot\Classes\WebsiteValidationResult.ps1"

        . "$ModuleRoot\Classes\IISWebsite.ps1"
        . "$ModuleRoot\Classes\IISWebsiteBinding.ps1"

        . "$ModuleRoot\Private\Test-WebsiteConfiguration.ps1"
    } #BeforeAll

    # Suppress verbose output.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Validate successful configuration.
    Context 'Valid website configuration' {
        It 'Returns success' {
            $Website = [IISWebsite]::new()

            $Website.ComputerName = 'WEB01'

            $Website.WebsiteName = 'Portal'

            $Website.State = 'Started'

            $Website.PhysicalPath = 'C:\Portal'

            $Website.ApplicationPool = 'PortalPool'

            $Binding = [IISWebsiteBinding]::new()

            $Binding.BindingInformation = '*:443:portal.contoso.com'

            $Website.Bindings =
                @(
                    $Binding
                )

            $Result = $Website | Test-WebsiteConfiguration

            $Result | Should BeOfType WebsiteValidationResult

            $Result.Success | Should Be $true
        }
    } #Context

    # Validate stopped website.
    Context 'Stopped website' {
        It 'Returns failure' {
            $Website = [IISWebsite]::new()

            $Website.ComputerName = 'WEB01'

            $Website.WebsiteName = 'Portal'

            $Website.State = 'Stopped'

            $Website.ApplicationPool = 'PortalPool'

            $Result =
                $Website |
                Test-WebsiteConfiguration

            $Result.Success | Should Be $false
        }
    } #Context

    # Validate missing application pool.
    Context 'Missing application pool' {
        It 'Returns failure' {
            $Website = [IISWebsite]::new()

            $Website.ComputerName = 'WEB01'

            $Website.WebsiteName = 'Portal'

            $Website.State = 'Started'

            $Website.ApplicationPool = ''

            $Result =
                $Website |
                Test-WebsiteConfiguration

            $Result.Success | Should Be $false
        }
    } #Context

    # Validate missing bindings.
    Context 'Missing bindings' {
        It 'Returns failure' {
            $Website = [IISWebsite]::new()

            $Website.ComputerName = 'WEB01'

            $Website.WebsiteName = 'Portal'

            $Website.State = 'Started'

            $Website.ApplicationPool = 'PortalPool'

            $Website.Bindings = 
                @()

            $Result =
                $Website |
                Test-WebsiteConfiguration

            $Result.Success | Should Be $false
        }
    } #Context

    # Validate pipeline support.
    Context 'Pipeline support' {
        It 'Processes multiple websites' {
            $Website1 = [IISWebsite]::new()

            $Website1.WebsiteName = 'Portal'

            $Website1.State = 'Started'

            $Website1.ApplicationPool = 'PortalPool'

            $Website1.Bindings =
                @(
                    [IISWebsiteBinding]::new()
                )

            $Website2 = [IISWebsite]::new()

            $Website2.WebsiteName = 'API'

            $Website2.State = 'Started'

            $Website2.ApplicationPool =
            'ApiPool'

            $Website2.Bindings =
                @(
                    [IISWebsiteBinding]::new()
                )

            $Results =
                @(
                    $Website1
                    $Website2
                ) |
                Test-WebsiteConfiguration

            $Results.Count | Should Be 2
        }
    } #Context
} #Describe