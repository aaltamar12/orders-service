# orders-service — Service Object Pattern

## Pattern: Service Object
A plain Ruby object that encapsulates a single business operation.
The object exposes one public method (`#call`) and owns orchestration
logic that would otherwise bloat models or controllers.

## Why this pattern?
- **Single Responsibility**: one class, one job — keeps models lean.
- **Testability**: pure Ruby; no HTTP, no controller context.
- **Composability**: services call other services without coupling layers.

## When to use it?
- Any operation spanning >1 model (payment + inventory + email).
- Operations that need explicit rollback / compensation logic.
- Steps that may evolve independently over time.

## How to run
```bash
bundle install
bundle exec rspec spec/
```

## Example
```ruby
result = Orders::Create.new(user: current_user, params: order_params).call
if result.success?
  redirect_to result.order
else
  render :new, alert: result.error
end
```
