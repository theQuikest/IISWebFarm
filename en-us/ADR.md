# Architectural Decision Record

Last Updated : 2026-12-02

Module Version: 1.1.0.0

---

## ADR-001

### Title

Strongly Typed Object Model

### Status

Accepted

### Decision

The module shall use PowerShell classes as the primary object model.

### Reason

Typed objects provide a stable contract between functions, tests, logs and future integrations.

### Alternatives Considered

* PSCustomObject
* Hashtable

### Rejected Because

Object structures can change without detection and provide limited validation.

---

## ADR-002

### Title

Central Exception Hierarchy

### Status

Accepted

### Decision

All module-specific failures shall inherit from IISWebFarmException.

### Reason

Provides consistent error handling and exit code mapping.

### Alternatives Considered

* Generic exceptions
* Write-Error only

### Rejected Because

Inconsistent handling complicates automation and testing.

---

## ADR-003

### Title

One Source Of Truth

### Status

Accepted

### Decision

Website configuration shall be discovered from IIS.

### Reason

Bindings already contain the authoritative configuration.

### Alternatives Considered

* Hostnames in PSD1
* Websites in PSD1
* Bindings in PSD1

### Rejected Because

Creates duplicate configuration and increases drift risk.

---

## ADR-004

### Title

Health Over Connectivity

### Status

Accepted

### Decision

Application health validation shall use dedicated health endpoints whenever available.

### Reason

Connectivity alone does not indicate service health.

### Alternatives Considered

* Ping
* TCP Port Check
* HTTP Connect Only

### Rejected Because

They cannot validate application state.

---

## ADR-005

### Title

Direct Server Validation

### Status

Accepted

### Decision

Health probes shall target individual backend servers directly.

### Reason

Load balancers may redirect traffic to another node.

### Alternatives Considered

* Public hostname
* HAProxy hostname

### Rejected Because

Results may represent another server.

---

## ADR-006

### Title

Optional JSONL Logging

### Status

Accepted

### Decision

JSONL logging shall remain optional.

### Reason

Not all environments use centralized monitoring.

### Alternatives Considered

* Mandatory JSONL logging

### Rejected Because

Introduces unnecessary complexity for smaller deployments.

---

## ADR-007

### Title

Automatic Log Retention

### Status

Accepted

### Decision

The module shall manage retention of its own logs.

### Reason

Prevent uncontrolled growth of local storage.

### Alternatives Considered

* Manual cleanup
* External cleanup task

### Rejected Because

Operational maintenance is frequently neglected.

---

## ADR-008

### Title

Configuration Through PSD1

### Status

Accepted

### Decision

Configuration shall be provided through PSD1 files.

### Reason

PSD1 is native to PowerShell and supports comments, versioning and source control.

### Alternatives Considered

* JSON
* XML
* YAML

### Rejected Because

PSD1 provides the best integration with native PowerShell tooling.

---

## ADR-009

### Title

Fail Fast

### Status

Accepted

### Decision

Configuration and structural errors shall stop execution.

### Reason

Continuing with invalid configuration often produces misleading validation results.

### Alternatives Considered

* Warning-based execution

### Rejected Because

Operators may overlook warnings and assume success.

---

## ADR-010

### Title

Web Deploy Discovery

### Status

Accepted

### Decision

Web Deploy shall be discovered through installation registry keys.

### Reason

PATH configuration is not required for proper operation.

### Alternatives Considered

* Get-Command msdeploy.exe

### Rejected Because

Depends on local PATH configuration and may produce false negatives.

---

## ADR-011

### Title

Monitoring Versus Validation

### Status

Accepted

### Decision

IISWebFarm shall distinguish between configuration validation and operational monitoring.

Validation functions determine whether IIS configuration can safely participate in backup, restore and synchronization workflows.

Operational state information may be collected and exposed but shall not automatically be treated as a validation failure.

### Reason

Operational state is environment specific.

