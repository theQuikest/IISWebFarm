# IISWebFarm Roadmap

## Completed ✅

### Architecture

✅ Module structure

✅ Private/

✅ Public/

✅ Classes/

✅ Tests/

✅ en-US/

✅ README.md

✅ IISWebFarm.psd1

✅ IISWebFarm.psm1

✅ Central exception hierarchy

✅ Central exit code strategy

---

### Core Classes

✅ IISWebFarmExitCode

✅ IISWebFarmException

✅ LoggingInitializationException

✅ LogRetentionException

✅ ConfigurationImportException

✅ SettingsValidationException

✅ DnsValidationException

✅ HttpsValidationException

✅ HealthProbeException

✅ WebsiteValidationException

✅ ApplicationPoolValidationException

✅ WebDeployValidationException

✅ NotificationException

✅ UnexpectedIISWebFarmException

✅ BaseResult

✅ ValidationResult

✅ IISWebFarmRequirementResult

---

### Logging Framework

✅ Initialize-ExecutionMetadata

✅ Initialize-Logging

✅ Invoke-LogRetention

✅ Write-JsonLine

✅ JsonLoggingException

---

### Configuration Framework

✅ Import-IISWebFarmSettings

✅ Test-IISWebFarmSettings

✅ Resolve-Checks

---

### Discovery Framework

✅ Resolve-WebDeployInstallation

✅ Resolve-IISWebsite

✅ Resolve-WebsiteBinding

✅ Resolve-ApplicationPool

---

### Environment Validation

✅ IISWebFarmRequirementResult

✅ Test-ModuleRequirements

✅ Bootstrap failure logging

✅ WhatIf bootstrap logging support

✅ Bootstrap logging exception handling

✅ Pester tests

---

### Validation Framework Tests

#### Exception Framework

✅ Enum uniqueness validation

✅ Inheritance validation

✅ ExitCode validation

✅ Enum type validation

✅ Message validation

✅ InnerException validation

#### Import-IISWebFarmSettings

✅ Valid PSD1 import

✅ Settings path validation

✅ Missing settings file validation

✅ Missing mail settings file validation

✅ Invalid Verify PSD1 validation

✅ Invalid Mail PSD1 validation

✅ ConfigurationImportException validation

✅ ExitCode validation

#### Resolve-Checks

✅ Pester tests

#### Write-JsonLine

✅ Pester tests

#### Test-IISWebFarmSettings

✅ Pester tests

#### Resolve-WebDeployInstallation

✅ Pester tests

#### Test-ModuleRequirements

✅ Pester tests

---

### Health Endpoint Architecture

✅ /health endpoint

✅ HTTP-only health check support

✅ HTTPS redirect handling

✅ HSTS isolation

✅ IIS redirect isolation

✅ ASP.NET redirect isolation

✅ HAProxy-proof health validation design

✅ Configurable ProbePath

✅ Configurable TimeoutSeconds

✅ Health validation architecture

---

### Documentation

✅ about_IISWebFarm

✅ about_IISWebFarmClasses

✅ about_IISWebFarmExceptions

✅ about_IISWebFarmLogging

✅ about_IISWebFarmRequirements

✅ ADR.md

✅ DesignPrinciples.md

✅ Reasoning.md

✅ Roadmap.md

---

## Sprint 1 - Validation Completion 🚧

### Health Validation

✅ HealthProbeResult

✅ Test-HealthProbe

✅ Pester tests

---

### DNS Validation

✅ DnsBindingResult

✅ Test-DnsBinding

✅ Pester tests

---

### HTTPS Validation

✅ HttpsBindingResult

✅ Get-CertificateDnsName

✅ Test-CertificateDnsName

✅ Test-HttpsBinding

✅ Pester tests

---

### Website Validation

✅ WebsiteValidationResuly

⏳ Test-WebsiteConfiguration

⏳ Pester tests

---

### Application Pool Validation

⏳ Test-ApplicationPoolConfiguration

⏳ Pester tests

---

### Web Deploy Validation

⏳ Test-WebDeploy

⏳ Pester tests

---

### Notifications

⏳ Send-Notification

⏳ Pester tests

---

### Public Commands

⏳ Verify-WebFarm

⏳ End-to-end validation workflow

⏳ Aggregated validation reporting

---

### Documentation

⏳ about_IISWebFarmExitCodes

⏳ about_Verify-WebFarm

---

## Sprint 2 - Backup 🚀

### Backup

⏳ BackupResult

⏳ Backup-WebFarm

⏳ Backup configuration classes

⏳ Pester tests

---

## Sprint 3 - Restore 🚀

### Restore

⏳ RestoreResult

⏳ Restore-WebFarm

⏳ Restore validation

⏳ Pester tests

---

## Sprint 4 - Synchronization 🚀

### Synchronization

⏳ SyncResult

⏳ Sync-WebFarm

⏳ Website synchronization

⏳ Application Pool synchronization

⏳ Binding synchronization

⏳ Web Deploy integration

⏳ Pester tests

---

## Sprint 5 - Reporting 🚀

### Reporting

⏳ HTML reports

⏳ Structured validation reports

⏳ Dashboard integrations

⏳ Trend reporting

---

## Future Considerations

⏳ Parallel validation

⏳ Scheduled validation

⏳ Configuration drift detection

⏳ Backup retention management

⏳ Centralized reporting

⏳ CI/CD integration

⏳ PowerShell 7 compatibility validation

⏳ Cross-farm comparison reporting

⏳ Additional load balancer integrations

---

# Status

## Sprint 0 (Foundation) ✅ COMPLETED

The foundation of IISWebFarm is complete:

- Architecture
- Exception Framework
- Logging Framework
- Configuration Framework
- Discovery Framework
- Environment Validation
- Documentation
- Pester Test Infrastructure

---

## Current Sprint 🚧

### Sprint 1 - Validation Completion

Primary objective:

Complete all validation functionality required to determine whether an IIS farm is healthy, consistent and ready for synchronization or recovery actions.

Recommended implementation order:

1. HealthProbeResult
2. Test-HealthProbe
3. Test-DnsBinding
4. Test-HttpsBinding
5. Test-WebsiteConfiguration
6. Test-ApplicationPoolConfiguration
7. Test-WebDeploy
8. Send-Notification
9. Verify-WebFarm

---

# Vision

IISWebFarm is intended to become a complete IIS Web Farm Management Toolkit.

The long-term goal is to provide:

- Validation
- Backup
- Restore
- Synchronization
- Drift Detection
- Reporting

for IIS environments hosting the same applications across multiple servers.

Validation is considered a foundational capability used to determine whether synchronization or corrective actions are required.

IISWebFarm uses a layered architecture consisting of:

- Resolve Functions (Discovery)
- Test Functions (Validation)
- Backup Functions (Recovery)
- Restore Functions (Recovery)
- Sync Functions (Remediation)

Resolve functions provide a reusable inventory and discovery layer used by validation, synchronization, backup and restore operations.

Test functions validate collected data and determine whether remediation or corrective action is required.

The original design target remains a highly available IIS farm consisting of two or more synchronized IIS servers capable of automated validation, recovery and operational maintenance.