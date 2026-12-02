class IISApplicationPool {
    [string]$ComputerName

    [string]$ApplicationPoolName

    [string]$State

    [string]$ManagedRuntimeVersion

    [string]$ManagedPipelineMode

    [string]$StartMode

    [bool]$AutoStart

    # Convert object to string.
    [string] ToString() {
        return $this.ApplicationPoolName
    } #ToString
    
    # Initialize IIS application pool.
    IISApplicationPool() {
    } #constructor
} #class IISApplicationPool