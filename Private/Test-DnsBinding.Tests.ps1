<#
.SYNOPSIS
Pester tests for Test-DnsBinding.
.DESCRIPTION
Validates DNS binding resolution and address matching.
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

Describe 'Test-DnsBinding' {
    # Standard test data.
    BeforeAll {
        $script:TestHostName =
            'www.contoso.local'

        $script:ExpectedIPv4 =
            '192.168.1.10'

        $script:ExpectedIPv6 =
            '2001:db8::10'

        $script:ExpectedAddresses = @(
            '192.168.1.10'
            '192.168.1.11'
        )

        $ModuleRoot =
            Split-Path -Parent $PSScriptRoot

        # Load required classes.
        . "$ModuleRoot\Classes\BaseResult.ps1"
        . "$ModuleRoot\Classes\ValidationResult.ps1"
        . "$ModuleRoot\Classes\DnsBindingResult.ps1"

        # Load function under test.
        . "$ModuleRoot\Private\Test-DnsBinding.ps1"
    } #BeforeAll

    # Suppress verbose output during testing.
    BeforeEach {
        Mock Write-Verbose {}
    } #BeforeEach

    # Simulate a single matching IPv4 address.
    Context 'Single matching A record' {
        BeforeEach {
            Mock Resolve-DnsName {
                [pscustomobject]@{
                    Type      = 'A'
                    IPAddress = '192.168.1.10'
                }
            }
        } #BeforeEach

        It 'Returns successful validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify success state.
            $Result.Success |
            Should Be $true

            # Verify host name.
            $Result.HostName |
            Should Be $script:TestHostName

            # Verify resolved address.
            $Result.ResolvedAddresses[0] |
            Should Be '192.168.1.10'
        }
    } #Context

    # Simulate multiple DNS records where one matches.
    Context 'Multiple records with matching address' {
        BeforeEach {
            Mock Resolve-DnsName {
                @(
                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '192.168.1.15'
                    }

                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '192.168.1.10'
                    }
                )
            }
        } #BeforeEach

        It 'Returns successful validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedAddresses

            # Verify success state.
            $Result.Success |
            Should Be $true
        }
    } #Context

    # Simulate multiple records where none match.
    Context 'Multiple records without matching address' {
        BeforeEach {
            Mock Resolve-DnsName {
                @(
                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '10.10.10.10'
                    }

                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '10.10.10.11'
                    }
                )
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedAddresses

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify failure message.
            $Result.Message |
            Should Match 'match expected'
        }
    } #Context

    # Simulate DNS resolution through a CNAME.
    Context 'CNAME resolution' {
        BeforeEach {
            Mock Resolve-DnsName {
                @(
                    [pscustomobject]@{
                        Type     = 'CNAME'
                        NameHost = 'webfarm.contoso.local'
                    }

                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '192.168.1.10'
                    }
                )
            }
        } #BeforeEach

        It 'Accepts CNAME records that resolve to an expected address' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify success state.
            $Result.Success |
            Should Be $true

            # Verify final resolved address.
            $Result.ResolvedAddresses |
            Should Contain '192.168.1.10'
        }
    } #Context

    # Simulate dual stack DNS resolution.
    Context 'Dual stack DNS resolution' {
        BeforeEach {
            Mock Resolve-DnsName {
                @(
                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '192.168.1.10'
                    }

                    [pscustomobject]@{
                        Type      = 'AAAA'
                        IPAddress = '2001:db8::10'
                    }
                )
            }
        } #BeforeEach

        It 'Accepts IPv4 and IPv6 addresses' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses @(
                    $script:ExpectedIPv4
                    $script:ExpectedIPv6
                )

            # Verify success state.
            $Result.Success |
            Should Be $true

            # Verify IPv4 record.
            $Result.ResolvedAddresses |
            Should Contain $script:ExpectedIPv4

            # Verify IPv6 record.
            $Result.ResolvedAddresses |
            Should Contain $script:ExpectedIPv6
        }
    } #Context

    # Simulate missing DNS record.
    Context 'Host not found' {
        BeforeEach {
            Mock Resolve-DnsName {
                throw 'DNS name does not exist.'
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify error message.
            $Result.Message |
            Should Match 'does not exist'
        }
    } #Context

    # Simulate DNS server outage.
    Context 'DNS server unavailable' {
        BeforeEach {
            Mock Resolve-DnsName {
                throw 'DNS server unavailable.'
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify failure state.
            $Result.Success |
            Should Be $false

            # Verify error message.
            $Result.Message |
            Should Match 'unavailable'
        }
    } #Context

    # Simulate empty result set.
    Context 'No addresses returned' {
        BeforeEach {
            Mock Resolve-DnsName {
                @()
            }
        } #BeforeEach

        It 'Returns failed validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify failure state.
            $Result.Success |
            Should Be $false
        }
    } #Context

    # Simulate multiple expected addresses.
    Context 'Multiple expected addresses' {
        BeforeEach {
            Mock Resolve-DnsName {
                [pscustomobject]@{
                    Type      = 'A'
                    IPAddress = '192.168.1.11'
                }
            }
        } #BeforeEach

        It 'Accepts any expected address' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedAddresses

            # Verify success state.
            $Result.Success |
            Should Be $true
        }
    } #Context

    # Simulate duplicate DNS records.
    Context 'Duplicate DNS records' {
        BeforeEach {
            Mock Resolve-DnsName {
                @(
                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '192.168.1.10'
                    }

                    [pscustomobject]@{
                        Type      = 'A'
                        IPAddress = '192.168.1.10'
                    }
                )
            }
        } #BeforeEach

        It 'Returns successful validation result' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify success state.
            $Result.Success |
            Should Be $true
        }
    } #Context

    # Validate result object population.
    Context 'Result object population' {
        BeforeEach {
            Mock Resolve-DnsName {
                [pscustomobject]@{
                    Type      = 'A'
                    IPAddress = '192.168.1.10'
                }
            }
        } #BeforeEach

        It 'Populates all DNS result properties' {
            # Execute validation.
            $Result = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify host name.
            $Result.HostName |
            Should Be $script:TestHostName

            # Verify expected addresses.
            $Result.ExpectedAddresses.Count |
            Should Be 1

            # Verify resolved addresses.
            $Result.ResolvedAddresses.Count |
            Should Be 1
        }
    } #Context

    # Verify DNS lookup execution.
    Context 'DNS resolution invocation' {
        BeforeEach {
            Mock Resolve-DnsName {
                [pscustomobject]@{
                    Type      = 'A'
                    IPAddress = '192.168.1.10'
                }
            }
        } #BeforeEach

        It 'Calls Resolve-DnsName once' {
            # Execute validation.
            $null = Test-DnsBinding `
                -HostName $script:TestHostName `
                -ExpectedAddresses $script:ExpectedIPv4

            # Verify DNS lookup.
            Assert-MockCalled Resolve-DnsName `
                -Times 1 `
                -Exactly
        }
    } #Context
} #Describe