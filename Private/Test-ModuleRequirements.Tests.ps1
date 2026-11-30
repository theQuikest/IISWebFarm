<#
.SYNOPSIS
Pester tests for Test-ModuleRequirements.
.DESCRIPTION
Validates IISWebFarm requirement checks and bootstrap
logging behavior.
.NOTES
Author      : theQuikest
Version     : 1.1.0.0
Last Updated: 2026-11-30
#>

Describe 'Test-ModuleRequirements' {
    BeforeAll {
        $script:TestServer = 'SERVER01'

        $script:TestServers = @(
            'SERVER01'
            'SERVER02'
            'SERVER03'
        )

        $script:TestWebDeployPath =
            'C:\Program Files\IIS\Microsoft Web Deploy V4\msdeploy.exe'

        $ModuleRoot =
            Split-Path -Parent $PSScriptRoot

        . "$ModuleRoot\Classes\BaseResult.ps1"
        . "$ModuleRoot\Classes\ValidationResult.ps1"
        . "$ModuleRoot\Classes\IISWebFarmRequirementResult.ps1"

        . "$ModuleRoot\Private\Resolve-WebDeployInstallation.ps1"
        . "$ModuleRoot\Private\Test-ModuleRequirements.ps1"
    } #BeforeAll

    BeforeEach {
        Mock Write-Verbose {}
        Mock Write-Host {}
        Mock Write-Warning {}
        Mock Set-Content {}
        Mock Test-WSMan {}

        $script:InvokeCommandCall = 0

        Mock Invoke-Command {
            $script:InvokeCommandCall++

            switch ($script:InvokeCommandCall) {
                # Operating System
                1 {
                    [pscustomobject]@{
                        Caption     = 'Microsoft Windows Server 2022'
                        ProductType = 3
                        BuildNumber = 20348
                    }
                }

                # PowerShell Version
                2 {
                    [version]'5.1'
                }

                # IIS Installed
                3 {
                    $true
                }

                # W3SVC Running
                4 {
                    $true
                }

                # WebAdministration Available
                5 {
                    $true
                }

                default {
                    throw 'Unexpected Invoke-Command call.'
                }
            } #switch
        }

        Mock Resolve-WebDeployInstallation {

            [pscustomobject]@{
                Installed        = $true
                ExecutableExists = $true
                Version          = '4.0.0'
                ExecutablePath   = 'C:\Program Files\IIS\Microsoft Web Deploy V4\msdeploy.exe'
            }

        }

    } #BeforeEach

    Context 'Valid server' {
        It 'Returns Passed equals true' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.ComputerName | Should Be $script:TestServer
            $Result.Passed | Should Be $true
            $Result.FailureReasons.Count | Should Be 0
        }

    } #Context

    Context 'WinRM unavailable' {
        BeforeEach {
            Mock Test-WSMan {
                throw 'Connection failed.'
            }
        }

        It 'Returns failed validation result' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.Passed | Should Be $false
            $Result.WinRMAvailable | Should Be $false

            ($Result.FailureReasons -join ',') |
            Should Match 'WinRM'
        }
    } #Context

    Context 'Unsupported operating system' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Windows 11 Pro'
                            ProductType = 1
                            BuildNumber = 22621
                        }
                    }

                    2 { [version]'5.1' }
                    3 { $true }
                    4 { $true }
                    5 { $true }
                } #switch
            }
        }

        It 'Requires Windows Server' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.FailureReasons |
            Should Contain 'A Windows Server operating system is required.'
        }
    } #Context

    Context 'Unsupported Windows build' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Microsoft Windows Server 2016'
                            ProductType = 3
                            BuildNumber = 14393
                        }
                    }

                    2 { [version]'5.1' }
                    3 { $true }
                    4 { $true }
                    5 { $true }
                } #switch
            }
        }

        It 'Requires Windows Server 2019 or newer' {
            $Result = Test-ModuleRequirements -ComputerName -ComputerName $script:TestServer

            $Result.FailureReasons |
            Should Contain 'Windows Server 2019 or later is required.'
        }
    } #Context

    Context 'Unsupported PowerShell version' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Microsoft Windows Server 2022'
                            ProductType = 3
                            BuildNumber = 20348
                        }
                    }

                    2 { [version]'4.0' }
                    3 { $true }
                    4 { $true }
                    5 { $true }
                } #switch
            }
        }

        It 'Requires PowerShell 5.1 or newer' {
            $Result = Test-ModuleRequirements -ComputerName -ComputerName $script:TestServer

            $Result.FailureReasons |
            Should Contain 'PowerShell 5.1 or later is required.'
        }
    } #Context

    Context 'IIS not installed' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Microsoft Windows Server 2022'
                            ProductType = 3
                            BuildNumber = 20348
                        }
                    }

                    2 { [version]'5.1' }
                    3 { $false }
                    4 { $true }
                    5 { $true }
                } #switch
            }
        }

        It 'Reports missing IIS' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.IISInstalled | Should Be $false

            $Result.FailureReasons |
            Should Contain 'IIS is not installed.'
        }
    } #Context

    Context 'W3SVC stopped' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Microsoft Windows Server 2022'
                            ProductType = 3
                            BuildNumber = 20348
                        }
                    }

                    2 { [version]'5.1' }
                    3 { $true }
                    4 { $false }
                    5 { $true }
                } #switch
            }
        }

        It 'Reports stopped W3SVC service' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.W3SVCRunning | Should Be $false

            $Result.FailureReasons |
            Should Contain 'W3SVC service is not running.'
        }
    } #Context

    Context 'WebAdministration unavailable' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Microsoft Windows Server 2022'
                            ProductType = 3
                            BuildNumber = 20348
                        }
                    }

                    2 { [version]'5.1' }
                    3 { $true }
                    4 { $true }
                    5 { $false }
                } #switch
            }
        }

        It 'Reports missing WebAdministration module' {

            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.WebAdministrationAvailable | Should Be $false

            $Result.FailureReasons |
            Should Contain 'WebAdministration module not found.'
        }
    } #Context

    Context 'Web Deploy not installed' {
        BeforeEach {
            Mock Resolve-WebDeployInstallation {
                [pscustomobject]@{
                    Installed        = $false
                    ExecutableExists = $false
                    Version          = $null
                    ExecutablePath   = $null
                }
            }
        }

        It 'Reports missing Web Deploy' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.FailureReasons |
            Should Contain 'Web Deploy is not installed.'

            $Result.FailureReasons |
            Should Contain 'msdeploy.exe not found.'
        }
    } #Context

    Context 'Web Deploy version too old' {
        BeforeEach {
            Mock Resolve-WebDeployInstallation {
                [pscustomobject]@{
                    Installed        = $true
                    ExecutableExists = $true
                    Version          = '3.6'
                    ExecutablePath   = $script:TestWebDeployPath
                }
            }
        }

        It 'Requires Web Deploy 4.0 or newer' {

            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.FailureReasons |
            Should Contain 'Web Deploy 4.0 or later is required.'

        }

    } #Context

    Context 'Multiple failures' {
        BeforeEach {
            $script:InvokeCommandCall = 0

            Mock Invoke-Command {
                $script:InvokeCommandCall++

                switch ($script:InvokeCommandCall) {
                    1 {
                        [pscustomobject]@{
                            Caption     = 'Microsoft Windows Server 2008'
                            ProductType = 3
                            BuildNumber = 6001
                        }
                    }

                    2 { [version]'4.0' }
                    3 { $false }
                    4 { $false }
                    5 { $false }
                } #switch
            }

            Mock Resolve-WebDeployInstallation {
                [pscustomobject]@{
                    Installed        = $false
                    ExecutableExists = $false
                    Version          = '3.0'
                    ExecutablePath   = $null
                }
            }
        }

        It 'Collects all validation failures' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result.Passed | Should Be $false
            $Result.FailureReasons.Count | Should BeGreaterThan 6
        }
    } #Context

    Context 'Bootstrap logging' {
        BeforeEach {
            Mock Test-WSMan {
                throw 'Connection failed.'
            }
        }

        It 'Creates bootstrap log file' {
            $null = Test-ModuleRequirements -ComputerName $script:TestServer

            Assert-MockCalled Set-Content `
                -Times 1 `
                -Exactly
        }
    } #Context

    Context 'WhatIf processing' {
        BeforeEach {
            Mock Test-WSMan {
                throw 'Connection failed.'
            }
        }

        It 'Skips bootstrap log file creation' {
            $null = Test-ModuleRequirements `
                -ComputerName $script:TestServer `
                -WhatIf

            Assert-MockCalled Set-Content `
                -Times 0 `
                -Exactly
        }
    } #Context

    Context 'Bootstrap logging failure' {
        BeforeEach {
            Mock Test-WSMan {
                throw 'Connection failed.'
            }

            Mock Set-Content {
                throw 'Access denied.'
            }
        }

        It 'Writes a warning when bootstrap logging fails' {
            $Result = Test-ModuleRequirements -ComputerName $script:TestServer

            $Result | Should Not BeNullOrEmpty

            Assert-MockCalled Write-Warning `
                -Times 1 `
                -Exactly
        }
    } #Context

    Context 'Multiple servers' {
        It 'Returns a result for every server' {
            $Results = Test-ModuleRequirements `
                -ComputerName $script:TestServer

            $Results.Count | Should Be 3
        }
    } #Context
} #Describe