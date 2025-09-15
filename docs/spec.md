# Specification (Educational Demo)

**Goal**: Minimal SG-DMA that demonstrates descriptor chaining, interrupts, and idle gating.
**Non-goal**: Full AXI4 master implementation. We use a simplified memory handshake to keep focus on architecture.

## Registers
| Offset | Name       | Description                                   |
|-------:|------------|-----------------------------------------------|
| 0x00   | CTRL       | bit0: START, bit1: SOFT_RESET                 |
| 0x04   | STAT       | bit0: BUSY, bit1: DONE, bit2: ERR             |
| 0x08   | DESC       | Head descriptor pointer                       |
| 0x0C   | IRQEN      | bit0: IRQ enable                              |
| 0x10   | IRQSTS     | W1C: bit0: IRQ pending                        |
| 0x14   | IDLEDW     | Idle window (cycles)                          |

## Descriptor
```c
struct Desc {
  uint32_t src_addr;
  uint32_t dst_addr;
  uint16_t len_bytes; // 4-byte aligned in demo
  uint16_t rsvd;
  uint32_t next_desc;
  uint8_t  control;   // bit0: irq_en, bit1: chain
};
```
