class HttpsBindingResult : ValidationResult {
    [string]$Uri

    [string]$CertificateSubject

    [string]$CertificateThumbprint

    [datetime]$NotBefore

    [datetime]$NotAfter

    [int]$DaysRemaining

    HttpsBindingResult(
        [string]$Target,

        [bool]$Success,

        [string]$Message,

        [string]$Uri,

        [string]$CertificateSubject,

        [string]$CertificateThumbprint,

        [Nullable[datetime]]$NotBefore,

        [Nullable[datetime]]$NotAfter,

        [int]$DaysRemaining
    ) : base(
        'HttpsBinding',

        $Target,

        $Success,

        $Message
    ) {
        $this.Uri =
            $Uri

        $this.CertificateSubject =
            $CertificateSubject

        $this.CertificateThumbprint =
            $CertificateThumbprint

        $this.NotBefore =
            $NotBefore

        $this.NotAfter =
            $NotAfter

        $this.DaysRemaining =
            $DaysRemaining
    } #constructor

    [hashtable] ToHashtable() {
        $Result =
            ([BaseResult]$this).ToHashtable()

        $Result.Uri =
            $this.Uri

        $Result.CertificateSubject =
            $this.CertificateSubject

        $Result.CertificateThumbprint =
            $this.CertificateThumbprint

        $Result.NotBefore =
            $this.NotBefore

        $Result.NotAfter =
            $this.NotAfter

        $Result.DaysRemaining =
            $this.DaysRemaining

        return $Result
    } #ToHashtable
} #class HttpsBindingResult