## Authentication and authorization

**Authentication verifies identity. Authorization decides whether an actor may perform an action on a resource.**

A missing credential on a protected endpoint typically calls for HTTP 401 with a challenge. If the server understands the request but forbids the action, it can return 403.

**Example.** Anna has signed in to company A. Her membership there gives her no access to company B’s invoices.

## RBAC and ABAC

**RBAC grants permissions through roles. ABAC evaluates attributes of the actor, resource, action, and environment.**

Model memberships and roles within each tenant. Connect roles to a permission catalog through `role_permissions`. Use foreign keys that include the tenant identifier to prevent a membership in one company from receiving a role in another.

**Example.** One role lets Anna approve up to €1,000. Another lets her read invoices up to €10,000. She cannot approve €4,000. A single assignment must grant both the requested action and a sufficient limit.

## Policy Objects

**A policy object evaluates access. A policy scope restricts the visible collection.**

Pundit exposes policy methods and an explicit `Scope`. CanCanCan builds `accessible_by` from rules it can express in SQL. Policies can run in background jobs too. Pundit’s `verify_authorized` and `verify_policy_scoped` can flag missing checks.

**Example.** Load grants once for a user and company when listing invoices. Look up individual invoices in that same visible scope. A job should recheck authorization before acting because an administrator may have revoked the role since enqueueing.

[Pundit](https://github.com/varvet/pundit) · [CanCanCan](https://github.com/CanCanCommunity/cancancan)

## Session, JWT, and Webhook Signatures

**A session links a request to an authenticated user. A signed JWT protects its claims. A webhook signature authenticates the payload under the sender's signing contract.**

A cookie session identifies the browser user. For a JWT, check the signature against the permitted algorithm and validate applicable claims including expiration, issuer and audience. A signed token covers its claims. Authenticating a webhook body requires the sender’s payload verification procedure.

**Example.** A user reads an invoice through a session or valid token. A payment provider sends a separate notification. Verify the signature over the original request body according to the provider’s contract, check the time window and deduplicate by event ID. Apply the tenant and action policy to the authenticated sender.
