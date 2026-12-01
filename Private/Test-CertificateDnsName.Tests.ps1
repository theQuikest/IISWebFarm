<#
.SYNOPSIS
Pester tests for Test-CertificateDnsName.
.DESCRIPTION
Validates certificate DNS name matching including
exact and wildcard certificate entries.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-11-30
#>

Describe 'Test-CertificateDnsName' {
    # Standard test data.
    BeforeAll {
        $script:PortalHost =
            'portal.contoso.com'

        $script:ApiHost =
            'api.contoso.com'

        $script:NestedHost =
            'portal.internal.contoso.com'
    } #BeforeAll

    # Validate exact DNS name matching.
    Context 'Exact match' {
        It 'Returns true for an exact host match' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:PortalHost `
                    -DnsNames @(
                        'portal.contoso.com'
                    )

            $Result |
            Should Be $true
        }
    } #Context

    # Validate case-insensitive matching.
    Context 'Case insensitive match' {
        It 'Returns true when casing differs' {
            $Result =
                Test-CertificateDnsName `
                    -HostName 'Portal.Contoso.Com' `
                    -DnsNames @(
                        'portal.contoso.com'
                    )

            $Result |
            Should Be $true
        }
    } #Context

    # Validate multiple SAN entries.
    Context 'Multiple DNS names' {
        It 'Returns true when any entry matches' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:ApiHost `
                    -DnsNames @(
                        'portal.contoso.com'
                        'api.contoso.com'
                        'admin.contoso.com'
                    )

            $Result |
            Should Be $true
        }
    } #Context

    # Validate no matching names.
    Context 'No matching DNS names' {
        It 'Returns false when no entry matches' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:PortalHost `
                    -DnsNames @(
                        'admin.contoso.com'
                        'api.contoso.com'
                    )

            $Result |
            Should Be $false
        }
    } #Context

    # Validate wildcard matching.
    Context 'Wildcard certificate' {
        It 'Returns true for a single-level wildcard match' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:PortalHost `
                    -DnsNames @(
                        '*.contoso.com'
                    )

            $Result |
            Should Be $true
        }
    } #Context

    # Validate wildcard and exact names together.
    Context 'Mixed exact and wildcard entries' {
        It 'Returns true when either entry matches' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:ApiHost `
                    -DnsNames @(
                        '*.contoso.com'
                        'portal.contoso.com'
                    )

            $Result |
            Should Be $true
        }
    } #Context

    # Validate nested host names.
    Context 'Nested subdomain' {
        It 'Returns false for nested host names' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:NestedHost `
                    -DnsNames @(
                        '*.contoso.com'
                    )

            $Result |
            Should Be $false
        }
    } #Context

    # Validate empty DNS name collection.
    Context 'Empty DNS name collection' {
        It 'Returns false when no DNS names are supplied' {
            $Result =
                Test-CertificateDnsName `
                    -HostName $script:PortalHost `
                    -DnsNames @()

            $Result |
            Should Be $false
        }
    } #Context
} #Describe