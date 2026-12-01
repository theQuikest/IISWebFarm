<#
.SYNOPSIS
Pester tests for Test-HealthProbe.
.DESCRIPTION
Validates health probe endpoint validation.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

Describe 'Test-HealthProbe' {
    # Standard test data.
    BeforeAll {
        $script:TestUri =
            'http://server01.contoso.local/health'

        $ModuleRoot =
            Split-Path -Parent $PSScriptRoot

        # Load required classes.
        . "$ModuleRoot\Classes\BaseResult.ps1"
        . "$ModuleRoot\Classes\ValidationResult.ps1"
        . "$ModuleRoot\Classes\HealthProbeResult.ps1"

        # Load function under test.
        . "$ModuleRoot\Private\Test-HealthProbe.ps1"
    } #BeforeAll

    # Suppress verbose output during testing.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Simulate a healthy endpoint.
    Context 'Successful probe' {
        BeforeEach {
            Mock Invoke-WebRequest {
                [pscustomobject]@{
                    StatusCode = 200
                }
            }
        } #BeforeEach

        It 'Returns successful result' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify success state.
            $Result.Success |
            Should Be $true

            # Verify returned URI.
            $Result.Uri |
            Should Be $script:TestUri

            # Verify status code.
            $Result.StatusCode |
            Should Be 200

            # Verify success message.
            $Result.Message |
            Should Be 'Health probe succeeded.'
        }

    } #Context

    # Simulate unexpected response.
    Context 'Unexpected status code' {
        BeforeEach {
            Mock Invoke-WebRequest {
                [pscustomobject]@{
                    StatusCode = 204
                }
            }
        } #BeforeEach

        It 'Returns failed result' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify returned status code.
            $Result.StatusCode |
            Should Be 204

            # Verify validation message.
            $Result.Message |
            Should Match 'Expected status code'
        }
    } #Context

    # Simulate endpoint not found.
    Context 'HTTP 404 response' {
        BeforeEach {
            Mock Invoke-WebRequest {
                throw (
                    New-Object System.Exception(
                        '404 Not Found'
                    )
                )
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify failure state.
            $Result.Success |
            Should Be $false
        }
    } #Context

    # Simulate internal server error.
    Context 'HTTP 500 response' {
        BeforeEach {
            Mock Invoke-WebRequest {
                throw (
                    New-Object System.Exception(
                        '500 Internal Server Error'
                    )
                )
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify failure state.
            $Result.Success |
            Should Be $false
        }
    } #Context

    # Simulate DNS lookup failure.
    Context 'DNS resolution failure' {
        BeforeEach {
            Mock Invoke-WebRequest {
                throw (
                    New-Object System.Exception(
                        'The remote name could not be resolved.'
                    )
                )
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify error message.
            $Result.Message |
            Should Match 'resolved'
        }
    } #Context

    # Simulate refused connection.
    Context 'Connection refused' {
        BeforeEach {
            Mock Invoke-WebRequest {
                throw (
                    New-Object System.Exception(
                        'Connection refused.'
                    )
                )
            }

        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify error message.
            $Result.Message |
            Should Match 'Connection refused'
        }
    } #Context

    # Simulate timeout condition.
    Context 'Request timeout' {
        BeforeEach {
            Mock Invoke-WebRequest {

                throw (
                    New-Object System.TimeoutException(
                        'The operation timed out.'
                    )
                )
            }
        } #BeforeEach

        It 'Returns timeout failure' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify timeout message.
            $Result.Message |
            Should Match 'timed out'
        }
    } #Context

    # Simulate custom success response.
    Context 'Custom status code' {
        BeforeEach {
            Mock Invoke-WebRequest {
                [pscustomobject]@{
                    StatusCode = 204
                }
            }
        } #BeforeEach

        It 'Allows a custom success status code' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri `
                -ExpectedStatusCode 204

            # Verify success state.
            $Result.Success |
            Should Be $true

            # Verify status code.
            $Result.StatusCode |
            Should Be 204
        }
    } #Context

    # Simulate successful response.
    Context 'Custom timeout value' {
        BeforeEach {
            
            Mock Invoke-WebRequest {
                [pscustomobject]@{
                    StatusCode = 200
                }
            }
        } #BeforeEach

        It 'Passes timeout to Invoke-WebRequest' {
            # Execute probe.
            $null = Test-HealthProbe `
                -Uri $script:TestUri `
                -TimeoutSeconds 30

            # Verify timeout parameter.
            Assert-MockCalled Invoke-WebRequest `
                -Times 1 `
                -Exactly `
                -ParameterFilter {
                    $TimeoutSec -eq 30
                }
        }
    } #Context

    # Simulate successful response.
    Context 'Response time measurement' {
        BeforeEach {
            Mock Invoke-WebRequest {
                [pscustomobject]@{
                    StatusCode = 200
                }
            }

        } #BeforeEach

        It 'Returns response time information' {
            # Execute probe.
            $Result = Test-HealthProbe `
                -Uri $script:TestUri

            # Verify response time is captured.
            $Result.ResponseTimeMs |
            Should BeGreaterThan -1
        }
    } #Context
} #Describe