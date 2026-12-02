<#
.SYNOPSIS
Pester tests for Resolve-IISWebsite.
.DESCRIPTION
Validates IIS website discovery.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

Describe 'Resolve-IISWebsite' {
    # Load required classes and function.
    BeforeAll {
        $ModuleRoot =
            Split-Path `
                -Parent `
                $PSScriptRoot

        . "$ModuleRoot\Classes\IISWebsite.ps1"

        . "$ModuleRoot\Private\Resolve-IISWebsite.ps1"
    } #BeforeAll

    # Suppress verbose output.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Validate website discovery.
    Context 'Valid website' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    WebsiteName = 'Portal'

                    Id = 1

                    State = 'Started'

                    PhysicalPath = 'C:\Portal'

                    ApplicationPool = 'PortalPool'
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Returns IISWebsite' {
            $Result = Resolve-IISWebsite

            $Result | Should BeOfType IISWebsite
        }

        It 'Maps ComputerName' {
            $Result = Resolve-IISWebsite

            $Result.ComputerName | Should Be 'WEB01'
        }

        It 'Maps WebsiteName' {
            $Result = Resolve-IISWebsite

            $Result.WebsiteName | Should Be 'Portal'
        }

        It 'Maps Id' {
            $Result = Resolve-IISWebsite

            $Result.Id | Should Be 1
        }

        It 'Maps State' {
            $Result = Resolve-IISWebsite

            $Result.State | Should Be 'Started'
        }

        It 'Maps PhysicalPath' {
            $Result = Resolve-IISWebsite

            $Result.PhysicalPath | Should Be 'C:\Portal'
        }

        It 'Maps ApplicationPool' {
            $Result = Resolve-IISWebsite

            $Result.ApplicationPool | Should Be 'PortalPool'
        }

        It 'Initializes Bindings' {
            $Result = Resolve-IISWebsite

            $Result.Bindings | Should Not BeNullOrEmpty
        }
    } #Context

    # Validate binding initialization.
    Context 'Binding initialization' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    WebsiteName = 'Portal'

                    Id = 1

                    State = 'Started'

                    PhysicalPath = 'C:\Portal'

                    ApplicationPool = 'PortalPool'
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Initializes empty binding collection' {
            $Result = Resolve-IISWebsite

            $Result.Bindings.Count | Should Be 0
        }
    } #Context

    # Validate remote invocation.
    Context 'Remote discovery' {
        BeforeEach {
            Mock Invoke-Command { @() }
        } #BeforeEach

        It 'Invokes remote command once' {
            $null = Resolve-IISWebsite

            Assert-MockCalled `
                Invoke-Command `
                -Times 1 `
                -Exactly
        }
    } #Context
} #Describe 