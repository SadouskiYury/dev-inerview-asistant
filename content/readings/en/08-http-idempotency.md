A payment request times out. The client knows it received no response, but the server may already have processed the charge. Before retrying, establish the method's semantics and the application's retry contract.

## HTTP methods

A **safe** request expresses read-only intent. An **idempotent** request has the same intended effect when repeated as when performed once.

- GET and HEAD are safe and idempotent.
- PUT replaces state at the target URI. DELETE removes the resource. Both are idempotent.
- POST submits data for processing. PATCH applies a change. Whether repeating either is safe for the business operation depends on the application's contract.

A successful `DELETE /drafts/42` returns 204. A retry returns 404. Provided nobody recreated the draft in between, both responses are consistent with the intended outcome. The draft is gone.

## Idempotency-Key

An **idempotency key** identifies one logical operation across retries. A unique constraint scoped to the client, operation and key lets one request claim it. Compare a fingerprint of the parameters to detect reuse with a different body. Save the completed result so a retry can receive the same answer.

For a payment POST that timed out, an `in_progress` record calls for reconciliation with the provider. Check the original outcome or retry with the same key if the provider supports it. A new key risks charging twice. Expiration of a Redis entry tells you nothing about whether the provider charged the customer.

## If-Match

**If-Match** makes a write conditional on a matching strong entity tag. Check the version and perform the write atomically.

Ivan opens version 5 of a draft. Anna saves version 6. Ivan then submits a PATCH with `If-Match: "v5"`. The server returns 412 Precondition Failed and preserves Anna's edits.

[HTTP semantics](https://www.rfc-editor.org/rfc/rfc9110.html)
