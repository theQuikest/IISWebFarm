class IISWebsiteBinding {
    [string]$ComputerName

    [string]$WebsiteName

    [string]$Protocol

    [string]$IPAddress

    [int]$Port

    [string]$HostHeader

    [string]$BindingInformation

    [string]$CertificateThumbprint

    [string]$CertificateStoreName

    [int]$SslFlags

    # Convert object to string.
    [string] ToString() {
        return $this.BindingInformation
    } #ToString
    
    # Initialize IIS website binding.
    IISWebsiteBinding() {
    } #constructor
} #class IISWebsiteBinding