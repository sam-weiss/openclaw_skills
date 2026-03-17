---
name: harvest-time
description: >
  Read-only access to Harvest time tracking data including time entries,
  time reports by client/project/team/task, projects, users, clients,
  and company info via the Harvest API v2. Use this skill whenever the
  user asks about tracked hours, billable hours, team utilization,
  project hours, time reports, who worked on what, labor costs,
  billable vs non-billable time, client profitability, or any Harvest
  time tracking data. Also use for weekly/monthly time summaries,
  team workload analysis, and project budget tracking. Triggers on:
  "hours", "time entries", "time tracked", "Harvest", "billable",
  "utilization", "team hours", "project hours", "who worked on",
  "labor cost", "timesheet", "time report".
metadata:
  openclaw:
    requires:
      env:
        - HARVEST_ACCESS_TOKEN
        - HARVEST_ACCOUNT_ID
      bins:
        - curl
        - jq
---

# Harvest Time Tracking Skill

## Overview

This skill provides read-only access to Harvest time tracking data.
It uses the Harvest REST API v2 with a Personal Access Token. All
scripts output JSON which you should parse and summarize for the user.

**IMPORTANT RULES:**
- This is READ ONLY — never attempt to create, update, or delete
  time entries, projects, or any other data
- NEVER log or display the API token
- When showing user data, focus on names, hours, projects, and
  billable amounts — not email addresses or internal IDs unless asked
- Harvest rate limits at 100 requests per 15 seconds — space out
  rapid calls if doing bulk operations

## Environment Setup

Two environment variables must be set in openclaw.json:

- `HARVEST_ACCESS_TOKEN` — A Personal Access Token from Harvest ID.
  Generate at: https://id.getharvest.com/developers
  (Click "Create New Personal Access Token")

- `HARVEST_ACCOUNT_ID` — Your Harvest account ID, shown on the same
  page where you create the token.

## Authentication Details

All Harvest API v2 requests require three headers:
```
Authorization: Bearer $HARVEST_ACCESS_TOKEN
Harvest-Account-Id: $HARVEST_ACCOUNT_ID
User-Agent: OpenClawCFO (user@example.com)
```

The User-Agent header is REQUIRED by Harvest. It should contain
an app name and contact email. The scripts use a default value
but the user can customize it via the HARVEST_USER_AGENT env var.

## Available Scripts

All scripts are in the `scripts/` directory. They read
`HARVEST_ACCESS_TOKEN` and `HARVEST_ACCOUNT_ID` from the environment.
All output JSON to stdout.

### harvest_time_entries.sh [options]

Fetches individual time entries with optional filtering.

```bash
# All time entries from the last 30 days (default)
bash scripts/harvest_time_entries.sh

# Time entries in a date range
bash scripts/harvest_time_entries.sh --from 2026-01-01 --to 2026-01-31

# Filter by user
bash scripts/harvest_time_entries.sh --user-id 12345

# Filter by project
bash scripts/harvest_time_entries.sh --project-id 67890

# Filter by client
bash scripts/harvest_time_entries.sh --client-id 11111

# Only billable entries
bash scripts/harvest_time_entries.sh --is-billable true

# Only running timers
bash scripts/harvest_time_entries.sh --is-running true

# Combine filters
bash scripts/harvest_time_entries.sh --from 2026-03-01 --to 2026-03-16 --user-id 12345 --is-billable true
```

Returns: Object with `time_entries` array. Each entry has:
`id`, `spent_date`, `hours`, `rounded_hours`, `notes`,
`is_locked`, `is_closed`, `is_billed`, `is_running`, `billable`,
`billable_rate`, `cost_rate`,
`user` (id, name), `client` (id, name),
`project` (id, name, code), `task` (id, name),
`user_assignment` (hourly_rate, is_project_manager),
`task_assignment` (hourly_rate, billable).

Use this for: detailed time entry lookup, per-person audits,
checking what's currently running, finding unbilled time.

**Pagination:** The script handles pagination automatically (100
per page max from Harvest). For very large result sets, suggest
the user narrow the date range.

### harvest_report_clients.sh --from YYYYMMDD --to YYYYMMDD

Aggregated time report grouped by client.

```bash
bash scripts/harvest_report_clients.sh --from 20260101 --to 20260316
```

Returns: Array of `{ client_id, client_name, total_hours,
billable_hours, currency, billable_amount }`.

**IMPORTANT:** Both `--from` and `--to` are REQUIRED for all report
endpoints. Date format is YYYYMMDD (no dashes). Max range is 365 days.

Use this for: "Which clients are we spending the most time on?",
"How much billable time per client this quarter?"

### harvest_report_projects.sh --from YYYYMMDD --to YYYYMMDD

Aggregated time report grouped by project.

```bash
bash scripts/harvest_report_projects.sh --from 20260101 --to 20260316
```

Returns: Array of `{ project_id, project_name, client_id,
client_name, total_hours, billable_hours, currency, billable_amount }`.

Use this for: "How many hours on each project?", "Which projects
are over budget?", "Project profitability analysis."

### harvest_report_team.sh --from YYYYMMDD --to YYYYMMDD

