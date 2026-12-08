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

## State Table and Calculations

### Operating Pressures

From the R-1234yf saturation temperature table:

- At 5°C: P₁ = P₄ = 3.731 bar
- At 50°C: P₂ = P₃ = 13.023 bar

No interpolation was needed since both temperatures were available in the table.

Pressure ratio:

$$
r_p = \frac{P_2}{P_1}
= \frac{13.023}{3.731}
= 3.49
$$

### Finding the Properties at Each State

At state 1, the refrigerant is a saturated vapor at 5°C. From the property table:

$$
h_1 = 366.52 \text{ kJ/kg}
$$

$$
s_1 = 1.5987 \text{ kJ/(kg·K)}
$$

$$
v_1 = 0.048235 \text{ m}^3/\text{kg}
$$

For state 2s, assuming isentropic compression:

$$
s_{2s} = s_1 = 1.5987 \text{ kJ/(kg·K)}
$$

At 50°C, the saturated liquid and vapor entropies are 1.2312 and 1.6092 kJ/(kg·K), respectively.

$$
1.2312 < 1.5987 < 1.6092
$$

Therefore, state 2s is in the two-phase region, which was not what I initially expected.

Finding the quality:

$$
x_{2s} = \frac{s_{2s}-s_f}{s_g-s_f}
= \frac{1.5987-1.2312}{1.6092-1.2312}
= 0.9722
$$

$$
h_{2s} = h_f+x_{2s}(h_g-h_f)
$$

$$
= 269.85+0.9722(391.98-269.85)
$$

$$
h_{2s} \approx 388.59 \text{ kJ/kg}
$$

For the actual compressor, using the given efficiency of 75%:

$$
\eta_c = \frac{h_{2s}-h_1}{h_2-h_1}
$$

$$
h_2 = h_1+\frac{h_{2s}-h_1}{\eta_c}
$$

$$
= 366.52+\frac{388.59-366.52}{0.75}
$$

$$
h_2 \approx 395.95 \text{ kJ/kg}
$$

Since h₂ is greater than the saturated vapor enthalpy of 391.98 kJ/kg, the refrigerant at the actual compressor outlet is superheated.

To find its approximate temperature, I interpolated between two values from the superheated vapor table at 13 bar.

| T (°C) | h (kJ/kg) |
|---:|---:|
| 50 | 392.00 |
| 55 | 398.30 |

$$
\frac{T_2-50}{55-50}
= \frac{395.95-392.00}{398.30-392.00}
$$

$$
T_2 \approx 53.1^\circ C
$$

This is an approximation since the actual condenser pressure is 13.023 bar.

At state 3, the refrigerant is a saturated liquid at 50°C:

$$
h_3 = 269.85 \text{ kJ/kg}
$$

Since throttling is an isenthalpic process:

$$
h_4 = h_3 = 269.85 \text{ kJ/kg}
$$

Finding the quality at state 4 using the saturation properties at 5°C:

$$
x_4 = \frac{h_4-h_f}{h_g-h_f}
= \frac{269.85-206.51}{366.52-206.51}
$$

$$
x_4 = 0.396
$$

So about 39.6% of the refrigerant mass entering the evaporator is vapor.

### State Table

Putting the calculated properties together:

| State | P (bar) | T (°C) | h (kJ/kg) | Phase | Quality |
|---|---:|---:|---:|---|---:|
| 1 | 3.731 | 5 | 366.52 | Saturated vapor | 1 |
| 2s | 13.023 | 50 | 388.59 | Two-phase mixture | 0.972 |
| 2 | 13.023 | ≈53.1 | 395.95 | Superheated vapor | N/A |
| 3 | 13.023 | 50 | 269.85 | Saturated liquid | 0 |
| 4 | 3.731 | 5 | 269.85 | Two-phase mixture | 0.396 |

Other properties used in the calculations:

- s₁ = s₂ₛ = 1.5987 kJ/(kg·K)
- s₃ = 1.2312 kJ/(kg·K)
- v₁ = 0.048235 m³/kg

### Cycle Performance Calculations

**Refrigerating effect and mass flow rate**

$$
q_e = h_1-h_4
= 366.52-269.85
= 96.67 \text{ kJ/kg}
$$

Since the cooling capacity needs to remain at 6.5 kW:

$$
\dot{m} = \frac{\dot{Q}_e}{q_e}
= \frac{6.50}{96.67}
= 0.06724 \text{ kg/s}
$$

**Compressor work and power**

Specific compressor work:

$$
w_c = h_2-h_1
= 395.95-366.52
= 29.43 \text{ kJ/kg}
$$

$$
\dot{W}_c = \dot{m}w_c
= (0.06724)(29.43)
$$

$$
\dot{W}_c \approx 1.98 \text{ kW}
$$

**COP**

$$
COP = \frac{\dot{Q}_e}{\dot{W}_c}
= \frac{6.50}{1.979}
\approx 3.29
$$

**Heat rejected at the condenser**

$$
\dot{Q}_c = \dot{m}(h_2-h_3)
$$

$$
= 0.06724(395.95-269.85)
\approx 8.48 \text{ kW}
$$

Checking with the energy balance for the entire cycle:

$$
\dot{Q}_c = \dot{Q}_e+\dot{W}_c
= 6.50+1.98
= 8.48 \text{ kW}
$$

Both methods give the same result.

**Volumetric flow rate at the compressor inlet**

$$
\dot{V}_1 = \dot{m}v_1
$$

$$
= (0.06724)(0.048235)
= 0.003243 \text{ m}^3/\text{s}
$$

Converting to m³/h:

$$
\dot{V}_1 = 0.003243(3600)
\approx 11.68 \text{ m}^3/\text{h}
$$

### Compressor Displacement

Assuming the compressor operates at the same speed and volumetric efficiency, I can compare the inlet volumetric flow rates to determine the required change in displacement.

$$
\frac{V_{d,\text{R-1234yf}}}{V_{d,\text{R-134a}}}
= \frac{11.68}{10.19}
= 1.146
$$

$$
\%\text{ increase} = (1.146-1)(100)
= 14.6\%
$$

Therefore, the compressor displacement would need to increase by approximately 15%, even though the mass flow rate increased by about 34%. This difference is due to the different densities of the two refrigerants at the compressor inlet.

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
