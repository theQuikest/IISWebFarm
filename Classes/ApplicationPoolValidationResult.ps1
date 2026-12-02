class ApplicationPoolValidationResult :
    ValidationResult {
    [string]$ApplicationPoolName

    [string]$State

    [string]$ManagedRuntimeVersion

    [string]$ManagedPipelineMode

    [string]$StartMode

    [bool]$AutoStart

    # Initialize application pool validation result.
    ApplicationPoolValidationResult(
        [string]$Target,

        [bool]$Success,

        [string]$Message,

        [string]$ApplicationPoolName,

        [string]$State,

        [string]$ManagedRuntimeVersion,

        [string]$ManagedPipelineMode,

        [string]$StartMode,

        [bool]$AutoStart
    ) : base(
        'ApplicationPoolConfiguration',

        $Target,

        $Success,

        $Message
    ) {
        $this.ApplicationPoolName = $ApplicationPoolName

        $this.State = $State

        $this.ManagedRuntimeVersion = $ManagedRuntimeVersion

        $this.ManagedPipelineMode = $ManagedPipelineMode

        $this.StartMode = $StartMode

        $this.AutoStart = $AutoStart
    } #constructor

    # Convert result to hashtable.
    [hashtable] ToHashtable() {
        $Result = ([BaseResult]$this).ToHashtable()

        $Result.ApplicationPoolName = $this.ApplicationPoolName

        $Result.State = $this.State

        $Result.ManagedRuntimeVersion = $this.ManagedRuntimeVersion

        $Result.ManagedPipelineMode = $this.ManagedPipelineMode

        $Result.StartMode = $this.StartMode

        $Result.AutoStart = $this.AutoStart

        return $Result
    } #ToHashtable
} #class ApplicationPoolValidationResult