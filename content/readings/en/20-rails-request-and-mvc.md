## Web Server, Rack, and Middleware

Rack defines the interface between Ruby web servers and applications. A reverse proxy often terminates TLS and forwards the HTTP request to Puma. Puma invokes the Rack application. Each middleware wraps the next application, so it can inspect both the incoming request and the outgoing response.

## Model, View, and Controller

Follow a request to `POST /orders` through the application.

1. The Rails router selects `OrdersController#create`.
2. The controller checks permissions and extracts allowed parameters.
3. A checkout operation creates the order and reserves stock atomically. Models own business behavior. A service object can coordinate several models.
4. A presenter, serializer or view formats the response. The write path still enforces the stock rule.

A policy can encapsulate an access decision, a query object a reusable complex read, and a form object input spanning multiple records. Standard Rails classes often suffice for simple CRUD.

## Puma Workers and Copy-on-Write

Puma handles requests with threads and can run multiple worker processes in cluster mode. With preloading, the parent loads the application before forking. Workers share unchanged memory pages until a write causes the OS to copy a page. Audit open network clients for fork safety. Give manually managed persistent clients separate connections per process.

Four web workers with five database connections each allow 20 connections. Two job processes with three each bring that to 26. Increasing thread counts without resizing the pools can increase checkout waits. Compare Unicorn processes, Puma threads within processes and Falcon fibers under the same workload using I/O waits, CPU, RSS and tail latency.

## Turbo and Stimulus

Turbo Drive handles page navigation, Frames replace regions of server-rendered HTML, and Streams apply targeted DOM changes. Stimulus attaches JavaScript behavior to elements.

After an invitation form submission, Rails can return an updated member list in a Turbo Frame while Stimulus provides local form feedback. If the application must work offline for long periods and synchronize extensive client state, evaluate the cost of a single-page application.
