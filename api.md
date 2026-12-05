# API and Backend Scope

## Current status: Out of scope

No backend, server, remote database, API client, API integration, cloud sync or remote authentication is to be built in the current phase.

The mobile app must store data locally and support core workflows offline.

Do not create:
- REST or GraphQL endpoints.
- API clients.
- Mock remote services.
- Remote authentication.
- Sync queues or conflict-resolution machinery.
- Cloud database schemas.

## Future phase placeholder

When the product owner explicitly starts the cloud/API phase, plan:
- User identity and account linking.
- API contracts and versioning.
- Cloud data model and ownership.
- Device identity and stable cross-device IDs.
- Sync direction and deletion semantics.
- Conflict resolution.
- Offline changes and retry behaviour.
- Authentication, authorization and privacy.
- Backup/export/restore strategy.

This section is a future planning checklist only, not permission to implement these capabilities now.