A website, application pool or server may intentionally be stopped while still being correctly configured and suitable for backup, restore or synchronization operations.

Examples include:

* Offline Certificate Authority servers
* Disaster recovery systems
* Maintenance windows
* Staging environments
* Standby nodes

Treating operational state as a validation failure would produce false positives and could incorrectly block administrative operations.

### Alternatives Considered

* Treat all stopped resources as validation failures
* Treat all stopped resources as warnings

### Rejected Because

Operational state represents monitoring information rather than configuration validity.

Monitoring requirements differ between environments and should not be hardcoded into the validation framework.

### Consequences

Resolve functions may collect operational data including:

* Website state
* Application Pool state
* Service state

Validation functions shall focus on:

* Configuration correctness
* Synchronization suitability
* Backup suitability
* Restore suitability

Monitoring functionality shall be implemented separately from the validation framework.

---

## ADR-012

### Title

Certificates As Farm Configuration

### Status

Accepted

### Decision

IIS certificates required by HTTPS bindings shall be considered part of IIS farm configuration.

IISWebFarm shall support discovery, validation, backup, restore and synchronization of certificates as first-class farm resources.

Certificate distribution shall not depend on external certificate deployment processes being present on all IIS nodes.

### Reason

High availability environments require consistent HTTPS behavior across all nodes.

When a new IIS server is introduced into a farm, all required certificates must already exist before HTTPS bindings can be restored or synchronized.

Relying on local certificate enrollment or separate deployment tooling introduces additional prerequisites that complicate server provisioning and disaster recovery scenarios.

Treating certificates as configuration artifacts allows IISWebFarm to reproduce a functioning IIS environment from a single authoritative source.

### Background

The original design relied on external certificate automation using WinACME and a separate PowerShell deployment script.

While this approach works reliably, it introduces operational dependencies:

* A newly provisioned IIS server may not yet possess the required certificate.
* Synchronization may fail if bindings reference certificates that do not exist locally.
* Certificate deployment becomes a separate operational workflow.
* High availability behavior depends on external certificate synchronization being successful.

### Alternatives Considered

#### Independent Certificate Management

Each server manages and renews its own certificates.

#### WinACME On Every Node

Install and manage WinACME on all IIS servers.

#### External Certificate Distribution

Use external scripts or management tooling to distribute renewed certificates.

### Rejected Because

Independent certificate management may result in certificate drift between nodes.

Multiple independently renewed certificates increase operational complexity and complicate failover validation.

External synchronization introduces dependencies outside the IISWebFarm lifecycle.

Certificate availability becomes a prerequisite rather than a managed component of synchronization and recovery.

### Consequences

Certificates become part of farm configuration.

IISWebFarm may:

* Discover certificates
* Validate certificate presence
* Validate certificate consistency
* Export certificates
* Import certificates
* Restore certificates
* Synchronize certificates

IISWebFarm may install certificates in the appropriate certificate store before IIS bindings are created or synchronized.

Certificate synchronization shall support new server provisioning, disaster recovery and farm expansion scenarios.

### Security Considerations

Certificate passwords and other secrets shall not be stored in the primary IISWebFarm configuration.

Sensitive certificate information shall be stored separately from operational configuration.

Examples include:

* Dedicated Secrets.psd1 files
* Dedicated CertificateSettings.psd1 files
* Future secret management providers

### High Availability Considerations

Certificate consistency across all IIS nodes is required for predictable failover behavior.

Differences in certificate thumbprints, renewal state or certificate content may result in inconsistent client behavior during failover operations.

IISWebFarm shall treat certificate consistency as an architectural requirement for high availability.

### Future Considerations

Future certificate functionality may include:

* Certificate expiration monitoring
* Certificate trust validation
* Certificate backup
* Certificate restore
* Automatic certificate synchronization
* Certificate drift detection
* Certificate reporting
* Monitoring integration
* Grafana integration
* Wazuh integration