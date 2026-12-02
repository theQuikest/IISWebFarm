<#
.SYNOPSIS
Pester tests for Resolve-IISApplicationPool.
.DESCRIPTION
Validates IIS application pool discovery.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

Describe 'Resolve-IISApplicationPool' {
    # Load required classes and function.
    BeforeAll {
        $ModuleRoot =
            Split-Path `
                -Parent `
                $PSScriptRoot

        . "$ModuleRoot\Classes\IISApplicationPool.ps1"

        . "$ModuleRoot\Private\Resolve-IISApplicationPool.ps1"
    } #BeforeAll

    # Suppress verbose output.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Validate application pool discovery.
    Context 'Valid application pool' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{

                    ComputerName = 'WEB01'

                    ApplicationPoolName = 'PortalPool'

                    State = 'Started'

                    ManagedRuntimeVersion = 'v4.0'

                    ManagedPipelineMode = 'Integrated'

                    StartMode = 'OnDemand'

                    AutoStart = $true
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Returns IISApplicationPool' {
            $Result = Resolve-IISApplicationPool

            $Result | Should BeOfType IISApplicationPool
        }

        It 'Maps ApplicationPoolName' {
            $Result = Resolve-IISApplicationPool

            $Result.ApplicationPoolName | Should Be 'PortalPool'
        }

        It 'Maps State' {
            $Result = Resolve-IISApplicationPool

            $Result.State | Should Be 'Started'
        }

        It 'Maps ManagedRuntimeVersion' {
            $Result = Resolve-IISApplicationPool

            $Result.ManagedRuntimeVersion | Should Be 'v4.0'
        }

        It 'Maps ManagedPipelineMode' {
            $Result = Resolve-IISApplicationPool

            $Result.ManagedPipelineMode | Should Be 'Integrated'
        }

        It 'Maps StartMode' {
            $Result = Resolve-IISApplicationPool

            $Result.StartMode | Should Be 'OnDemand'
        }

        It 'Maps AutoStart' {
            $Result = Resolve-IISApplicationPool

            $Result.AutoStart | Should Be $true
        }
    } #Context

    # Validate runtime normalization.
    Context 'No managed code application pool' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    ApplicationPoolName = 'PortalPool'

                    State = 'Started'

                    ManagedRuntimeVersion = ''

                    ManagedPipelineMode = 'Integrated'

                    StartMode = 'OnDemand'

                    AutoStart = $true
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Converts empty runtime to No Managed Code' {
            $Result = Resolve-IISApplicationPool

            $Result.ManagedRuntimeVersion | Should Be 'No Managed Code'
        }
    } #Context

    # Validate remote invocation.
    Context 'Remote discovery' {
        BeforeEach {
            Mock Invoke-Command { @() }
        } #BeforeEach

        It 'Invokes remote command once' {
            $null = Resolve-IISApplicationPool

            Assert-MockCalled `
                Invoke-Command `
                -Times 1 `
                -Exactly
        }
    } #Context
} #Describe