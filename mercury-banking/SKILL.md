---
name: mercury-banking
description: >
  Read-only access to Mercury bank accounts, transactions, statements,
  recipients, and organization info via the Mercury API. Use this skill
  whenever the user asks about bank balances, cash position, recent
  transactions, spending breakdowns, vendor payments, bank statements,
  cash flow, burn rate, runway, or any Mercury banking data. Also use
  for daily financial briefings, monthly spend reports, and
  reconciliation tasks. Triggers on: "balance", "transactions",
  "bank", "Mercury", "cash", "spend", "burn rate", "runway",
  "statement", "recipient", "vendor payments", "cash flow".
metadata:
  openclaw:
    requires:
      env:
        - MERCURY_API_TOKEN
      bins:
        - curl
        - jq
---

# Mercury Banking Skill

## Overview

This skill provides read-only access to Mercury banking data. It uses
the Mercury REST API v1 with a read-only Bearer token. All scripts
output JSON which you should parse and summarize for the user.

**IMPORTANT SECURITY RULES:**
- NEVER log, display, or include the API token in any output or memory
- NEVER attempt to send money or modify any data — this is READ ONLY
- NEVER share account numbers, routing numbers, or sensitive details
  unless the user explicitly asks, and even then redact partial digits
- When summarizing transactions, focus on counterparty names, amounts,
  dates, and categories — not routing details

## Environment Setup

The following environment variable must be set in openclaw.json under
this skill's config:

- `MERCURY_API_TOKEN` — A Mercury Read Only API token generated from
  https://app.mercury.com/settings (Settings → API Tokens → New Token
  → Read Only)

## Available Scripts

All scripts are in the `scripts/` directory of this skill. They all
read `MERCURY_API_TOKEN` from the environment. They all output JSON
to stdout.

### mercury_accounts.sh

Fetches all Mercury accounts with balances.

```bash
bash scripts/mercury_accounts.sh
```

Returns: Array of accounts, each with `id`, `name`, `kind`,
`currentBalance`, `availableBalance`, `status`, `nickname`.

Use this when the user asks: "What's my balance?", "How much cash do
we have?", "Show me all accounts", "What's our cash position?"

### mercury_transactions.sh [options]

Fetches transactions with optional filtering.

```bash
# All recent transactions (default: last 30 days)
bash scripts/mercury_transactions.sh

# Transactions in a date range
bash scripts/mercury_transactions.sh --from 2026-01-01 --to 2026-01-31

# Transactions for a specific account
bash scripts/mercury_transactions.sh --account-id <ACCOUNT_ID>

# Search transactions
bash scripts/mercury_transactions.sh --search "Gusto"

# Filter by status
bash scripts/mercury_transactions.sh --status sent

# Combine filters
bash scripts/mercury_transactions.sh --from 2026-01-01 --to 2026-03-16 --search "AWS"
```

Returns: Object with `transactions` array. Each transaction has:
`amount`, `counterpartyName`, `createdAt`, `status`, `kind`,
`bankDescription`, `note`, `details`, `dashboardLink`.

Negative amounts = money out. Positive amounts = money in.

Use this for: spending breakdowns, vendor payment history, recent
activity, monthly reports, cash flow analysis, burn rate calculation.

**Pagination:** The script handles pagination automatically and
returns all matching results. For very large result sets (1000+
transactions), suggest the user narrow the date range.

### mercury_statements.sh <ACCOUNT_ID>

Lists available statements for an account.

```bash
bash scripts/mercury_statements.sh <ACCOUNT_ID>
```

Returns: Array of statement objects with `id`, `month`, `year`,
`url` fields.

### mercury_statement_pdf.sh <ACCOUNT_ID> <STATEMENT_ID> <OUTPUT_PATH>

Downloads a statement PDF to a local file.

```bash
bash scripts/mercury_statement_pdf.sh <ACCOUNT_ID> <STATEMENT_ID> /tmp/statement-jan-2026.pdf
```

### mercury_recipients.sh

Lists all payment recipients.

```bash
bash scripts/mercury_recipients.sh
```

Returns: Array of recipients with `id`, `name`, `nickname`, `status`,
`emails`, `dateLastPaid`, `defaultPaymentMethod`.

Use this when the user asks: "Who do we pay?", "List our vendors",
"When did we last pay X?"

### mercury_organization.sh

Fetches organization info.

```bash
bash scripts/mercury_organization.sh
```

Returns: Organization details including `legalBusinessName`, `ein`,
`dbas`, `address`.

### mercury_categories.sh

Lists all transaction categories defined in Mercury.

```bash
bash scripts/mercury_categories.sh
```

## Common Workflows

### Daily Cash Briefing

1. Run `mercury_accounts.sh` to get current balances
2. Run `mercury_transactions.sh --from <yesterday>` for recent activity
3. Summarize: opening balance, deposits, withdrawals, closing balance

### Monthly Spend Report

1. Run `mercury_transactions.sh --from <month-start> --to <month-end>`
2. Group transactions by counterpartyName
3. Calculate total outflows, total inflows, net change
4. Rank top vendors by spend
5. Compare to prior month if user asks

### Burn Rate / Runway

1. Pull 3 months of transactions
2. Calculate average monthly net outflow (burn rate)
3. Get current balance from `mercury_accounts.sh`
4. Runway = currentBalance / averageMonthlyBurn
5. Present as "At current burn rate of $X/mo, you have ~Y months of runway"

### Vendor Lookup

1. Run `mercury_recipients.sh` to find the vendor
2. Run `mercury_transactions.sh --search "<vendor name>"` for history
3. Summarize total paid, frequency, last payment date

## Response Formatting

When presenting financial data to the user:
- Always include the date range of the data
- Round dollar amounts to 2 decimal places
- Use negative numbers for outflows, positive for inflows
- Group and subtotal when showing many transactions
- Offer to drill deeper ("Want me to break down AWS spending by month?")
- For large reports, offer to save as a file

## Error Handling

If a script returns a non-zero exit code or an error JSON:
- Check if `MERCURY_API_TOKEN` is set (don't print it, just check)
- If 401: Tell user their token may be expired or invalid
- If 404: The account ID may be wrong
- If 429: Rate limited — wait and retry
- For network errors: Suggest checking internet connectivity

## API Reference

For detailed schema information, read `references/api-reference.md`.
