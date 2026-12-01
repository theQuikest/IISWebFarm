class WebsiteValidationResult : ValidationResult {
    [string]$WebsiteName

    [string]$PhysicalPath

    [string]$State

    [string[]]$Bindings

    [string]$ApplicationPool

    # Initialize website validation result.
    WebsiteValidationResult(
        [string]$Target,

        [bool]$Success,

        [string]$Message,

        [string]$WebsiteName,

        [string]$PhysicalPath,

        [string]$State,

        [string[]]$Bindings,

        [string]$ApplicationPool
    ) : base(
        'WebsiteConfiguration',

        $Target,

        $Success,

        $Message
    ) {
        $this.WebsiteName =
            $WebsiteName

        $this.PhysicalPath =
            $PhysicalPath

        $this.State =
            $State

        $this.Bindings =
            $Bindings

        $this.ApplicationPool =
            $ApplicationPool
    } #constructor

    # Convert result to hashtable.
    [hashtable] ToHashtable() {
        $Result =
            ([BaseResult]$this).ToHashtable()

        $Result.WebsiteName =
            $this.WebsiteName

        $Result.PhysicalPath =
            $this.PhysicalPath

        $Result.State =
            $this.State

        $Result.Bindings =
            $this.Bindings

        $Result.ApplicationPool =
            $this.ApplicationPool

        return $Result
    } #ToHashtable
} #class WebsiteValidationResult