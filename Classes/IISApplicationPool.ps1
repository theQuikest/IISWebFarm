class IISApplicationPool {
    [string]$ComputerName

    [string]$ApplicationPoolName

    [string]$State

    [string]$ManagedRuntimeVersion

    [string]$ManagedPipelineMode

    [string]$StartMode

    [bool]$AutoStart

    # Initialize IIS application pool.
    IISApplicationPool() {
    } #constructor
} #class IISApplicationPool