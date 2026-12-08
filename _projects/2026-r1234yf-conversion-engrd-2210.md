---
layout: project
title: A/C Refrigerant Conversion
description: Thermodynamic analysis of an automotive A/C system transitioning from R-134a to R-1234yf
technologies:
  - Thermodynamic Cycle Analysis
  - Property Table Interpolation
  - Excel
featured: true
image: /assets/images/ac-cycle.png
imagealt: Vapor-compression refrigeration cycle diagram
---

<script src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>

## Overview

In this project, I analyzed the thermodynamic performance of an automotive air conditioning system when switching from R-134a to R-1234yf, a refrigerant with a much lower global warming potential.

The objective was to determine how changing the refrigerant while maintaining the same cooling capacity and operating conditions affects the system's efficiency, compressor power requirements, and mass flow rate. Based on these results, I evaluated what modifications to the existing system might be needed to accommodate the new refrigerant.

## The System

The vapor-compression refrigeration cycle consists of four main components:

- **Compressor:** increases the pressure and temperature of the refrigerant.
- **Condenser:** releases heat to the outside air, condensing the refrigerant into a liquid.
- **Expansion valve:** reduces the pressure and temperature of the refrigerant.
- **Evaporator:** absorbs heat from the car's interior before the refrigerant returns to the compressor as a vapor.

![Vapor-compression cycle diagram]({{ '/assets/images/ac-cycle.png' | relative_url }})

*Cycle diagram from the MAE 2210 assignment.*

## Approach

To make a fair comparison between the two refrigerants, I kept the following operating conditions the same:

| Operating Parameter | Value |
|---|---:|
| Cooling capacity | 6.5 kW |
| Evaporator temperature | 5°C |
| Condenser temperature | 50°C |
| Compressor isentropic efficiency | 75% |
| Superheating | 0 K |
| Subcooling | 0 K |

I used refrigerant property tables, with interpolation where needed, to determine the thermodynamic properties at each state of the cycle.

From there, I calculated the mass flow rate, compressor power, coefficient of performance (COP), and other parameters to see how the change in refrigerant affects the overall system.

## Results

| Quantity | R-134a | R-1234yf | Change |
|---|---:|---:|---:|
| Evaporator pressure (bar) | 3.626 | 3.731 | +2.9% |
| Condenser pressure (bar) | 13.189 | 13.023 | −1.3% |
| Refrigerating effect (kJ/kg) | 129.20 | 96.67 | −25.2% |
| Mass flow rate (kg/s) | 0.0503 | 0.0672 | +33.6% |
| Compressor power (kW) | 1.79 | 1.98 | +10.5% |
| Cooling COP | 3.63 | 3.29 | −9.5% |
| Compressor inlet volume flow (m³/h) | 10.19 | 11.68 | +14.6% |
| Condenser heat rejection (kW) | 8.29 | 8.48 | +2.3% |
| Pressure ratio | 3.64 | 3.49 | −4.1% |

## What I Found

### Mass Flow and Component Sizing

The mass flow rate increased by about **34%** because each kilogram of R-1234yf absorbs less heat during evaporation than R-134a.

The volumetric flow rate at the compressor inlet also increased by about **15%**, meaning that a larger compressor displacement would be needed if the operating speed and volumetric efficiency remained the same. The expansion valve would also need to be evaluated to ensure it could accommodate the higher mass flow rate.

### Power Consumption and Efficiency

The compressor power increased by **10.5%**, while the COP decreased by **9.5%**, making the system less energy-efficient under the same operating conditions.

### Compressor Outlet State

One interesting finding was that state 2s, representing the theoretical isentropic compressor outlet, ended up in the two-phase region rather than the superheated vapor region. This happened because the inlet entropy was lower than the saturated vapor entropy at the condenser pressure but higher than the saturated liquid entropy.

The additional work required by the real compressor resulted in a superheated vapor at the actual outlet.

### Refrigerant Compatibility

Since the operating pressures remained relatively similar, R-1234yf can be considered a near drop-in replacement in terms of pressure, but not necessarily in terms of flow requirements.

## What I Learned

What interested me most about this project was how misleading some of my initial assumptions were.

At first, I assumed that a lower pressure ratio would result in lower power consumption. However, the increase in mass flow rate outweighed the reduction in specific compressor work because R-1234yf required more refrigerant to circulate through the system to maintain the same cooling capacity.

I also expected the required compressor displacement to increase proportionally to the mass flow rate, but the actual percentage increase was less than half of what I anticipated due to the difference in refrigerant densities.

Another interesting consideration was the environmental trade-off. Although R-1234yf reduces the direct climate impact of refrigerant leakage, the system consumes more power for the same cooling output. A more comprehensive environmental assessment would therefore need to account for refrigerant leakage, energy consumption, vehicle lifetime, and the source of that energy.

Finally, this project helped me better understand the importance of reference states in thermodynamics. Since different refrigerant property tables can use different reference points, comparing absolute enthalpy values can be misleading. What matters in the energy balance is the change in enthalpy between states.

## Future Work

I would like to extend this project by conducting a Total Equivalent Warming Impact (TEWI) analysis of both refrigerants.

Specifically, I want to investigate under what operating conditions the additional energy consumption associated with R-1234yf could outweigh the environmental benefits of its lower global warming potential.

This would involve evaluating the relationship between:

- Annual refrigerant leakage
- Refrigerant charge
- Annual A/C operating hours
- Additional compressor power requirements
- Vehicle lifetime
- Emissions associated with energy consumption

The goal would be to determine the environmental break-even point and explore how it varies across different climates and vehicle usage patterns.

---

*Completed as part of MAE 2210 Thermodynamics at Cornell University.*
