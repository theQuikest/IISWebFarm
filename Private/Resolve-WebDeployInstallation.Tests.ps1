<#
.SYNOPSIS
Pester tests for Resolve-WebDeployInstallation.
.DESCRIPTION
Validates Web Deploy installation discovery.
.NOTES
Author      : theQuikest
Version     : 1.1.0.0
Last Updated: 2026-12-02
#>

Describe 'Resolve-WebDeployInstallation' {
    # Load function.
    BeforeAll {
        $ModuleRoot =
            Split-Path `
                -Parent `
                $PSScriptRoot

        . "$ModuleRoot\Private\Resolve-WebDeployInstallation.ps1"
    } #BeforeAll

    # Validate Web Deploy discovery.
    Context 'Valid Web Deploy installation' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    Installed = $true

                    Version = '3.6'

                    InstallPath = 'C:\Program Files\IIS\Microsoft Web Deploy V3'

                    ExecutablePath = 'C:\Program Files\IIS\Microsoft Web Deploy V3\msdeploy.exe'

                    ExecutableExists = $true
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Returns an object' {
            $Result = Resolve-WebDeployInstallation

            $Result | Should Not BeNullOrEmpty
        }

        It 'Maps ComputerName' {
            $Result = Resolve-WebDeployInstallation

            $Result.ComputerName | Should Be 'WEB01'
        }

        It 'Maps Installed' {
            $Result = Resolve-WebDeployInstallation

            $Result.Installed | Should Be $true
        }

        It 'Maps Version' {
            $Result = Resolve-WebDeployInstallation

            $Result.Version | Should Be '3.6'
        }

        It 'Maps InstallPath' {
            $Result = Resolve-WebDeployInstallation

            $Result.InstallPath |
            Should Be `
                'C:\Program Files\IIS\Microsoft Web Deploy V3'
        }

        It 'Maps ExecutablePath' {
            $Result = Resolve-WebDeployInstallation

            $Result.ExecutablePath |
            Should Be `
                'C:\Program Files\IIS\Microsoft Web Deploy V3\msdeploy.exe'
        }

        It 'Maps ExecutableExists' {
            $Result = Resolve-WebDeployInstallation

            $Result.ExecutableExists | Should Be $true
        }
    } #Context

    # Validate missing executable.
    Context 'Missing executable' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    Installed = $true

                    Version = '3.6'

                    InstallPath = 'C:\Program Files\IIS\Microsoft Web Deploy V3'

                    ExecutablePath = 'C:\Program Files\IIS\Microsoft Web Deploy V3\msdeploy.exe'

                    ExecutableExists = $false
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Returns false for ExecutableExists' {
            $Result = Resolve-WebDeployInstallation

            $Result.ExecutableExists | Should Be $false
        }
    } #Context

    # Validate remote invocation.
    Context 'Remote discovery' {
        BeforeEach {
            Mock Invoke-Command { @() }
        } #BeforeEach

        It 'Invokes remote command once' {
            $null = Resolve-WebDeployInstallation

            Assert-MockCalled `
                Invoke-Command `
                -Times 1 `
                -Exactly
        }
    } #Context
} #Describe