class IISWebsite {
    [string]$ComputerName

    [string]$WebsiteName

    [int]$Id

    [string]$State

    [string]$PhysicalPath

    [string]$ApplicationPool

    [IISWebsiteBinding[]]$Bindings

    # Convert object to string.
    [string] ToString() {
        return $this.WebsiteName
    } #ToString
    
    # Initialize IIS website.
    IISWebsite() {
        $this.Bindings = @()
    } #constructor
} #class IISWebsite