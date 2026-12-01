function Resolve-IISApplicationPool {
<#
.SYNOPSIS
Retrieves IIS application pool information.
.DESCRIPTION
Retrieves IIS application pools from the target
server and returns strongly typed IISApplicationPool
objects.
.PARAMETER ComputerName
Target server.
.INPUTS
[String]
.OUTPUTS
[IISApplicationPool]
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
        Write-Verbose ('Initializing application pool discovery.')
    } #BEGIN

    PROCESS {
        Write-Verbose ("Retrieving application pools from [$ComputerName].")

        $ApplicationPools =
            Invoke-Command `
                -ComputerName $ComputerName `
                -ErrorAction Stop `
                -ScriptBlock {

                    Import-Module `
                        WebAdministration `
                        -ErrorAction Stop

                    Get-ChildItem `
                        IIS:\AppPools |

                    ForEach-Object {
                        [PSCustomObject]@{
                            ComputerName = $env:COMPUTERNAME

                            ApplicationPoolName = $_.Name

                            State = $_.State

                            ManagedRuntimeVersion = $_.ManagedRuntimeVersion

                            ManagedPipelineMode = $_.ManagedPipelineMode

                            StartMode = $_.StartMode

                            AutoStart = [bool]$_.AutoStart
                        }
                    } #foreach
                } #ScriptBlock

        foreach ($ApplicationPool in $ApplicationPools) {
            $Result = [IISApplicationPool]::new()

            $Result.ComputerName = $ApplicationPool.ComputerName

            $Result.ApplicationPoolName = $ApplicationPool.ApplicationPoolName

            $Result.State = $ApplicationPool.State

            # Normalize managed runtime version.
            if (
                [string]::IsNullOrWhiteSpace($ApplicationPool.ManagedRuntimeVersion)
            ) {
                $Result.ManagedRuntimeVersion = 'No Managed Code'
            }
            else {
                $Result.ManagedRuntimeVersion = $ApplicationPool.ManagedRuntimeVersion
            } #if
            
            $Result.ManagedPipelineMode = $ApplicationPool.ManagedPipelineMode

            $Result.StartMode = $ApplicationPool.StartMode

            $Result.AutoStart = $ApplicationPool.AutoStart

            Write-Verbose ("Resolved application pool [$($Result.ApplicationPoolName)].")

            $Result
        } #foreach
    } #PROCESS

    END {
        Write-Verbose ('Application pool discovery completed.')
    } #END
} #function Resolve-IISApplicationPool