class IISWebsite {
    [string]$ComputerName

    [string]$WebsiteName

    [int]$Id

    [string]$State

    [string]$PhysicalPath

    [string]$ApplicationPool

    [IISWebsiteBinding[]]$Bindings

    # Initialize IIS website.

    IISWebsite() {
        $this.Bindings = @()
    } #constructor
} #class IISWebsite