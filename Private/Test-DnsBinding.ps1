function Test-DnsBinding {

<#
.SYNOPSIS
Validates DNS bindings.
.DESCRIPTION
Validates whether a host name resolves to one or
more expected IP addresses.

The function performs DNS resolution and compares
the resolved addresses with the expected addresses.
.PARAMETER HostName
DNS host name to validate.
.PARAMETER ExpectedAddresses
One or more expected IP addresses.
.INPUTS
[String]
.OUTPUTS
[DnsBindingResult]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

[CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        $HostName,

        [Parameter(Mandatory)]
        [string[]]
        $ExpectedAddresses
    ) #param

BEGIN {
    Write-Verbose ("Initializing DNS binding validation.")
} #BEGIN

PROCESS {
    Write-Verbose ("Testing DNS binding for [$HostName].")

    try {
        Write-Verbose ("Resolving DNS records.")

        $ResolvedAddresses =
            @(
                Resolve-DnsName `
                    -Name $HostName `
                    -Type A `
                    -ErrorAction Stop |
                Select-Object `
                    -ExpandProperty IPAddress
            )

        Write-Verbose ("Resolved [$($ResolvedAddresses.Count)] address(es).")

        foreach ($Address in $ResolvedAddresses) {
                Write-Verbose ("Resolved address [$Address].")
        } #foreach

        Write-Verbose ("Comparing resolved addresses against expected addresses.")

        $MatchFound = $false

        foreach ($Address in $ResolvedAddresses) {
            if ($Address -in $ExpectedAddresses) {
                $MatchFound = $true

                Write-Verbose ("Matching address found [$Address].")

                break
            } #if
        } #foreach

        if ($MatchFound) {
            Write-Verbose ("DNS binding validation succeeded.")

            return (
                [DnsBindingResult]::new(
                    $HostName,
                    $true,
                    'DNS binding validation succeeded.',
                    $HostName,
                    $ExpectedAddresses,
                    $ResolvedAddresses
                )
            )
        } #if

        Write-Verbose ("No matching DNS addresses were found.")

        return (
            [DnsBindingResult]::new(
                $HostName,
                $false,
                'Resolved addresses do not match expected addresses.',
                $HostName,
                $ExpectedAddresses,
                $ResolvedAddresses
            )
        )
    } #try
    catch {
        Write-Verbose ("DNS resolution failed.")

        Write-Verbose ("Failure message: $($_.Exception.Message)")

        return (
            [DnsBindingResult]::new(
                $HostName,
            
                $HostName,
                $ExpectedAddresses,
                @()
            )
        )
    } #catch
} #PROCESS

END {
    Write-Verbose ("DNS binding validation completed.")
} #END
} #function Test-DnsBinding