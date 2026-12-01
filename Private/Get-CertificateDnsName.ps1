function Get-CertificateDnsName {
<#
.SYNOPSIS
Returns all DNS names from a certificate.
.DESCRIPTION
Extracts DNS names from both the Common Name (CN)
and Subject Alternative Name (SAN) certificate
extensions.
.PARAMETER Certificate
Certificate to inspect.
.INPUTS
[X509Certificate2]
.OUTPUTS
[String[]]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

[CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [System.Security.Cryptography.X509Certificates.X509Certificate2]
        $Certificate
    ) #param

$DnsNames = @()

# Extract Common Name.
$CommonName =
    $Certificate.GetNameInfo(
        [System.Security.Cryptography.X509Certificates.X509NameType]::DnsName,
        $false
    )

if (-not [string]::IsNullOrWhiteSpace($CommonName)) {
    $DnsNames += $CommonName
} #if

# Extract Subject Alternative Names (SAN).
$SanExtension =
    $Certificate.Extensions |
    Where-Object {
        $_.Oid.FriendlyName -eq 'Subject Alternative Name'
    }

if ($SanExtension) {
    $DnsNames += (
        $SanExtension.Format($false) -split ','
    ) |
    ForEach-Object {
        $_.Trim()
    } |
    ForEach-Object {
        $_ -replace '^DNS Name=', ''
    }
} #if

return (
    $DnsNames | Sort-Object -Unique
)
} #function Get-CertificateDnsName