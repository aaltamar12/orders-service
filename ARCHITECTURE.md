# Architecture — Service Object Pattern

## Overview
Each business operation lives in its own service class under
`app/services/{domain}/`. The controller delegates entirely; the model
owns persistence only.

## Sequence Diagram

```
Controller          Orders::Create       Payments::Reserve    OrderMailer
    |                    |                      |                  |
    |--new(user,params)->|                      |                  |
    |--call()----------->|                      |                  |
    |                    |--validate!()         |                  |
    |                    |--persist_order()     |                  |
    |                    |--reserve_payment()-->|                  |
    |                    |                      |--API call------->|
    |                    |                      |<--ok/declined----|
    |                    |--notify_user()-------|----------------->|
    |                    |                                         |
    |<---Result.success--|                                         |
```

## Layers
```
app/
  controllers/       # thin — delegate to service, render result
  services/
    orders/
      create.rb      # orchestrator
      result.rb      # value object
  models/            # persistence only, no business logic
  sidekiq/           # async wrappers around services
```
