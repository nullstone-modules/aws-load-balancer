# HTTP Load Balancer

This module serves traffic to an ECS/Fargate (Nullstone) application through an HTTP Load Balancer.

## Configuration

Traffic is served to the port specified in the application's `port` variable.

The module creates an S3 Bucket to store the Load Balancer's access logs. 

## SSL

If `var.enable_https` is enabled, a subdomain is required and used to provision an SSL Certificate.
Once provisioned, the SSL Certificate is attached to the Load Balancer listening on port 443.
SSL Termination is performed at the Load Balancer -- traffic from the Load Balancer to the application is performed over HTTP.

If enabled, a secondary Load Balancer listener is configured on port 80 to redirect `http://<subdomain>` to `https://<subdomain>`.
This ensures users connect appropriately to the HTTPS listener. 

### TLS policy

By default, the HTTPS listener uses `ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09`.
This policy supports TLS 1.2 and TLS 1.3, and offers hybrid post-quantum key exchange (e.g. `X25519MLKEM768`) to TLS 1.3 clients.
Clients that do not support post-quantum key exchange connect using classical key exchange.

Use `var.ssl_policy` to choose a different [security policy](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/describe-ssl-policies.html).
If the policy lacks post-quantum key exchange or allows older protocols or ciphers, the plan and apply emit a warning.

To check which key exchange is used (requires OpenSSL 3.5+):

```shell
openssl s_client -connect <subdomain>:443 -servername <subdomain> -groups X25519MLKEM768:X25519 </dev/null
```

## Security

When SSL is enabled, the Load Balancer allows traffic from the internet to port 443 and port 80.
If not, traffic is allowed from the internet to port 80.

Traffic from the Load Balancer to the Application is allowed *only* on the application's port.

## Health Checks

Health checks are performed on the application's port (i.e. `var.port`) using the configurable health check inputs.

For more details about configuring health checks on an AWS Load Balancer, see the AWS documentation:
<a href="https://docs.aws.amazon.com/elasticloadbalancing/latest/classic/elb-healthchecks.html" target="_blank">Configuring Health Checks</a>

## Sticky Sessions

Sticky Sessions allow you to control where requests are routed through the load balancer to your application.
For example, during a deployment, you may want to ensure that an older frontend routes requests to an older version of the backend.
AWS supports duration-based and application-based sticky sessions. 

In both scenarios, a cookie is set that your browser transmits back to the load balancer. 
The load balancer uses that cookie to determine which target to relay the request.

See more at https://docs.aws.amazon.com/elasticloadbalancing/latest/application/sticky-sessions.html

### Duration-based

How to configure with 12-hour expiration:
```
# vars
sticky_session_type: 'duration'
sticky_session_duration: 43200 
```

### Application-based

How to configure with 'sticky-cookie' cookie:
```
# vars
sticky_session_type: 'application'
sticky_session_cookie_name: 'sticky-cookie' 
```
