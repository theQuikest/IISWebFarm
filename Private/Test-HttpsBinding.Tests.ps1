<#
.SYNOPSIS
Pester tests for Test-HttpsBinding.
.DESCRIPTION
Validates HTTPS endpoint and certificate validation.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-11-30
#>

Describe 'Test-HttpsBinding' {
    # Standard test data.
    BeforeAll {
        $script:TestUri =
            'https://portal.contoso.com'

        $script:CertificateSubject =
            'CN=portal.contoso.com'

        $script:CertificateThumbprint =
            '1234567890ABCDEF'

        $ModuleRoot =
            Split-Path -Parent $PSScriptRoot

        # Load required classes.

        . "$ModuleRoot\Classes\BaseResult.ps1"
        . "$ModuleRoot\Classes\ValidationResult.ps1"
        . "$ModuleRoot\Classes\HttpsBindingResult.ps1"

        # Load dependencies.

        . "$ModuleRoot\Private\Get-CertificateDnsName.ps1"
        . "$ModuleRoot\Private\Test-CertificateDnsName.ps1"

        # Load function under test.

        . "$ModuleRoot\Private\Test-HttpsBinding.ps1"
    } #BeforeAll

    # Suppress verbose output during testing.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Simulate a valid certificate.
    Context 'Valid certificate' {
        BeforeEach {
            Mock Invoke-WebRequest {
                $Certificate = New-Object `
                    System.Security.Cryptography.X509Certificates.X509Certificate2

                $Certificate |
                    Add-Member `
                    -MemberType NoteProperty `
                    -Name Subject `
                    -Value $script:CertificateSubject `
                    -Force

                $Certificate |
                    Add-Member `
                    -MemberType NoteProperty `
                    -Name Thumbprint `
                    -Value $script:CertificateThumbprint `
                    -Force

                $Certificate |
                    Add-Member `
                    -MemberType NoteProperty `
                    -Name NotBefore `
                    -Value (Get-Date).AddDays(-30) `
                    -Force

                $Certificate |
                    Add-Member `
                    -MemberType NoteProperty `
                    -Name NotAfter `
                    -Value (Get-Date).AddDays(90) `
                    -Force

                $ServicePoint = [pscustomobject]@{
                    Certificate = $Certificate
                }

                $BaseResponse = [pscustomobject]@{
                    ServicePoint = $ServicePoint
                }

                [pscustomobject]@{
                    BaseResponse = $BaseResponse
                }
            }

            Mock Get-CertificateDnsName {
                @(
                    'portal.contoso.com'
                )
            }

            Mock Test-CertificateDnsName {
                $true
            }
        } #BeforeEach

        It 'Returns successful validation result' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri

            # Verify success state.
            $Result.Success |
            Should Be $true

            # Verify thumbprint.
            $Result.CertificateThumbprint |
            Should Be $script:CertificateThumbprint
        }
    } #Context

    # Simulate a certificate that expires soon.
    Context 'Certificate expires soon' {
        BeforeEach {
            Mock Invoke-WebRequest {
                $Certificate = [pscustomobject]@{
                    Subject = $script:CertificateSubject
                    Thumbprint = $script:CertificateThumbprint
                    NotBefore = (Get-Date).AddDays(-30)
                    NotAfter = (Get-Date).AddDays(5)
                }

                [pscustomobject]@{
                    BaseResponse = [pscustomobject]@{
                        ServicePoint = [pscustomobject]@{
                            Certificate = $Certificate
                        }
                    }
                }
            }

            Mock Get-CertificateDnsName {
                @(
                    'portal.contoso.com'
                )
            }

            Mock Test-CertificateDnsName {
                $true
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri `
                -MinimumDaysRemaining 30

            # Verify failure.
            $Result.Success |
            Should Be $false

            # Verify message.
            $Result.Message |
            Should Match 'expires'
        }
    } #Context

    # Simulate an expired certificate.
    Context 'Expired certificate' {
        BeforeEach {
            Mock Invoke-WebRequest {
                $Certificate = [pscustomobject]@{
                    Subject = $script:CertificateSubject
                    Thumbprint = $script:CertificateThumbprint
                    NotBefore = (Get-Date).AddYears(-2)
                    NotAfter = (Get-Date).AddDays(-1)
                }

                [pscustomobject]@{
                    BaseResponse = [pscustomobject]@{
                        ServicePoint = [pscustomobject]@{
                            Certificate = $Certificate
                        }
                    }
                }
            }

            Mock Get-CertificateDnsName {
                @(
                    'portal.contoso.com'
                )
            }

            Mock Test-CertificateDnsName {
                $true
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri

            # Verify failure.
            $Result.Success |
            Should Be $false

            # Verify message.
            $Result.Message |
            Should Match 'expired'
        }
    } #Context

    # Simulate a host name mismatch.
    Context 'Certificate host name mismatch' {
        BeforeEach {
            Mock Invoke-WebRequest {
                $Certificate = [pscustomobject]@{
                    Subject = $script:CertificateSubject
                    Thumbprint = $script:CertificateThumbprint
                    NotBefore = (Get-Date).AddDays(-30)
                    NotAfter = (Get-Date).AddDays(90)
                }

                [pscustomobject]@{
                    BaseResponse = [pscustomobject]@{
                        ServicePoint = [pscustomobject]@{
                            Certificate = $Certificate
                        }
                    }
                }
            }

            Mock Get-CertificateDnsName {
                @(
                    'api.contoso.com'
                )
            }

            Mock Test-CertificateDnsName {
                $false
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri

            # Verify failure.
            $Result.Success |
            Should Be $false

            # Verify message.
            $Result.Message |
            Should Match 'does not match'

        }
    } #Context

    # Simulate missing certificate.
    Context 'Certificate missing' {
        BeforeEach {
            Mock Invoke-WebRequest {
                [pscustomobject]@{
                    BaseResponse = [pscustomobject]@{
                        ServicePoint = [pscustomobject]@{
                            Certificate = $null
                        }
                    }
                }
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri

            # Verify failure.
            $Result.Success |
            Should Be $false

            # Verify message.
            $Result.Message |
            Should Match 'certificate'
        }
    } #Context

    # Simulate HTTPS connection failure.
    Context 'HTTPS connection failure' {
        BeforeEach {
            Mock Invoke-WebRequest {
                throw 'TLS negotiation failed.'
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri

            # Verify failure.
            $Result.Success |
            Should Be $false

            # Verify error message.
            $Result.Message |
            Should Match 'TLS'
        }
    } #Context

    # Validate minimum day threshold handling.
    Context 'Custom minimum validity period' {
        BeforeEach {
            Mock Invoke-WebRequest {
                $Certificate = [pscustomobject]@{
                    Subject = $script:CertificateSubject
                    Thumbprint = $script:CertificateThumbprint
                    NotBefore = (Get-Date).AddDays(-30)
                    NotAfter = (Get-Date).AddDays(45)
                }

                [pscustomobject]@{
                    BaseResponse = [pscustomobject]@{
                        ServicePoint = [pscustomobject]@{
                            Certificate = $Certificate
                        }
                    }
                }
            }

            Mock Get-CertificateDnsName {
                @(
                    'portal.contoso.com'
                )
            }

            Mock Test-CertificateDnsName {
                $true
            }

        } #BeforeEach
        It 'Respects MinimumDaysRemaining' {
            # Execute validation.
            $Result = Test-HttpsBinding `
                -Uri $script:TestUri `
                -MinimumDaysRemaining 30

            # Verify success state.
            $Result.Success |
            Should Be $true
        }
    } #Context
} #Describe