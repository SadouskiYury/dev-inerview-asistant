A store serves two regions. The west region confirms the sale of the final unit. The east region loses contact with the west and still shows one unit available. A customer in the east requests the quantity after the sale completes.

## CAP

During a network partition, a distributed system cannot guarantee both **linearizability** and **availability** for every request.

- **Consistency** in CAP means that operations appear in a single order that respects real time. Returning one unit to the customer would contradict the completed sale.
- **Availability** means that every request reaching a functioning node receives a valid result. Refusing the read would give up that guarantee.
- **Partition tolerance** accounts for communication failures between nodes. A system prioritizing consistency can continue serving requests on the side that retains a quorum.

## BASE

**BASE** stands for *Basically Available, Soft State, Eventually Consistent*. The service keeps responding while updates propagate. Once writes stop and pending changes are successfully applied, replicas converge. A specific maximum delay requires an additional guarantee.

The store can create the order and decrement stock in one [ACID transaction](01-locking-and-idempotency.md#acid) while updating its public catalog asynchronously. The write path has transactional guarantees and the read model is eventually consistent.

PostgreSQL, Oracle, MySQL with InnoDB and MongoDB all support transactions. For MongoDB, specify the read concern and write concern when discussing the guarantees.

[CAP paper](https://www.comp.nus.edu.sg/~gilbert/pubs/BrewersConjecture-SigAct.pdf) · [BASE](https://queue.acm.org/detail.cfm?id=1394128) · [Saga and two-phase commit](07-saga-and-2pc.md)
