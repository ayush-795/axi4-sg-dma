# Microarchitecture

## State Machine
```mermaid
stateDiagram-v2
  [*] --> IDLE
  IDLE --> FETCH: start
  FETCH --> MOVE: descriptor fetched
  MOVE --> COMPLETE: bytes moved
  COMPLETE --> IDLE
```

## Low-Power
- Idle counter holds clock-enable high for `IDLEDW` cycles after last activity.
- When no activity, `clk_en` deasserts -> reduces register toggles in sequential logic.
