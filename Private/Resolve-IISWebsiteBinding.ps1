function Resolve-IISWebsiteBinding {
<#
.SYNOPSIS
Retrieves IIS website bindings.
.DESCRIPTION
Retrieves all IIS website bindings from the target
server and returns strongly typed IISWebsiteBinding
objects.
.PARAMETER ComputerName
Target server.
.INPUTS
[String]
.OUTPUTS
[IISWebsiteBinding]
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
    Write-Verbose ('Initializing website binding discovery.')
} #BEGIN

PROCESS {
    $Bindings =
    Invoke-Command `
        -ComputerName $ComputerName `
        -ErrorAction Stop `
        -ScriptBlock {
            Import-Module `
                WebAdministration `
                -ErrorAction Stop

            Get-WebBinding |
            ForEach-Object {
                $Binding = $_

                $Parts = $Binding.BindingInformation.Split(':')

                [PSCustomObject]@{
                    ComputerName = $env:COMPUTERNAME

                    WebsiteName = 
                        (
                            $Binding.ItemXPath `
                            -replace ".*name='([^']+)'.*",
                            '$1'
                        )

                    Protocol = $Binding.Protocol

                    IPAddress = $Parts[0]

                    Port = [int]$Parts[1]

                    HostHeader = $Parts[2]

                    BindingInformation = $Binding.BindingInformation

                    CertificateThumbprint = $Binding.CertificateThumbprint

                    CertificateStoreName = $Binding.CertificateStoreName

                    SslFlags = [int]$Binding.SslFlags
                }
            } #foreach
        } #ScriptBlock
    
    foreach ($Binding in $Bindings) {
        $Result = [IISWebsiteBinding]::new()

        $Result.ComputerName = $Binding.ComputerName

        $Result.WebsiteName = $Binding.WebsiteName

        $Result.Protocol = $Binding.Protocol

        $Result.IPAddress = $Binding.IPAddress

        $Result.Port = $Binding.Port

        $Result.HostHeader = $Binding.HostHeader

        $Result.BindingInformation = $Binding.BindingInformation

        $Result.CertificateThumbprint = $Binding.CertificateThumbprint

        $Result.CertificateStoreName = $Binding.CertificateStoreName.ToUpperInvariant()

        $Result.SslFlags = $Binding.SslFlags

        $Result
    } #foreach
} #PROCESS

END {
    Write-Verbose ('Website binding discovery completed.')
} #END
} #function Resolve-IISWebsiteBinding