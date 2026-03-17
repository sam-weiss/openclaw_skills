# Mercury API v1 — Quick Reference

Base URL: `https://api.mercury.com/api/v1`
Auth: `Authorization: Bearer <token>`
All dates: ISO 8601 UTC

## GET /accounts
Returns: `{ "accounts": [ { "id", "name", "kind", "accountNumber",
"routingNumber", "currentBalance", "availableBalance", "status",
"type", "nickname", "legalBusinessName", "createdAt" } ] }`

## GET /account/{id}
Returns: Single account object (same fields as above)

## GET /account/{id}/transactions
Query params: `limit`, `offset`, `status`, `search`, `start` (YYYY-MM-DD), `end` (YYYY-MM-DD)
Returns: `{ "total": int, "transactions": [...] }`

## GET /transactions
Top-level list across all accounts. Same query params + pagination.
Returns: `{ "transactions": [...] }`

## Transaction Object
```json
{
  "id": "string",
  "amount": "number (negative=outflow, positive=inflow)",
  "counterpartyId": "string",
  "counterpartyName": "string",
  "counterpartyNickname": "string|null",
  "createdAt": "date-time",
  "postedDate": "date|null",
  "status": "pending|sent|cancelled|failed",
  "kind": "externalTransfer|internalTransfer|outgoingPayment|debitCardTransaction|...",
  "bankDescription": "string|null",
  "note": "string|null",
  "dashboardLink": "string",
  "details": { "...routing info..." },
  "reasonForFailure": "string|null",
  "estimatedDeliveryDate": "date-time"
}
```

## GET /account/{id}/statements
Returns: Array of `{ "id", "month", "year" }` (among other fields)

## GET /account/{id}/statements/{statementId}/pdf
Returns: PDF binary

## GET /recipients
Returns: `{ "recipients": [ { "id", "name", "nickname", "status",
"emails", "dateLastPaid", "defaultPaymentMethod" } ] }`

## GET /organization
Returns: `{ "legalBusinessName", "ein", "dbas", "address": {...} }`

## GET /categories
Returns: Array of category objects

## GET /treasury
Returns: `{ "accounts": [ { "id", "availableBalance",
"currentBalance", "createdAt", "status" } ] }`

## Rate Limits
No published hard limit, but use reasonable intervals. The API
uses standard HTTP 429 for rate limiting with Retry-After header.

## Token Types
- Read Only: Can fetch all data. No IP whitelist required.
- Read and Write: Can send money. Requires IP whitelist. DO NOT USE.
- Custom: Scoped to specific permissions.

For this skill, always use a READ ONLY token.
