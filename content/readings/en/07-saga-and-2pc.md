A customer pays €80 for an item. The payment provider accepts the charge, but the warehouse cannot reserve the stock. How the service recovers depends on whether the participants can agree before committing.

## Saga

A **saga** coordinates local transactions. If a later step permanently fails, compensating actions address the effects of earlier commits. With orchestration, a coordinator chooses the next action. With choreography, participants react to events.

If the warehouse confirms there is no stock, move the order to `refund_pending`. Request a refund with a stable idempotency key and close the order once the provider confirms the refund. A warehouse timeout leaves the reservation outcome unknown. Check whether a reservation exists or arrange to release it before closing the case.

## Two-phase commit

In **two-phase commit (2PC)**, the coordinator asks each participant to prepare. It then records a durable decision to commit or abort and distributes that decision. Prepared participants may hold resources while waiting for the coordinator.

Suppose an internal wallet can prepare an €80 debit and the warehouse votes against the reservation. The coordinator aborts both operations. An external provider that already completed an ordinary API charge cannot roll it back through this protocol. The service needs a separate refund.

[Saga pattern](https://microservices.io/patterns/data/saga.html) · [Two-phase transactions in PostgreSQL](https://www.postgresql.org/docs/current/two-phase.html)
