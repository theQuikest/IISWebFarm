<#
.SYNOPSIS
Pester tests for Resolve-IISWebsiteBinding.
.DESCRIPTION
Validates IIS website binding discovery.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

Describe 'Resolve-IISWebsiteBinding' {
    # Load required classes and function.
    BeforeAll {
        $ModuleRoot =
            Split-Path `
                -Parent `
                $PSScriptRoot

        . "$ModuleRoot\Classes\IISWebsiteBinding.ps1"

        . "$ModuleRoot\Private\Resolve-IISWebsiteBinding.ps1"
    } #BeforeAll

    # Suppress verbose output.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Validate binding discovery.
    Context 'Valid website binding' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    WebsiteName = 'Portal'

                    Protocol = 'https'

                    IPAddress = '*'

                    Port = 443

                    HostHeader = 'portal.contoso.com'

                    BindingInformation = '*:443:portal.contoso.com'

                    CertificateThumbprint = 'ABC123'

                    CertificateStoreName = 'MY'

                    SslFlags = 1
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Returns IISWebsiteBinding' {
            $Result = Resolve-IISWebsiteBinding

            $Result | Should BeOfType IISWebsiteBinding
        }

        It 'Maps ComputerName' {
            $Result = Resolve-IISWebsiteBinding

            $Result.ComputerName | Should Be 'WEB01'
        }

        It 'Maps WebsiteName' {
            $Result = Resolve-IISWebsiteBinding

            $Result.WebsiteName | Should Be 'Portal'
        }

        It 'Maps Protocol' {
            $Result = Resolve-IISWebsiteBinding

            $Result.Protocol | Should Be 'https'
        }

        It 'Maps IPAddress' {
            $Result = Resolve-IISWebsiteBinding

            $Result.IPAddress | Should Be '*'
        }

        It 'Maps Port' {
            $Result = Resolve-IISWebsiteBinding

            $Result.Port | Should Be 443
        }

        It 'Maps HostHeader' {
            $Result = Resolve-IISWebsiteBinding

            $Result.HostHeader | Should Be 'portal.contoso.com'
        }

        It 'Maps BindingInformation' {
            $Result = Resolve-IISWebsiteBinding

            $Result.BindingInformation | Should Be '*:443:portal.contoso.com'
        }

        It 'Maps CertificateThumbprint' {
            $Result = Resolve-IISWebsiteBinding

            $Result.CertificateThumbprint | Should Be 'ABC123'
        }

        It 'Maps CertificateStoreName' {
            $Result = Resolve-IISWebsiteBinding

            $Result.CertificateStoreName | Should Be 'MY'
        }

        It 'Maps SslFlags' {
            $Result = Resolve-IISWebsiteBinding

            $Result.SslFlags | Should Be 1
        }
    } #Context

    # Validate certificate store normalization.
    Context 'Certificate store normalization' {
        BeforeEach {
            Mock Invoke-Command {
                [PSCustomObject]@{
                    ComputerName = 'WEB01'

                    WebsiteName = 'Portal'

                    Protocol = 'https'

                    IPAddress = '*'

                    Port = 443

                    HostHeader = 'portal.contoso.com'

                    BindingInformation = '*:443:portal.contoso.com'

                    CertificateThumbprint = 'ABC123'

                    CertificateStoreName = 'My'

                    SslFlags = 1
                } #PSCustomObject
            } #Mock
        } #BeforeEach

        It 'Converts certificate store name to upper case' {
            $Result = Resolve-IISWebsiteBinding

            $Result.CertificateStoreName | Should Be 'MY'
        }
    } #Context

    # Validate remote invocation.
    Context 'Remote discovery' {
        BeforeEach {
            Mock Invoke-Command { @() }
        } #BeforeEach

        It 'Invokes remote command once' {
            $null = Resolve-IISWebsiteBinding

            Assert-MockCalled `
                Invoke-Command `
                -Times 1 `
                -Exactly
        }
    } #Context
} #Describe