## IP Addresses, Routing, and Ports

Routers consult a routing table to pick the next hop toward a destination IP address. IPv4 and IPv6 use different address formats. Delivery is best effort. Packets may be lost, duplicated or reordered. A public address can front multiple Rails instances through a load balancer.

The protocol and port help the OS choose a socket. The same address can serve HTTPS over TCP port 443 and HTTP/3 over UDP port 443.

## TCP

TCP establishes a connection with a three-way handshake (`SYN → SYN-ACK → ACK`). Sequence numbers and acknowledgments help recover missing bytes. Flow control protects a slow receiver and congestion control adjusts the sending rate under network pressure. A gap delays delivery of subsequent bytes in the ordered stream.

Two calls to `socket.write` with JSON lines may arrive in one `readpartial`, or a read can return half a line. Use framing such as a delimiter or a length prefix. A TCP acknowledgment establishes receipt of bytes. A payment may already have succeeded when its application response times out. See [Idempotency-Key](08-http-idempotency.md).

## UDP

UDP preserves datagram boundaries without a transport handshake, automatic retries or ordering guarantees. A video call can discard stale frames. A file transfer protocol must recover gaps.

## DNS

A and AAAA records provide IPv4 and IPv6 addresses. CNAME names an alias target and MX identifies mail servers. On a cold lookup for `api.example.com`, the recursive resolver follows referrals from the root to the .com servers and then to the authoritative server for example.com. It resolves any further aliases. Cached records remain reusable for their TTL, so clients can reach different addresses during a change. A truncated UDP response can trigger a TCP retry.

## TLS and HTTP Versions

An HTTPS client verifies the certificate chain and hostname. The handshake negotiates session parameters. TLS protects confidentiality and integrity between its endpoints. When a reverse proxy terminates TLS, configure its connection to Puma separately.

| Version | HTTPS transport | Consequence |
| --- | --- | --- |
| HTTP/1.1 | TCP + TLS | Reuse a connection for successive requests. |
| HTTP/2 | TCP + TLS | Streams share one TCP byte stream. Segment loss can stall several streams. |
| HTTP/3 | QUIC over UDP with TLS 1.3 | Reliable ordering is per stream, so a gap need not delay unrelated streams. |

## Application Protocols and Communication Models

Choose by direction of exchange and when the caller needs a result. Plan reconnects, retries and backpressure.

| Protocol | Model | Example |
| --- | --- | --- |
| HTTP | Request and response | Read orders or submit payment. REST describes an API style. |
| gRPC | Unary or streaming RPC | Call a typed method defined in Protobuf. |
| Server-Sent Events | Open HTTP response | Receive export progress and submit commands separately. |
| WebSocket | Bidirectional messages | Exchange chat messages and recover missed events after reconnecting. |
| MQTT | Brokered publish and subscribe | Sensors publish readings with a chosen delivery level. |
| AMQP | Brokered messaging | RabbitMQ routes a task to a queue and a worker acknowledges processing. |
| SMTP | Mail transfer | One mail server accepts a message for onward delivery. Final delivery can still fail. |

[Choosing a Message Broker](16-brokers-and-stores.md) compares queues and event logs.

## From Browser to Puma

For a cold request to `https://api.example.com/orders/42`, the browser resolves DNS, connects, negotiates TLS and sends HTTP. A CDN can respond from cache. Otherwise a proxy or load balancer forwards to Puma, which invokes Rails through Rack. The response travels back and later requests can reuse the connection. See [Inside a Rails Request](20-rails-request-and-mvc.md).

## Latency and Caching

Cache-Control governs reuse. An ETag sent back in If-None-Match can produce a 304 Not Modified response. Vary identifies request headers that affect representation selection. Prevent shared caches from reusing private data across users.

Separate DNS, connection, TLS, time to first byte and body transfer. Time to first byte includes both network and service delay. Trace pool waits, SQL and downstream requests at the origin.

## References

[TCP specification](https://www.rfc-editor.org/rfc/rfc9293) · [UDP specification](https://www.rfc-editor.org/rfc/rfc768.html) · [TLS 1.3 specification](https://www.rfc-editor.org/rfc/rfc8446.html) · [HTTP/3 specification](https://www.rfc-editor.org/rfc/rfc9114.html)
