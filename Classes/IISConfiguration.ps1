class IISConfiguration {
    [string]$ComputerName

    [IISWebsite[]]$Websites

    [IISWebsiteBinding[]]$Bindings

    [IISApplicationPool[]]$ApplicationPools

    # Convert object to string.
    [string] ToString() {
        return $this.ComputerName
    } #ToString

    IISConfiguration() {
        $this.Websites = [IISWebsite[]]@()

        $this.Bindings = [IISWebsiteBinding[]]@()

        $this.ApplicationPools = [IISApplicationPool[]]@()
    } #constructor
} #class