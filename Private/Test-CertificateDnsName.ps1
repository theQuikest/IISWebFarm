function Test-CertificateDnsName {

<#
.SYNOPSIS
Validates a host name against certificate DNS names.
.DESCRIPTION
Compares a host name against certificate DNS names,
including wildcard certificates.
.PARAMETER HostName
Host name to validate.
.PARAMETER DnsNames
Certificate DNS names.
.INPUTS
[String]
.OUTPUTS
[Boolean]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-11-30
#>

[CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        $HostName,

        [Parameter(Mandatory)]
        [string[]]
        $DnsNames
    ) #param

foreach ($DnsName in $DnsNames) {
    # Exact match.
    if ($DnsName -ieq $HostName) {
        return $true
    } #if

    # Wildcard match.
    if ($DnsName.StartsWith('*.')) {
        $WildcardSuffix =
            $DnsName.Substring(2)

        $HostLabels =
            $HostName.Split('.')

        $SuffixLabels =
            $WildcardSuffix.Split('.')

        if (
            $HostLabels.Count -eq ($SuffixLabels.Count + 1)
        ) {
            $HostSuffix =
                (
                    $HostLabels[1..($HostLabels.Count - 1)]
                ) -join '.'

            if ($HostSuffix -ieq $WildcardSuffix) {
                return $true
            } #if
        } #if
    } #if
} #foreach

return $false
} #function Test-CertificateDnsName