function Resolve-IISWebsite {
<#
.SYNOPSIS
Retrieves IIS website information.
.DESCRIPTION
Retrieves IIS website information from the target
server and returns strongly typed IISWebsite
objects.
.PARAMETER ComputerName
Target server.
.INPUTS
[String]
.OUTPUTS
[IISWebsite]
.NOTES
Author : theQuikest
Version : 1.1.0.0
Last Updated: 2026-12-01
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [string]
        $ComputerName = $env:COMPUTERNAME
    ) #param

    BEGIN {
        Write-Verbose ('Initializing website discovery.')
    } #BEGIN

    PROCESS {
        Write-Verbose ("Retrieving websites from [$ComputerName].")

        $Websites =
            Invoke-Command `
                -ComputerName $ComputerName `
                -ErrorAction Stop `
                -ScriptBlock {

                    Import-Module `
                        WebAdministration `
                        -ErrorAction Stop

                    Get-Website |
                    ForEach-Object {
                        [PSCustomObject]@{
                            ComputerName = $env:COMPUTERNAME

                            WebsiteName = $_.Name

                            Id = $_.Id

                            State = $_.State

                            PhysicalPath = $_.PhysicalPath

                            ApplicationPool = $_.ApplicationPool
                        } #PSCustomObject
                    } #foreach
                } #ScriptBlock

        foreach ($Website in $Websites) {
            $Result = [IISWebsite]::new()

            $Result.ComputerName = $Website.ComputerName

            $Result.WebsiteName = $Website.WebsiteName

            $Result.Id = $Website.Id

            $Result.State = $Website.State

            $Result.PhysicalPath = $Website.PhysicalPath

            $Result.ApplicationPool = $Website.ApplicationPool

            Write-Verbose ("Resolved website [$($Result.WebsiteName)].")

            $Result
        } #foreach
    } #PROCESS

    END {
        Write-Verbose ('Website discovery completed.')
    } #END
} #function Resolve-IISWebsite