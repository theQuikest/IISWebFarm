function Test-HealthProbe {

<#
.SYNOPSIS
Validates a health endpoint.
.DESCRIPTION
Performs a health probe against the specified URI and
returns a HealthProbeResult object.

The probe validates:

* Connectivity
* HTTP status code
* Response time
.PARAMETER Uri
Health endpoint URI.
.PARAMETER TimeoutSeconds
Maximum response time in seconds.
.PARAMETER ExpectedStatusCode
Expected HTTP status code.
.INPUTS
[String]
.OUTPUTS
[HealthProbeResult]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

[CmdletBinding()]
    param (
        [Parameter(Mandatory)]
        [string]
        $Uri,

        [Parameter()]
        [int]
        $TimeoutSeconds = 10,

        [Parameter()]
        [int]
        $ExpectedStatusCode = 200
    ) #param

BEGIN {
    Write-Verbose ("Starting health probe validation.")
} #BEGIN

PROCESS {
    Write-Verbose ("Starting health probe for [$Uri].")

    $StopWatch = [System.Diagnostics.Stopwatch]::StartNew()

    try {
        Write-Verbose ("Sending HTTP request.")

        $Response =
            Invoke-WebRequest `
                -Uri $Uri `
                -TimeoutSec $TimeoutSeconds `
                -MaximumRedirection 0 `
                -ErrorAction Stop

        $StopWatch.Stop()

        Write-Verbose ("Received HTTP status code [$($Response.StatusCode)].")

        Write-Verbose ("Response time: [$($StopWatch.ElapsedMilliseconds)] ms.")

        $Success =
            ($Response.StatusCode -eq $ExpectedStatusCode)

        if ($Success) {
            Write-Verbose ("Health probe returned expected status code [$ExpectedStatusCode].")

            $Message ='Health probe succeeded.'
        }
        else {
            Write-Verbose ("Unexpected status code received. Expected [$ExpectedStatusCode], actual [$($Response.StatusCode)].")

            $Message = "Expected status code [$ExpectedStatusCode] but received [$($Response.StatusCode)]."
        } #if

        $Result =
            [HealthProbeResult]::new(
                $Uri,
                $Success,
                $Message,
                $Uri,
                [int]$Response.StatusCode,
                $StopWatch.ElapsedMilliseconds
            )

        Write-Verbose ("Health probe completed.")

        return $Result
    } #try
    catch {
        $StopWatch.Stop()

        Write-Verbose ("Health probe failed.")

        Write-Verbose ("Failure message: $($_.Exception.Message)")

        Write-Verbose ("Elapsed time before failure: [$($StopWatch.ElapsedMilliseconds)] ms.")

        $StatusCode = 0

        if (
            $_.Exception.Response -and
            $_.Exception.Response.StatusCode
        ) {

            $StatusCode =
                [int]$_.Exception.Response.StatusCode

            Write-Verbose ("TTP status code [$StatusCode].")
        } #if
        else {
            Write-Verbose ("No HTTP status code available.")
        } #if

        return (
            :new(
                $Uri,
                $false,
                $_.Exception.Message,
                $Uri,
                $StatusCode,
                $StopWatch.ElapsedMilliseconds
            )
        )
    } #catch
} #PROCESS

END {
    Write-Verbose ("Health probe validation completed.")
} #END
} #function Test-HealthProbe