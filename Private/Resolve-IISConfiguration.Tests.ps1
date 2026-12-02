<#
.SYNOPSIS
Pester tests for Resolve-IISConfiguration.
.DESCRIPTION
Validates IIS configuration aggregation.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

Describe 'Resolve-IISConfiguration' {
    # Load required classes and function.
    BeforeAll {
        $ModuleRoot =
            Split-Path `
                -Parent `
                $PSScriptRoot

        . "$ModuleRoot\Classes\IISWebsite.ps1"
        . "$ModuleRoot\Classes\IISWebsiteBinding.ps1"
        . "$ModuleRoot\Classes\IISApplicationPool.ps1"
        . "$ModuleRoot\Classes\IISConfiguration.ps1"

        . "$ModuleRoot\Private\Resolve-IISConfiguration.ps1"
    } #BeforeAll

    # Suppress verbose output.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Validate IIS configuration aggregation.
    Context 'Valid IIS configuration' {
        BeforeEach {
            Mock Resolve-IISWebsite {
                $Website =
                    [IISWebsite]::new()

                $Website.ComputerName =
                    'WEB01'

                $Website.WebsiteName =
                    'Portal'

                $Website.Id =
                    1

                $Website.State =
                    'Started'

                $Website.PhysicalPath =
                    'C:\Portal'

                $Website.ApplicationPool =
                    'PortalPool'

                $Website
            }

            Mock Resolve-IISWebsiteBinding {
                $Binding =
                    [IISWebsiteBinding]::new()

                $Binding.ComputerName =
                    'WEB01'

                $Binding.WebsiteName =
                    'Portal'

                $Binding.BindingInformation =
                    '*:443:portal.contoso.com'

                $Binding
            }

            Mock Resolve-IISApplicationPool {
                $Pool =
                    [IISApplicationPool]::new()

                $Pool.ComputerName =
                    'WEB01'

                $Pool.ApplicationPoolName =
                    'PortalPool'

                $Pool.State =
                    'Started'

                $Pool
            }
        } #BeforeEach

        It 'Returns IISConfiguration' {
            $Result =
                Resolve-IISConfiguration

            $Result |
            Should BeOfType IISConfiguration
        }

        It 'Contains websites' {
            $Result =
                Resolve-IISConfiguration

            $Result.Websites.Count |
            Should Be 1
        }

        It 'Contains bindings' {
            $Result =
                Resolve-IISConfiguration

            $Result.Bindings.Count |
            Should Be 1
        }

        It 'Contains application pools' {
            $Result =
                Resolve-IISConfiguration

            $Result.ApplicationPools.Count |
            Should Be 1
        }

        It 'Associates bindings with websites' {
            $Result =
                Resolve-IISConfiguration

            $Result.Websites[0].Bindings.Count |
            Should Be 1
        }
    } #Context

    # Verify resolver invocation.
    Context 'Resolver invocation' {
        BeforeEach {
            Mock Resolve-IISWebsite {
                @()
                      @()
            }

            Mock Resolve-IISApplicationPool {
                @()
            }
        } #BeforeEach

        It 'Calls Resolve-IISWebsite once' {
            $null =
                Resolve-IISConfiguration

            Assert-MockCalled `
                Resolve-IISWebsite `
                -Times 1 `
                -Exactly
        }

        It 'Calls Resolve-IISWebsiteBinding once' {
            $null =
                Resolve-IISConfiguration

            Assert-MockCalled `
                Resolve-IISWebsiteBinding `
                -Times 1 `
                -Exactly
        }

        It 'Calls Resolve-IISApplicationPool once' {
            $null =
                Resolve-IISConfiguration

            Assert-MockCalled `
                Resolve-IISApplicationPool `
                -Times 1 `
                -Exactly
        }
    } #Context
} #Describe