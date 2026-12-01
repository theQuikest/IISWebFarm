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

    # Initialize IIS website binding.
    IISWebsiteBinding() {
    } #constructor
} #class IISWebsiteBinding