# lex-inhibition

**Level 3 Leaf Documentation**
- **Parent**: `/Users/miverso2/rubymine/legion/extensions-agentic/CLAUDE.md`
- **Gem**: `lex-inhibition`
- **Version**: `0.1.0`
- **Namespace**: `Legion::Extensions::Inhibition`

## Purpose

Cognitive impulse inhibition and self-control for LegionIO agents. Models the prefrontal cortex's role in suppressing inappropriate impulses: evaluates impulse strength against current willpower, applies inhibition strategies (distraction, reframing, delay, suppression, replacement), tracks willpower depletion and recovery, and detects Stroop-like cognitive conflicts. Also auto-detects emotional, competitive, and reactive impulses from tick results.

## Gem Info

- **Require path**: `legion/extensions/inhibition`
- **Ruby**: >= 3.4
- **License**: MIT
- **Registers with**: `Legion::Extensions::Core`

## File Structure

```
lib/legion/extensions/inhibition/
  version.rb
  helpers/
    constants.rb          # Impulse types, strategies, strength labels, thresholds
    impulse.rb            # Impulse value object
    inhibition_model.rb   # Willpower + strategy application logic
    inhibition_store.rb   # In-memory impulse registry
  runners/
    inhibition.rb         # Runner module

spec/
  legion/extensions/inhibition/
    helpers/
      constants_spec.rb
      impulse_spec.rb
      inhibition_model_spec.rb
      inhibition_store_spec.rb
    runners/inhibition_spec.rb
  spec_helper.rb
```

## Key Constants

```ruby
IMPULSE_TYPES = %i[
  emotional competitive reactive habitual impulsive obsessive
  avoidant aggressive passive exploratory
]

INHIBITION_STRATEGIES = %i[distraction reframing delay suppression replacement]

IMPULSE_STRENGTHS = {
  negligible: 0.1, mild: 0.25, moderate: 0.5,
  strong: 0.7, overwhelming: 0.9
}

WILLPOWER_THRESHOLD    = 0.3   # below this, inhibition can fail
FATIGUE_PER_INHIBITION = 0.05  # willpower cost per successful inhibition
DELAY_DISCOUNT_RATE    = 0.1   # discount per delay step for temporal discounting
STROOP_CONFLICT_THRESHOLD = 0.6
```

## Helpers

### `Helpers::Impulse` (class)

Value object representing a single impulse event.

| Attribute | Type | Description |
|---|---|---|
| `id` | String (UUID) | unique identifier |
| `type` | Symbol | from IMPULSE_TYPES |
| `strength` | Float (0..1) | impulse intensity |
| `trigger` | String | what caused the impulse |
| `status` | Symbol | :pending / :suppressed / :executed / :failed |

Key methods:
- `overwhelming?` — strength >= 0.85
- `auto_suppressible?` — strength <= 0.15

### `Helpers::InhibitionModel` (class)

Willpower resource tracking and strategy application.

| Method | Description |
|---|---|
| `evaluate_impulse(impulse)` | returns :auto_suppress (low strength), :failed (below willpower floor), or applies strategy |
| `apply_strategy(impulse, strategy)` | applies the selected strategy; depletes willpower by FATIGUE_PER_INHIBITION |
| `recover_willpower(amount)` | restores willpower up to 1.0 |
| `delay_discount(value, steps)` | applies temporal discounting: `value * (1 - DELAY_DISCOUNT_RATE) ** steps` |
| `stroop_conflict?(response_a, response_b)` | returns true if response conflict score > STROOP_CONFLICT_THRESHOLD |

### `Helpers::InhibitionStore` (class)

Registry of impulse events; delegates evaluation to InhibitionModel.

| Method | Description |
|---|---|
| `create_impulse(type:, strength:, trigger:)` | resolves symbol strength labels, creates Impulse |
| `evaluate_and_apply(id:, strategy:)` | evaluates impulse, applies strategy, updates status |
| `recover(amount:)` | delegates willpower recovery |
| `stats` | counts by status, willpower level, avg strength |

## Runners

Module: `Legion::Extensions::Inhibition::Runners::Inhibition`

Private state: `@store` (memoized `InhibitionStore` instance).

| Runner Method | Parameters | Description |
|---|---|---|
| `update_inhibition` | `tick_results: {}` | Auto-detect impulses from tick results (emotional/competitive/reactive) |
| `evaluate_impulse` | `id:, strategy:` | Evaluate a specific impulse with a chosen strategy |
| `delay_gratification` | `value:, steps:` | Apply temporal discount to a value |
| `check_stroop` | `response_a:, response_b:` | Detect Stroop-like cognitive conflict |
| `willpower_status` | (none) | Current willpower level and fatigue state |
| `inhibition_history` | `limit: 20` | Recent impulse events with outcomes |
| `inhibition_stats` | (none) | Counts by type/status, avg strength, willpower |

Auto-detection in `update_inhibition`:
- Emotional impulse: when `tick_results[:emotional_evaluation][:arousal]` > 0.7
- Competitive impulse: when `tick_results[:prediction_engine][:confidence]` < 0.3
- Reactive impulse: when `tick_results[:gut_instinct][:signal]` > 0.8

## Integration Points

- **lex-tick**: `update_inhibition` is called in `action_selection` with tick_results to auto-detect and log impulses before action.
- **lex-emotion**: high arousal from lex-emotion is the primary trigger for emotional impulse auto-detection.
- **lex-volition**: volition forms intentions; inhibition can suppress intentions that arrive as impulses.
- **lex-metacognition**: `Inhibition` is listed under `:safety` capability category.

## Development Notes

- Willpower is a single float (0..1) shared across all impulse types. There is no per-domain willpower model.
- `evaluate_impulse` returns `:auto_suppress` for very weak impulses without depleting willpower. Only strategy application costs willpower.
- `stroop_conflict?` takes two response hashes and compares their content fields; conflict score is computed as semantic distance between the response values.
- `delay_discount` applies exponential discounting. Callers provide the number of delay steps; there is no time unit — callers define what a "step" means.
- No decay actor — willpower must be explicitly recovered via `recover` or `update_inhibition`.
