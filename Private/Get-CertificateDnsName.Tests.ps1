<#
.SYNOPSIS
Pester tests for Get-CertificateDnsName.
.DESCRIPTION
Validates extraction of DNS names from certificate
CN and SAN extensions.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

Describe 'Get-CertificateDnsName' {
    # Load function under test.
    BeforeAll {
        $ModuleRoot =
            Split-Path -Parent $PSScriptRoot

        . "$ModuleRoot\Private\Get-CertificateDnsName.ps1"
    } #BeforeAll

    # Validate Common Name extraction.
    Context 'Certificate contains Common Name only' {
        It 'Returns the Common Name' {
            $Certificate = [pscustomobject]@{
                Subject = 'CN=portal.contoso.com'
                Extensions = @()
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result.Count |
            Should Be 1

            $Result |
            Should Contain 'portal.contoso.com'
        }
    } #Context

    # Validate Common Name extraction from a full subject.
    Context 'Certificate contains Common Name and additional attributes' {
        It 'Returns only the Common Name' {
            $Certificate = [pscustomobject]@{
                Subject =
                    'CN=portal.contoso.com, O=Contoso, C=NL'

                Extensions = @()
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result.Count |
            Should Be 1

            $Result |
            Should Contain 'portal.contoso.com'
        }
    } #Context

    # Validate SAN extraction.
    Context 'Certificate contains SAN entries' {
        It 'Returns all SAN DNS names' {
            $SanExtension = [pscustomobject]@{
                Oid = [pscustomobject]@{
                    FriendlyName = 'Subject Alternative Name'
                }
            }

            $SanExtension |
                Add-Member `
                -MemberType ScriptMethod `
                -Name Format `
                -Value {
                    'DNS Name=portal.contoso.com, DNS Name=api.contoso.com'
                }

            $Certificate = [pscustomobject]@{
                Subject = 'CN=contoso.com'
                Extensions = @(
                    $SanExtension
                )
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result |
            Should Contain 'portal.contoso.com'

            $Result |
            Should Contain 'api.contoso.com'
        }
    } #Context

    # Validate combined CN and SAN extraction.
    Context 'Certificate contains Common Name and SAN entries' {
        It 'Returns all certificate DNS names' {
            $SanExtension = [pscustomobject]@{
                Oid = [pscustomobject]@{
                    FriendlyName = 'Subject Alternative Name'
                }
            }

            $SanExtension |
                Add-Member `
                -MemberType ScriptMethod `
                -Name Format `
                -Value {
                    'DNS Name=portal.contoso.com, DNS Name=api.contoso.com'
                }

            $Certificate = [pscustomobject]@{
                Subject = 'CN=contoso.com'
                Extensions = @(
                    $SanExtension
                )
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result.Count |
            Should Be 3

            $Result |
            Should Contain 'contoso.com'

            $Result |
            Should Contain 'portal.contoso.com'

            $Result |
            Should Contain 'api.contoso.com'
        }
    } #Context

    # Validate wildcard SAN entries.
    Context 'Certificate contains wildcard SAN entries' {
        It 'Returns wildcard DNS names' {
            $SanExtension = [pscustomobject]@{
                Oid = [pscustomobject]@{
                    FriendlyName = 'Subject Alternative Name'
                }
            }

            $SanExtension |
                Add-Member `
                -MemberType ScriptMethod `
                -Name Format `
                -Value {
                    'DNS Name=*.contoso.com'
                }

            $Certificate = [pscustomobject]@{
                Subject = 'CN=contoso.com'
                Extensions = @(
                    $SanExtension
                )
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result |
            Should Contain '*.contoso.com'
        }
    } #Context

    # Validate duplicate removal.
    Context 'Certificate contains duplicate entries' {
        It 'Returns unique DNS names only' {
            $SanExtension = [pscustomobject]@{
                Oid = [pscustomobject]@{
                    FriendlyName = 'Subject Alternative Name'
                }
            }

            $SanExtension |
                Add-Member `
                -MemberType ScriptMethod `
                -Name Format `
                -Value {
                    'DNS Name=portal.contoso.com, DNS Name=portal.contoso.com'
                }

            $Certificate = [pscustomobject]@{
                Subject = 'CN=portal.contoso.com'
                Extensions = @(
                    $SanExtension
                )
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            (
                $Result |
                Where-Object {
                    $_ -eq 'portal.contoso.com'
                }
            ).Count |
            Should Be 1
        }
    } #Context

    # Validate certificates without SAN extensions.
    Context 'Certificate contains no SAN extension' {
        It 'Returns Common Name only' {
            $Certificate = [pscustomobject]@{
                Subject = 'CN=portal.contoso.com'
                Extensions = @()
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result.Count |
            Should Be 1
        }
    } #Context

    # Validate certificates without DNS names.
    Context 'Certificate contains no DNS names' {
        It 'Returns an empty collection' {
            $Certificate = [pscustomobject]@{
                Subject = ''
                Extensions = @()
            }

            $Result =
                Get-CertificateDnsName `
                    -Certificate $Certificate

            $Result.Count |
            Should Be 0
        }
    } #Context
} #Describe