# [Apply and Manage] - Handover Document

## Architecture

### Service overview

Apply and Manage provides the teacher training application journey.

Candidates apply for courses. Providers review applications and make decisions. Referees submit references. Support staff administer applications and user access.

The main entry points are:

- [Candidate interface](https://www.apply-for-teacher-training.service.gov.uk/candidate)
- [Provider interface, Manage](https://www.apply-for-teacher-training.service.gov.uk/provider)
- [Support interface](https://www.apply-for-teacher-training.service.gov.uk/support)
- [Candidate API](https://www.apply-for-teacher-training.service.gov.uk/candidate-api)
- [Register API](https://www.apply-for-teacher-training.service.gov.uk/register-api)
- [Vendor API](https://www.apply-for-teacher-training.service.gov.uk/api-docs)

The main interfaces and data flow are described in [README.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/README.md), [architecture-context.svg](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/architecture-context.svg), and [tech-architecture.svg](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/tech-architecture.svg).

### Infrastructure

The service runs in Azure subscriptions managed through the CIP tenant.

The platform uses Azure Kubernetes Service, Azure PostgreSQL, Azure Storage, Azure Key Vault, and custom domains. The resource layout is described in [azure-infrastructure.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/azure-infrastructure.md).

The main application resources are:

- Rails web pods
- Solid Queue worker pods
- Clockwork process pods
- PostgreSQL
- Azure Blob Storage
- Azure Key Vault
- AKS ingress and custom domain infrastructure

The Terraform source is under [terraform/aks](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/terraform/aks) and [terraform/custom_domains](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/terraform/custom_domains).

Resource access uses Azure groups and PIM. The access model is documented in [azure-infrastructure.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/azure-infrastructure.md) and [pim-guide.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/pim-guide.md).

### Tech stack

The application uses Ruby on Rails.

The source of truth for runtime and library dependencies is:

- [Gemfile](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/Gemfile)
- [Gemfile.lock](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/Gemfile.lock)
- [.ruby-version](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/.ruby-version)
- [.tool-versions](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/.tool-versions)
- [package.json](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/package.json)
- [yarn.lock](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/yarn.lock)
- [Dockerfile](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/Dockerfile)

The main database is PostgreSQL.

Background jobs use Solid Queue. Scheduling uses Clockwork. The scheduled definitions are in [config/clock.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/config/clock.rb).

The frontend uses GOV.UK Frontend, GOV.UK components, ViewComponent, Sass, esbuild, Stimulus, and jQuery. Frontend conventions are in [frontend.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/frontend.md).

CI uses GitHub Actions. Deployment images are stored in GitHub Container Registry.

The CI workflow is [build-and-deploy.yml](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/.github/workflows/build-and-deploy.yml).

### Decision records

Architecture decisions are recorded under [adr](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/adr).

Important decisions include:

- Rails application structure
- Initial data model
- Devise authentication
- Find data retrieval
- Enterprise API Management integration
- Vendor API extension mechanism
- Clockwork and Solid Queue
- Cookie sessions
- Diversity data storage
- Support interface security
- Course option validity
- Alerting and monitoring
- Application carrying over
- Active Storage with Azure Blob Storage
- Removing Redis and Sidekiq dependencies

### Data model

The domain model diagram is [domain-model.png](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/domain-model.png).

The source is [domain-model.mmd](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/domain-model.mmd). Regenerate it with the Rails ERD task documented in [README.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/README.md).

Application states are documented in [states.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/states.md).

Core concepts include `ApplicationForm`, `ApplicationChoice`, `ApplicationQualification`, `Provider`, `ProviderUser`, `Course`, `CourseOption`, `ApplicationReference`, and `SupportUser`.

`ApplicationChoice` course fields and their purpose are documented in [course-options.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/app_concepts/course-options.md).

The database schema is [db/schema.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/db/schema.rb).

There is no separate data dictionary in the existing documentation.

⚠ Needs to be found: A maintained field-level data dictionary. Confirm ownership and approval for any future creation.

### Third-party integrations

- Teacher Training Public API: synchronises providers, courses, and course options.
- Find: candidate entry point and course discovery.
- DfE Sign-in: provider and support authentication.
- GOV.UK One Login: candidate authentication.
- GOV.UK Notify: candidate, provider, referee, and support emails.
- HESA: reference data and qualification values.
- Get Into Teaching API: adviser sign-up integration.
- Google Maps and Postcodes.io: location lookup and geocoding.
- BigQuery: reports and analytics.
- Sentry: application error monitoring.
- Skylight: application performance monitoring.
- Azure Blob Storage: Active Storage files and database logs.
- Azure Key Vault: application secrets and environment configuration.
- StatusCake: external availability and SSL monitoring.

Integration configuration is mostly environment variables. See [environment-variables.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/environment-variables.md).

Credentials are stored in GitHub Actions secrets, Azure Key Vault, or application environment configuration.

⚠ Needs to be found: A complete integration owner and credentials register. Include service account owners, escalation contacts, renewal dates, and secret locations.

## API

### Public and internal APIs

The service exposes three documented APIs:

- Candidate API
- Register API
- Vendor API

The overview is [apply-apis.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/apply-apis.md).

API routes are under [config/routes/api](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/config/routes/api).

OpenAPI specifications and generated API documentation are served by the Rails application. The source of truth for API presenters and changes is [app/lib/vendor_api](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/app/lib/vendor_api).

Candidate API authentication uses `ServiceAPIUser`.

Register API authentication uses `ServiceAPIUser`.

Vendor API authentication uses `VendorAPIToken`.

Provider users manage their own Vendor API tokens in the Manage organisational settings.

### API versioning strategy

The Vendor API uses minor and patch versions.

Pre-release versions use a `pre` suffix. Pre-release versions are not available in production.

Version definitions are in [app/lib/vendor_api.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/app/lib/vendor_api.rb).

The release process is in [versioning_vendor_api.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/versioning_vendor_api.md).

API release notes are in [docs/development/versioning_vendor_api.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/versioning_vendor_api.md).

### API rate limiting

Vendor API requests to `/api/v1` are limited by client IP.

The limit is 120 requests per minute. The setting and implementation are in [config/initializers/rack_attack.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/config/initializers/rack_attack.rb).

⚠ Needs to be found: Platform and CDN rate limiting outside the application. Check Azure Front Door configuration and the [custom domains Terraform](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/terraform/custom_domains).

## Environments

### Environment list

| Environment | URL | Purpose | AKS namespace |
| --- | --- | --- | --- |
| Production | [www.apply-for-teacher-training.service.gov.uk](https://www.apply-for-teacher-training.service.gov.uk) | Public candidate, provider, and support service | `bat-production` |
| Sandbox | [sandbox.apply-for-teacher-training.service.gov.uk](https://sandbox.apply-for-teacher-training.service.gov.uk) | Demo environment for software vendors | `bat-production` |
| Staging | [staging.apply-for-teacher-training.service.gov.uk](https://staging.apply-for-teacher-training.service.gov.uk) | Internal deploy testing | `bat-staging` |
| QA | [qa.apply-for-teacher-training.service.gov.uk](https://qa.apply-for-teacher-training.service.gov.uk) | Internal testing | `bat-qa` |
| Review | Short-lived PR environment | PR validation | PR-specific namespace |

The environment summary is in [README.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/README.md).

DfE Sign-in Test is used by development and QA. DfE Sign-in Production is used by staging, sandbox, and production. See [dfe-sign-in.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/dfe-sign-in.md).

### Terraform and infrastructure configuration

AKS and application infrastructure are configured under [terraform/aks](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/terraform/aks).

Custom domains and Azure Front Door are configured under [terraform/custom_domains](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/terraform/custom_domains).

Environment variable values are managed in Azure Key Vault and passed into pods during deployment. GitHub Actions secrets hold repository-level workflow values.

### Environment promotion process

Changes enter through pull requests targeting `main`.

A pull request with the `deploy` label creates a review app.

A merge or push to `main` triggers build, test, and deployment.

Continuous deployment includes all environments. Deployments use rolling updates.

The code and database schema must work across both old and new application versions during deployment.

Do not commit application code and a migration in the same deployment.

The deployment process is in [deployment.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/deployment.md).

## Deployment

### CI/CD pipeline

[build-and-deploy.yml](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/.github/workflows/build-and-deploy.yml) builds Docker images and runs lint and test matrices.

The workflow runs for pushes to `main` and pull requests targeting `main`.

Pull requests with the `deploy` label create review apps.

The build workflow creates the Docker image tag. The deploy workflow applies that commit to selected environments.

Manual deployment is documented in [manual-deployment.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/manual-deployment.md).

### Container build

The container definition is [Dockerfile](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/Dockerfile).

The container build has separate stages for gems and Node modules, compiled assets, and the production runtime.

The production image runs database migrations that tolerate concurrent migration exceptions, then starts Puma.

Images are published to GitHub Container Registry.

### Rollback

Manual deploy can select an earlier commit SHA.

The rollback procedure is in [manual-deployment.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/manual-deployment.md).

Database rollbacks need separate handling because application migrations must remain compatible between rolling deployments.

⚠ Needs to be found: A documented database rollback decision tree. Include when to restore, when to run a reverse migration, and when to leave the schema unchanged.

### Deployment frequency and schedule

⚠ Needs to be found: The recorded expected deployment frequency and release windows. Continuous deployment is documented. Confirm whether the team has a release freeze or scheduled release process.

## Operations

### Monitoring

- Sentry: application and worker errors
- Skylight: Rails performance
- Grafana: Kubernetes pod and resource monitoring
- StatusCake: uptime and SSL monitoring
- Azure monitoring: PostgreSQL memory, CPU, and storage alerts
- Azure Front Door: latency and HTTP 5xx alerts
- GitHub Actions: build, test, and infrastructure validation

The Sentry project is [DfE Teacher Services in Sentry](https://dfe-teacher-services.sentry.io/issues/?project=1765973).

The Skylight dashboard is [Apply Skylight](https://www.skylight.io/app/applications/t8bEzG0cuIkd).

The Grafana pod dashboard used in the support playbook is [Kubernetes views pods](https://grafana.teacherservices.cloud/d/k8s_views_pods/kubernetes-views-pods?orgId=1&var-datasource=P5DCFC7561CCDE821&var-cluster=prometheus&var-namespace=bat-production&var-deployment=apply-production&var-pod=All&var-resolution=30s).

Performance monitoring configuration is in [performance-monitoring.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/performance-monitoring.md).

Alert Terraform is in [aks-alerting.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/aks-alerting.md).

### Healthcheck endpoints

The Rails routes expose:

- `/check`
- `/check/version`
- `/metrics`

The route definitions are in [config/routes.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/config/routes.rb).

Health checks include a GOV.UK Notify check and a simulated failure check. The source is [lib/healthchecks](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/lib/healthchecks).

### Background jobs

Solid Queue uses PostgreSQL as the job backend.

Queues are:

- `high_priority`
- `default`
- `low_priority`
- `mailers`
- `big_query`

The queue configuration is [config/queue.yml](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/config/queue.yml).

Scheduled jobs are declared in [config/clock.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/config/clock.rb).

Key job groups include:

- Teacher Training Public API course and provider sync
- Reference chasing
- Stale application processing
- Session and token cleanup
- Candidate and provider email chasers
- Recruitment cycle end-of-cycle work
- Monthly statistics and reports
- BigQuery entity checks
- Duplicate match checks
- Recruitment performance reports

Mission Control Jobs is available as an application dependency. Confirm the deployed route and access process.

⚠ Needs to be found: An owned queue dashboard and run-book for stuck jobs, retries, dead jobs, and replay procedures.

### Periodic activities

Recruitment cycle timetables control end-of-cycle and new-cycle activity.

The timetable documentation is [recruitment-cycle-timetables.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/app_concepts/recruitment-cycle-timetables.md).

Data migration services are in [app/services/data_migrations](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/app/services/data_migrations). The run process is documented in [data-migrations.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/data-migrations.md).

Annual recruitment cycle changes include provider sync, recruitment timetables, seed data, and end-of-cycle workers.

### User access and permissions

Candidate accounts use GOV.UK One Login.

Provider users use DfE Sign-in.

Support users use DfE Sign-in or a development bypass.

Provider permissions are configured at user level and organisation level.

Support users can perform support actions without restrictions.

Permission details are in [permissions.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/permissions.md).

Provider and support setup is in [developer-setup.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/developer-setup.md).

### Authentication

Provider and support authentication uses DfE Sign-in.

Candidate authentication uses GOV.UK One Login.

The development bypasses `BYPASS_DFE_SIGN_IN=true` and `/auth/developer` are not normal production authentication methods.

Session implementation decisions are in [adr/0010-cookie-sessions.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/adr/0010-cookie-sessions.md).

⚠ Needs to be found: An authentication fallback and account recovery escalation process for provider, support, and candidate users. Existing support playbook sections cover one-off account recovery but not the full incident process.

### BI and reporting

Reports are generated from PostgreSQL and BigQuery.

The service uses DfE Analytics and Airbyte. BigQuery reports include monthly ITT reporting and recruitment performance reports.

The overview is [bigquery_and_reports.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/bigquery_and_reports.md).

BigQuery authentication uses Workload Identity Federation. The setup is [workload_identity_federation.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/workload_identity_federation.md).

BigQuery cannot be queried directly from a local machine.

### Alert configuration

PostgreSQL, Azure Front Door, CDN, CPU, memory, storage, and latency alert thresholds are managed in Terraform.

The configuration guide is [aks-alerting.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/aks-alerting.md).

Alert action groups exist for each subscription.

⚠ Needs to be found: The complete alert destination list and incident ownership for each alert. Confirm who receives and acknowledges pages and emails.

### Non-functional requirements and SLAs

⚠ Needs to be found: Documented availability, performance, support, and recovery targets.

## Run-books

### Local development setup

The setup guide is [developer-setup.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/developer-setup.md).

The usual local setup is:

1. Install runtime dependencies listed in [.tool-versions](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/.tool-versions).
2. Run `bin/setup`.
3. Start the service with `bin/dev`.
4. Use PostgreSQL locally or through Docker Compose.
5. Use the Rails development console and support user setup where needed.

The local process list is [Procfile.dev](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/Procfile.dev).

It starts Puma, Solid Queue, Clockwork, Caddy, CSS compilation, and JavaScript compilation.

Developer onboarding is [developer-onboarding.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/developer-onboarding.md).

### Support playbook

The support team operates from a Trello board and a weekly handover.

The support purpose and handover process are in [support.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/support.md).

The support dev role monitors Slack and vendor channels, reviews Sentry, resolves support cards, and performs approved production-data changes.

The detailed support actions are in [support_playbook.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/support_playbook.md).

Existing procedures include:

- Resending and re-adding referees
- Unlocking application sections
- Updating work experience and qualifications
- Updating personal statements
- Changing courses and locations
- Confirming deferrals
- Changing offers and application states
- Withdrawing or reverting applications
- Redacting or deleting candidates
- Managing provider users and permissions
- Candidate login and email recovery
- Updating old recruitment cycle data
- Investigating slow service
- Creating duplicate match records
- Adding recruitment cycles
- Updating unconfirmed vendors

Production data changes should add an `audit_comment` and the Zendesk ticket URL.

### Infrastructure operations

AKS commands and PIM steps are in [aks-cheatsheet.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/aks-cheatsheet.md).

Common operations include:

- Listing namespaces, deployments, pods, and logs
- Opening a pod shell
- Scaling deployments
- Running Rails tasks
- Connecting to PostgreSQL
- Running manual deployments

The Make targets are the quickest entry point for repeatable environment operations.

⚠ Needs to be found: A current Azure CLI and kubectl login cheat sheet that accounts for the latest tool versions and PIM process.

### On-call procedures

⚠ Needs to be found: The on-call rota, primary and secondary responders, escalation path, and paging policy.

## Incident management

### Incident process

⚠ Needs to be found: A step-by-step incident process. Include severity levels, incident start, stakeholder roles, evidence capture, mitigation, customer communication, and resolution.

### Known recurring errors at time of handover

Existing support documentation records recurring administrative cases. These are not confirmed incident data.

The support playbook should be checked for current cases, especially:

- Incomplete references
- Application section unlock requests
- Candidate, provider, and referee account issues
- Course or location changes
- Offer state changes
- Old cycle updates
- Slow database queries
- Unconfirmed vendor records

The source is [support_playbook.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/support_playbook.md).

⚠ Needs to be found: A current list of confirmed production incidents and recurring technical faults with links to incident records.

### Incident communication templates

⚠ Needs to be found: Incident templates for Slack, status pages, candidate support, provider support, vendor support, and final incident summaries.

### Post-incident review process

⚠ Needs to be found: Post-incident review owners, required timeline, review template, action tracking, and publication process.

## Troubleshooting

### Debug tools

- Sentry for exceptions and candidate, provider, and support context
- Skylight for performance and query timing
- Grafana for Kubernetes CPU and memory
- Rails logs and pod logs
- PostgreSQL logs
- `kubectl` for pods and deployments
- Rails console for controlled support operations
- Mission Control Jobs for Solid Queue
- Browser developer tools for frontend issues

Useful sources are [aks-cheatsheet.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/aks-cheatsheet.md), [performance-monitoring.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/performance-monitoring.md), and [support_playbook.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/support_playbook.md).

### Common issues and resolutions

Slow service:

Use Grafana for pod resource spikes.

Use PostgreSQL query checks in [support_playbook.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/support_playbook.md).

Application failures:

Check Sentry.

Check `/check`, `/check/version`, pod logs, and the worker queue.

Deployment failures:

Check GitHub Actions.

Review the build and deploy workflow.

Use manual deploy only after the image has completed build and test stages.

Database restore issues:

Use [database-restore.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/database-restore.md).

Check PIM elevation and network firewall rules.

Authentication issues:

Check DfE Sign-in or GOV.UK One Login configuration.

Check the relevant issuer and callback URLs in [dfe-sign-in.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/dfe-sign-in.md).

⚠ Needs to be found: A measured troubleshooting matrix for the top known production failures. Include symptoms, alerts, first checks, safe actions, escalation, and rollback.

## Disaster recovery

### Database backup

Azure PostgreSQL provides automated backups.

Production retains backups for up to 35 days.

Other environments retain backups for seven days.

This is documented in [database-restore.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/database-restore.md).

Database backup workflows also exist under [.github/workflows](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/.github/workflows).

⚠ Needs to be found: Confirm the final source of truth for backup type, retention, schedule, geographic copy, and encryption.

### Restore procedures

The existing procedure restores PostgreSQL to a new server.

It then whitelists client access, dumps the restored server, restores to the original server, verifies the result, and removes temporary access and the restored server.

The procedure is [database-restore.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/database-restore.md).

Server loss and server corruption have partial procedures. Test and production PIM elevation is required.

⚠ Needs to be found: A restore procedure for complete subscription loss, wrong-region recovery, AKS loss, Key Vault loss, and lost DNS or custom domains.

### Last DR test date

⚠ Needs to be found: Record the last restore or disaster recovery test date, test scope, result, and evidence.

### Recovery time and recovery point objectives

⚠ Needs to be found: Approved RTO and RPO values.

The existing PostgreSQL restore estimate is approximately ten to fifteen minutes for restoring the database server. This is not a recovery objective.

## Security

### Vulnerability scanning

Brakeman runs in CI and checks for Rails security vulnerabilities.

The workflow also builds Docker images and invokes Snyk against the image build.

The process is in [build-and-deploy.yml](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/.github/workflows/build-and-deploy.yml).

Brakeman is documented in [brakeman.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/brakeman.md).

Local and CI dependencies should be reviewed through Dependabot and GitHub security alerts.

### SBOM

⚠ Needs to be found: The approved SBOM format, generation process, retention location, and whether it is produced for every release.

### Secret management

Application runtime secrets are stored in Azure Key Vault.

GitHub Actions secrets are used for workflow credentials.

Environment variable handling is documented in [environment-variables.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/infra/environment-variables.md).

The production dump is redacted. The redaction design is [ADR 25](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/adr/0025-protecting-personal-data-in-production-dump.md).

Do not commit real secrets. Use redacted and synthetic values in fixtures and local setup.

### Security posture

Security controls include:

- PIM-controlled Azure access
- DfE Sign-in for provider and support users
- GOV.UK One Login for candidates
- Provider permission checks at user and organisation level
- Restricted support interface access
- Brakeman CI checks
- Docker image scanning
- Audit comments for production data changes
- Sanitised production database copies
- Active Storage with Azure Blob Storage

Support interface security decisions are in [ADR 12](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/adr/0012-extra-security-for-support.md).

Sensitive data storage decisions are in [ADR 11](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/adr/0011-storing-diversity-data.md).

⚠ Needs to be found: A current security assessment, penetration test evidence, threat model, and known security exceptions.

### Data sharing agreements

⚠ Needs to be found: A register of data sharing agreements and data processing agreements for Find, Register, GOV.UK Notify, DfE Sign-in, GOV.UK One Login, HESA, Get Into Teaching, and other integrations.

## ✦ Recruitment cycle operations

Recruitment cycle dates are held in timetables.

The update process is in [recruitment-cycle-timetables.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/app_concepts/recruitment-cycle-timetables.md).

The support playbook also documents adding a new recruitment cycle. The process includes updating timetables in QA and sandbox, then updating seed data for development, test, and review environments.

Key end-of-cycle code is in [app/lib/end_of_cycle](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/app/lib/end_of_cycle) and [config/clock.rb](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/config/clock.rb).

## ✦ Application and course domain concepts

Apply has detailed model and wizard documentation.

Important concepts include:

- Application choice course options
- Editable and non-editable application sections
- Candidate work history
- Qualifications and HESA values
- Reasons for rejection
- Structured rejection reason JSON
- Teacher Training API synchronisation
- Geocoding
- Recruitment performance reports

See [app_concepts](https://github.com/DFE-Digital/apply-for-teacher-training/tree/main/docs/app_concepts) for the domain documentation.

Application state transitions are in [states.md](https://github.com/DFE-Digital/apply-for-teacher-training/blob/main/docs/development/states.md).