Aggregated time report grouped by team member.

```bash
bash scripts/harvest_report_team.sh --from 20260101 --to 20260316
```

Returns: Array of `{ user_id, user_name, total_hours,
billable_hours, currency, billable_amount }`.

Use this for: "Team utilization report", "Who logged the most
hours?", "Billable hours per team member."

### harvest_report_tasks.sh --from YYYYMMDD --to YYYYMMDD

Aggregated time report grouped by task type.

```bash
bash scripts/harvest_report_tasks.sh --from 20260101 --to 20260316
```

Returns: Array of `{ task_id, task_name, total_hours,
billable_hours, currency, billable_amount }`.

Use this for: "How much time on development vs. design vs. meetings?"

### harvest_projects.sh

Lists all projects (active by default).

```bash
# Active projects only (default)
bash scripts/harvest_projects.sh

# All projects including archived
bash scripts/harvest_projects.sh --is-active false
```

Returns: Array of projects with `id`, `name`, `code`, `is_active`,
`is_billable`, `bill_by`, `budget`, `budget_by`,
`budget_is_monthly`, `over_budget_notification_percentage`,
`starts_on`, `ends_on`, `fee`, `hourly_rate`, `cost_budget`,
`cost_budget_include_expenses`,
`client` (id, name, currency).

### harvest_users.sh

Lists all users.

```bash
# Active users only (default)
bash scripts/harvest_users.sh

# All users including inactive
bash scripts/harvest_users.sh --is-active false
```

Returns: Array of users with `id`, `first_name`, `last_name`,
`email`, `is_contractor`, `is_active`, `weekly_capacity`,
`default_hourly_rate`, `cost_rate`, `roles`, `access_roles`.

### harvest_clients.sh

Lists all clients.

```bash
bash scripts/harvest_clients.sh
```

Returns: Array of clients with `id`, `name`, `is_active`,
`currency`, `statement_key`.

### harvest_tasks.sh

Lists all tasks (task types).

```bash
bash scripts/harvest_tasks.sh
```

Returns: Array of tasks with `id`, `name`, `billable_by_default`,
`default_hourly_rate`, `is_default`, `is_active`.

### harvest_company.sh

Fetches company info (requires admin).

```bash
bash scripts/harvest_company.sh
```

Returns: Company object with `base_uri`, `full_domain`, `name`,
`is_active`, `week_start_day`, `wants_timestamp_timers`,
`time_format`, `plan_type`, `expense_feature`, `invoice_feature`,
`approval_feature`, `clock`, `currency`, `weekly_capacity`.

## Common Workflows

### Weekly Team Summary

1. Calculate date range for the current or last week
2. Run `harvest_report_team.sh --from YYYYMMDD --to YYYYMMDD`
3. Present: each team member's total hours, billable hours, and
   billable amount
4. Calculate utilization rate: billable_hours / total_hours per person
5. Flag anyone below target utilization (e.g., below 70%)

### Monthly Client Report

1. Run `harvest_report_clients.sh --from YYYYMMDD --to YYYYMMDD`
2. Rank clients by total_hours and billable_amount
3. Compare to previous month if user asks (run again with prior dates)

### Project Budget Check

1. Run `harvest_projects.sh` to get project budgets
2. Run `harvest_report_projects.sh --from <project-start> --to <today>`
3. Compare actual hours to budget for each project
4. Flag projects that are over budget or approaching budget

### Utilization Dashboard

1. Run `harvest_users.sh` to get each user's weekly_capacity
2. Run `harvest_report_team.sh` for the time period
3. For each user: utilization = total_hours / expected_capacity
4. Expected capacity = weekly_capacity (in seconds, convert to hours)
   * number of weeks in the period
5. Note: weekly_capacity is in SECONDS (e.g., 144000 = 40 hours)

### Labor Cost Estimate (Cross-Skill with Mercury)

1. Run `harvest_report_team.sh` for the period
2. Multiply each user's hours by their cost_rate (from harvest_users.sh)
3. Sum for total labor cost
4. Compare against Mercury bank outflows for payroll
5. Present: billable_amount (revenue potential) vs labor_cost (actual cost)

## Response Formatting

When presenting time data to the user:
- Always include the date range
- Round hours to 2 decimal places
- Format billable_amount as currency with 2 decimals
- Show utilization as a percentage
- For team reports, sort by most hours (or most billable) first
- Convert weekly_capacity from seconds to hours (divide by 3600)
- Offer to drill deeper ("Want to see the breakdown by project?")

## Error Handling

If a script returns a non-zero exit code or error JSON:
- Check if HARVEST_ACCESS_TOKEN and HARVEST_ACCOUNT_ID are set
- If 401: Token may be invalid or expired — suggest regenerating at
  https://id.getharvest.com/developers
- If 403: User lacks permission (e.g., non-admin trying to view
  other users' data)
- If 422: Invalid parameters (e.g., bad date format for reports —
  must be YYYYMMDD with no dashes)
- If 429: Rate limited — wait 15 seconds and retry
- For report endpoints: both --from and --to are REQUIRED, and the
  range cannot exceed 365 days

## API Reference

For detailed schema information, read `references/api-reference.md`.
