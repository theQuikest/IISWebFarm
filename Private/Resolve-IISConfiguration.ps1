function Resolve-IISConfiguration {
<#
.SYNOPSIS
Retrieves IIS configuration.
.DESCRIPTION
Retrieves IIS websites, bindings and application
pools and combines them into a single strongly
typed IISConfiguration object.
.PARAMETER ComputerName
Target server.
.INPUTS
[String]
.OUTPUTS
[IISConfiguration]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-02
#>

[CmdletBinding()]
    param (
        [Parameter()]
        [string]
        $ComputerName =
            $env:COMPUTERNAME
    ) #param

    BEGIN {
        Write-Verbose ('Initializing IIS configuration discovery.')
    } #BEGIN

    PROCESS {
        Write-Verbose ("Retrieving websites from [$ComputerName].")

        $Websites =
            Resolve-IISWebsite `
                -ComputerName $ComputerName

        Write-Verbose ("Retrieving bindings from [$ComputerName].")

        $Bindings =
            Resolve-IISWebsiteBinding `
                -ComputerName $ComputerName

        Write-Verbose ("Retrieving application pools from [$ComputerName].")

        $ApplicationPools =
            Resolve-IISApplicationPool `
                -ComputerName $ComputerName

        # Attach bindings and application pools
        # to each website.
        foreach ($Website in $Websites) {
            Write-Verbose ("Building website object [$($Website.WebsiteName)].")

            $Website.Bindings =
                @(
                    $Bindings |
                    Where-Object {
                        $_.WebsiteName -eq
                        $Website.WebsiteName
                    }
                )

            $ApplicationPool =
                $ApplicationPools |
                Where-Object {
                    $_.ApplicationPoolName -eq
                    $Website.ApplicationPool
                } |
                Select-Object -First 1

            if ($null -ne $ApplicationPool) {
                $Website.ApplicationPool =
                    $ApplicationPool
            } #if
        } #foreach

        $Result =[IISConfiguration]::new()

        $Result.ComputerName = $ComputerName

        $Result.Websites = $Websites

        $Result.Bindings = $Bindings

        $Result.ApplicationPools = $ApplicationPools

        Write-Verbose ("Resolved [$($Websites.Count)] website(s).")

        Write-Verbose ("Resolved [$($Bindings.Count)] binding(s).")

        Write-Verbose ("Resolved [$($ApplicationPools.Count)] .")

        return $Result
    } #PROCESS

    END {
        Write-Verbose ('IIS configuration discovery completed.')
    } #END
} #function Resolve-IISConfiguration