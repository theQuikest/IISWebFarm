function Test-HttpsBinding {
<#
.SYNOPSIS
Validates an HTTPS binding and certificate.
.DESCRIPTION
Validates an HTTPS endpoint by establishing a TLS
connection and evaluating the presented certificate.

The function validates:

* HTTPS connectivity
* Certificate presence
* Certificate validity dates
* Certificate subject match
* Certificate lifetime
.PARAMETER Uri
HTTPS URI to validate.
.PARAMETER MinimumDaysRemaining
Minimum number of remaining certificate validity days.
.INPUTS
[String]
.OUTPUTS
[HttpsBindingResult]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-11-30
#>

[CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        $Uri,

        [Parameter()]
        [int]
        $MinimumDaysRemaining = 30
    ) #param

BEGIN {
    Write-Verbose ("Initializing HTTPS binding validation.")
} #BEGIN

PROCESS {
    Write-Verbose ("Testing HTTPS binding for [$Uri].")

    try {
        Write-Verbose ("Opening HTTPS connection.")

        $Response =
            Invoke-WebRequest `
                -Uri $Uri `
                -UseBasicParsing `
                -ErrorAction Stop

        $Certificate = $Response.BaseResponse.ServicePoint.Certificate

        if (-not $Certificate) {
            Write-Verbose ("No certificate was returned.")

            return (
                [HttpsBindingResult]::new(
                    $Uri,
                    $false,
                    'No certificate was presented.',
                    $Uri,
                    '',
                    '',
                    $null,
                    $null,
                    0
                )
            )
        } #if

        Write-Verbose ("Certificate successfully retrieved.")

        $Certificate2 = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($Certificate)

        $Subject = $Certificate2.Subject

        $Thumbprint = $Certificate2.Thumbprint

        $NotBefore = $Certificate2.NotBefore

        $NotAfter = $Certificate2.NotAfter

        $DaysRemaining = [math]::Floor(($NotAfter - (Get-Date)).TotalDays)

        Write-Verbose ("Certificate subject [$Subject].")

        Write-Verbose ("Certificate thumbprint [$Thumbprint].")

        Write-Verbose ("Certificate valid from [$NotBefore] untill [$NotAfter].")

        Write-Verbose ("Certificate has [$DaysRemaining] day(s) remaining.")

        if ($NotBefore -gt (Get-Date)) {
            Write-Verbose ("Certificate is not yet valid.")

            return (
                 [HttpsBindingResult]::new(
                    $Uri,
                    $false,
                    'Certificate is not yet valid.',
                    $Uri,
                    $Subject,
                    $Thumbprint,
                    $NotBefore,
                    $NotAfter,
                    $DaysRemaining
                )
            )
        } #if

        if ($NotAfter -lt (Get-Date)) {
            Write-Verbose ("Certificate has expired.")

            return (
                [HttpsBindingResult]::new(
                    $Uri,
                    $false,
                    'Certificate has expired.',
                    $Uri,
                    $Subject,
                    $Thumbprint,
                    $NotBefore,
                    $NotAfter,
                    $DaysRemaining
                )
            )
        } #if

        if ($DaysRemaining -lt $MinimumDaysRemaining) {
            Write-Verbose ("Certificate expires too soon.")

            return (
                [HttpsBindingResult]::new(
                    $Uri,
                    $false,
                    "Certificate expires within [$MinimumDaysRemaining] days.",
                    $Uri,
                    $Subject,
                    $Thumbprint,
                    $NotBefore,
                    $NotAfter,
                    $DaysRemaining
                )
            )
        } #if

        # Validate certificate host name.
        $HostName = ([uri]$Uri).Host

        Write-Verbose ("Validating certificate host name [$HostName].")

        $CertificateDnsNames =
            Get-CertificateDnsName `
                -Certificate $Certificate2

        foreach ($DnsName in $CertificateDnsNames) {
            Write-Verbose ("Certificate DNS name [$DnsName].")
        } #foreach

        $CertificateMatches =
            Test-CertificateDnsName `
                -HostName $HostName `
                -DnsNames $CertificateDnsNames

        if (-not $CertificateMatches) {
            Write-Verbose ('Certificate host name validation failed.')

        return (
            [HttpsBindingResult]::new(
                $Uri,
                $false,
                'Certificate does not match the requested host name.',
                    $Uri,
                    $Subject,
                    $Thumbprint,
                    $NotBefore,
                    $NotAfter,
                    $DaysRemaining
                )
            )
        } #if

        Write-Verbose ('Certificate host name validation succeeded.')

        Write-Verbose ("HTTPS binding validation succeeded.")

        return (
             [HttpsBindingResult]::new(
                $Uri,
                $true,
                'HTTPS binding validation succeeded.',
                $Uri,
                $Subject,
                $Thumbprint,
                $NotBefore,
                $NotAfter,
                $DaysRemaining
            )
        )
    } #try
    catch {
        Write-Verbose ("HTTPS validation failed.")

        Write-Verbose ("Failure message: $($_.Exception.Message)")

        return (
             [HttpsBindingResult]::new(
                $Uri,
                $false,
                $_.Exception.Message,
                $Uri,
                '',
                '',
                $null,
                $null,
                0
            )
        )
    } #catch
} #PROCESS

END {
    Write-Verbose ("HTTPS binding validation completed.")
} #END

} #function Test-HttpsBinding