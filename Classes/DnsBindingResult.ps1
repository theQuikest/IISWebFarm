class DnsBindingResult : ValidationResult {
    [string]$HostName

    [string[]]$ExpectedAddresses

    [string[]]$ResolvedAddresses

    DnsBindingResult(
        [string]$Target,

        [bool]$Success,

        [string]$Message,

        [string]$HostName,

        [string[]]$ExpectedAddresses,

        [string[]]$ResolvedAddresses
    ) : base(
        'DnsBinding',

        $Target,

        $Success,

        $Message
    ) {
        $this.HostName =
            $HostName

        $this.ExpectedAddresses =
            $ExpectedAddresses

        $this.ResolvedAddresses =
            $ResolvedAddresses
    } #constructor

    [hashtable] ToHashtable() {
        $Result =
            ([BaseResult]$this).ToHashtable()

        $Result.HostName =
            $this.HostName

        $Result.ExpectedAddresses =
            $this.ExpectedAddresses

        $Result.ResolvedAddresses =
            $this.ResolvedAddresses

        return $Result
    } #ToHashtable
} #class DnsBindingResult