# Original Hardware Requirement

## Programmable Interrupt Aggregation Peripheral

Modern SoCs and embedded processors interact with multiple hardware peripherals such as timers, communication interfaces, DMA engines, and external devices.

These peripherals can independently generate interrupt requests. A processor may need a compact hardware block that collects interrupt requests, allows software to control which requests are enabled, maintains information about pending interrupts, and notifies the processor when an enabled interrupt requires attention.

Design a small synchronous hardware peripheral suitable for integration into a processor-based system.

The peripheral should support eight independent interrupt sources. Software should be able to control interrupt enablement, inspect pending interrupt information, and clear selected pending requests. The hardware should continue monitoring interrupt sources while software accesses the peripheral.

The design should behave predictably during reset and concurrent hardware/software activity. The peripheral must provide a clean interface to the processor and should be suitable for implementation in a resource-conscious digital design.

The final design must be synthesizable and suitable for a basic open-source RTL-to-logic-synthesis flow.

**Treat this paragraph as the initial hardware requirement, not as a proposed implementation.**

Derive the actual design architecture, interface details, register behavior, and RTL implementation from this requirement.

Do not simply translate the problem statement into code without first analyzing the design requirements.