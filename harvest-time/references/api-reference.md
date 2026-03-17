# Harvest API v2 — Quick Reference

Base URL: `https://api.harvestapp.com/v2`

Auth headers (all requests):
```
Authorization: Bearer <token>
Harvest-Account-Id: <account_id>
User-Agent: AppName (email@example.com)
```

Rate limit: 100 requests per 15 seconds. HTTP 429 with Retry-After header when exceeded.

Pagination: Default 100 per page (reports: 1000). Response includes
`page`, `total_pages`, `total_entries`, `next_page`, `previous_page`, `links`.

## Time Entries

### GET /time_entries
Params: `user_id`, `client_id`, `project_id`, `task_id`, `external_reference_id`,
`is_billed`, `is_running`, `updated_since`, `from` (YYYY-MM-DD), `to` (YYYY-MM-DD),
`page`, `per_page` (max 100)

Time Entry object:
```json
{
  "id": int,
  "spent_date": "YYYY-MM-DD",
  "hours": float,
  "rounded_hours": float,
  "notes": "string|null",
  "is_locked": bool, "is_closed": bool,
  "is_billed": bool, "is_running": bool,
  "billable": bool, "budgeted": bool,
  "billable_rate": float|null,
  "cost_rate": float|null,
  "user": { "id": int, "name": "string" },
  "client": { "id": int, "name": "string" },
  "project": { "id": int, "name": "string", "code": "string" },
  "task": { "id": int, "name": "string" },
  "user_assignment": { "id": int, "hourly_rate": float, "is_project_manager": bool },
  "task_assignment": { "id": int, "hourly_rate": float, "billable": bool },
  "invoice": { "id": int, "number": "string" } | null,
  "external_reference": object|null
}
```

## Reports (all require `from` and `to` in YYYYMMDD format, max 365 days)

### GET /reports/time/clients
Returns: `{ "results": [ { "client_id", "client_name", "total_hours", "billable_hours", "currency", "billable_amount" } ] }`

### GET /reports/time/projects
Returns: `{ "results": [ { "project_id", "project_name", "client_id", "client_name", "total_hours", "billable_hours", "currency", "billable_amount" } ] }`

### GET /reports/time/team
Returns: `{ "results": [ { "user_id", "user_name", "total_hours", "billable_hours", "currency", "billable_amount" } ] }`

### GET /reports/time/tasks
Returns: `{ "results": [ { "task_id", "task_name", "total_hours", "billable_hours", "currency", "billable_amount" } ] }`

## Projects

### GET /projects
Params: `is_active` (bool), `client_id`, `updated_since`, `page`, `per_page`
Project object includes: `id`, `name`, `code`, `is_active`, `is_billable`,
`bill_by` (People|Project|none), `budget`, `budget_by` (person|project|none),
`budget_is_monthly`, `over_budget_notification_percentage`,
`starts_on`, `ends_on`, `fee`, `hourly_rate`,
`cost_budget`, `cost_budget_include_expenses`,
`client` (id, name, currency)

## Users

### GET /users
Params: `is_active` (bool), `updated_since`, `page`, `per_page`
User object includes: `id`, `first_name`, `last_name`, `email`,
`is_contractor`, `is_active`, `weekly_capacity` (in SECONDS),
`default_hourly_rate`, `cost_rate`, `roles`, `access_roles`

NOTE: `weekly_capacity` is in seconds. 144000 = 40 hours.
Convert: hours = weekly_capacity / 3600.

## Clients

### GET /clients
Params: `is_active` (bool), `updated_since`, `page`, `per_page`
Client object: `id`, `name`, `is_active`, `currency`, `statement_key`

## Tasks

### GET /tasks
Params: `is_active` (bool), `updated_since`, `page`, `per_page`
Task object: `id`, `name`, `billable_by_default`, `default_hourly_rate`,
`is_default`, `is_active`

## Company

### GET /company
Returns: `base_uri`, `full_domain`, `name`, `is_active`,
`week_start_day`, `wants_timestamp_timers`, `time_format`,
`plan_type`, `expense_feature`, `invoice_feature`,
`approval_feature`, `clock`, `currency`, `weekly_capacity`

## Permissions

- Administrators: full access to all endpoints
- Managers: can see managed projects and assigned teammates
- Members: can only see their own time entries
- Personal Access Tokens have the `all` scope by default
