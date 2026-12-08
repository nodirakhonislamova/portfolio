---
layout: project
title: Lightweight Pratt Truss Footbridge
description: Structural analysis and weight optimization of a pedestrian bridge
technologies:
  - MATLAB
  - Structural Analysis
  - Design Optimization
featured: true
image: /assets/images/pratt-truss.png
imagealt: Pratt truss bridge model generated in MATLAB
---
<script src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js"></script>

## Overview

The goal of this project was to design a pedestrian bridge with the lowest possible mass while meeting the given strength and deflection requirements.

I wanted to see how the material, geometry and cross sections of the members affect the mass of the bridge. I used MATLAB to test different designs and compare the results.

## Design Requirements

| Parameter | Requirement |
|---|---|
| Bridge length | 12 m |
| Bridge width | 2 m |
| Truss height | 2–3 m |
| Total pedestrian load | 30 kN |
| Minimum factor of safety | 2 |
| Maximum vertical deflection | 25 mm |

I assumed that the load was distributed equally between two identical trusses. Each truss was modeled in 2D with pin-connected members, a pin support and a roller support.

## Initial Design

### Truss Selection

I went with a Pratt truss because its internal diagonal members are in tension under the given loading. Since these members are relatively long, having them in tension rather than compression removes the need to size them against buckling for this load case.

I divided the bridge into six panels, each 2 m long. Having shorter panels also reduces the length of the compression members in the top chord.

| Parameter | Value |
|---|---:|
| Panels | 6 |
| Panel length | 2 m |
| Joints per truss | 12 |
| Members per truss | 21 |
| Support reactions | 3 |

I decided to keep the height as a variable for now. A taller truss would reduce the forces in the chords but would also increase the length of the diagonal and vertical members. I wanted to compare these effects before choosing a height.

### Static Determinacy

$$
m+r=2j
$$

$$
21+3=2(12)=24
$$

The truss satisfies the necessary condition for static determinacy. I also checked the rank of the equilibrium matrix in MATLAB, which was 24, confirming that the modeled structure was stable and statically determinate.

## Structural Analysis

### Load Distribution

Since there are two identical trusses, each one carries half of the total pedestrian load.

$$
w=\frac{15000}{12}=1250\text{ N/m}
$$

I converted the distributed load into point loads at the bottom joints.

Interior joints:

$$
P=1250(2)=2500\text{ N}
$$

End joints:

$$
P=\frac{2500}{2}=1250\text{ N}
$$

Before including the weight of the structure, the support reactions are:

$$
A_y=G_y=\frac{15000}{2}=7500\text{ N}
$$

$$
A_x=0
$$

### Member Forces

I used the method of joints to find the internal forces in each member.

$$
\sum F_x=0,\qquad \sum F_y=0
$$

There are 12 joints and therefore 24 equilibrium equations. Since I wanted to test multiple heights, I set up the equations as a matrix in MATLAB instead of solving them individually each time.

$$
\mathbf{C}\mathbf{F}=-\mathbf{P}
$$

Positive forces represent tension and negative forces represent compression.

I first tested the design at a height of 2.5 m without including self-weight.

| Members | Force (kN) |
|---|---:|
| AB, BC, EF, FG | 5.000 |
| CD, DE | 8.000 |
| HI, KL | -8.000 |
| IJ, JK | -9.000 |
| BH, FL | 2.500 |
| CI, EK | -1.250 |
| DJ | 0.000 |
| HC, LE | 4.802 |
| ID, KD | 1.601 |
| AH, GL | -8.004 |

As expected, the top chord was in compression and the bottom chord was in tension. The internal diagonals were also in tension.

The inclined end posts were particularly interesting because they carried relatively large compression forces and were longer than the top chord members. This made them important members to check for buckling.

## Material Selection

I considered steel and aluminum for the bridge.

| Property | Steel | Aluminum 6061-T6 |
|---|---:|---:|
| Young's modulus (GPa) | 200 | 69 |
| Assumed yield strength (MPa) | 250 | 276 |
| Density (kg/m³) | 7850 | 2700 |

Aluminum is much lighter than steel but has a lower Young's modulus. This means that some aluminum members would need larger cross sections to resist buckling.

Instead of choosing based on the material properties alone, I calculated the required sections and total mass for both materials at a height of 2.5 m.

| Material | Mass of both trusses (kg) |
|---|---:|
| Steel | 170.30 |
| Aluminum | 74.52 |

$$
\frac{170.30-74.52}{170.30}\times100
=56.24\%
$$

Even though aluminum required larger sections for some compression members, the initial design was still about 56% lighter than the steel design.

Based on these results, I decided to continue with aluminum 6061-T6.

This was an initial comparison based on yielding and Euler buckling. Self-weight, slenderness and deflection were checked later.

## Cross-Section Selection

I chose square hollow sections because they place more material away from the center of the cross section. This allows for a larger second moment of area without adding as much mass as a solid section.

Another advantage is that a square section has the same second moment of area about both principal axes.

### Section Properties

For a square tube with an outer width b and wall thickness t:

$$
A=b^2-(b-2t)^2
$$

$$
I=\frac{b^4-(b-2t)^4}{12}
$$

I tested the following section sizes in MATLAB.

| Width (mm) | Thickness (mm) |
|---:|---:|
| 20 | 2 |
| 25 | 2 |
| 30 | 2 |
| 40 | 2 |
| 40 | 3 |
| 50 | 3 |
| 55 | 3 |
| 60 | 3 |
| 70 | 4 |
| 80 | 4 |
| 100 | 5 |

### Yielding

The axial stress and factor of safety against yielding are:

$$
\sigma=\frac{|N|}{A}
$$

$$
FS_y=\frac{\sigma_y}{\sigma}
$$

Using the required factor of safety of 2, I calculated the minimum area for each member.

$$
A_{min}=\frac{2|N|}{\sigma_y}
$$

### Buckling

For compression members, I also needed to check Euler buckling.

$$
P_{cr}=\frac{\pi^2EI}{(KL)^2}
$$

Since the members were modeled as pin-connected, I used K = 1.

$$
FS_b=\frac{P_{cr}}{|N|}
$$

The minimum required second moment of area was:

$$
I_{min}=\frac{2|N|L^2}{\pi^2E}
$$

I selected sections that satisfied both yielding and buckling requirements for compression members. For tension members, only yielding was considered in the strength check.

## Self-Weight and Slenderness

### Including the Weight of the Truss

After selecting the initial sections, I calculated the mass of each member.

$$
m_i=\rho A_iL_i
$$

I divided the weight of each member equally between its two end joints and added it to the existing loads.

At a height of 2.5 m, the weight of one aluminum truss was approximately:

$$
W=\frac{74.52}{2}(9.81)
$$

$$
W\approx365.5\text{ N}
$$

This increased the total vertical load on each truss to about 15.37 kN.

The minimum factor of safety after including self-weight was 2.119, so the design still passed the strength requirements.

### Slenderness

Although the initial members passed the strength checks, some of them had very high slenderness ratios.

For example, the slenderness ratio of several diagonal members was around 433.

I calculated the radius of gyration and slenderness ratio using:

$$
r=\sqrt{\frac{I}{A}}
$$

$$
\lambda=\frac{L}{r}
$$

I added the following limits to the design.

| Member type | Maximum L/r |
|---|---:|
| Compression | 200 |
| Tension | 300 |

These limits were adapted from AISC recommendations for steel members and used as additional design criteria for this project. They are not aluminum-specific code requirements.

After increasing the sizes of the members that exceeded these limits, the mass at a height of 2.5 m increased from 74.52 kg to 85.45 kg.

$$
\frac{85.45-74.52}{74.52}\times100
\approx14.67\%
$$

Several members ended up being sized by the slenderness limit rather than by their strength.

## Deflection Analysis

I used the virtual work method to calculate the vertical displacement of the joints.

$$
\delta=\sum_{i=1}^{m}\frac{N_i n_i L_i}{EA_i}
$$

Where:

- N = actual member force
- n = member force under a virtual unit load
- L = member length
- E = Young's modulus
- A = cross-sectional area

I applied a virtual vertical unit load at each joint in MATLAB and calculated the corresponding displacement. This allowed me to find the maximum vertical deflection of the truss.

## Height Optimization

Once I had chosen the material and section shape, I tested heights between 2 and 3 m in increments of 0.25 m.

For each height, MATLAB:

1. Calculated the member lengths and forces.
2. Selected the initial sections.
3. Added the self-weight of the members.
4. Checked yielding, buckling and slenderness.
5. Increased the section sizes if needed.
6. Checked the maximum vertical deflection.

The total mass of both trusses was calculated using:

$$
M=2\sum_{i=1}^{21}\rho A_iL_i
$$

### Results

| Height (m) | Mass (kg) | Minimum FS | Deflection (mm) |
|---:|---:|---:|---:|
| 2.00 | 76.81 | 2.649 | 12.443 |
| 2.25 | 81.19 | 2.468 | 10.346 |
| 2.50 | 85.45 | 2.109 | 9.008 |
| 2.75 | 86.89 | 2.062 | 8.158 |
| 3.00 | 100.85 | 2.239 | 6.811 |

![Mass vs. height]({{ '/assets/images/aluminum_mass_vs_height.png' | relative_url }})

![Deflection vs. height]({{ '/assets/images/aluminum_deflection_vs_height.png' | relative_url }})

As expected, increasing the height reduced the maximum deflection. However, it also increased the mass of the structure.

Since all five designs were already within the deflection limit, there was no need to make the structure taller just to improve its stiffness.

I therefore chose a height of 2 m, which was the lightest of the designs I tested.

## Final Design

| Parameter | Value |
|---|---:|
| Truss type | Pratt |
| Material | Aluminum 6061-T6 |
| Length | 12 m |
| Width | 2 m |
| Height | 2 m |
| Panel length | 2 m |
| Members per truss | 21 |
| Mass of both trusses | 76.81 kg |
| Minimum factor of safety | 2.649 |
| Maximum deflection | 12.443 mm |

### Final Member Dimensions

| Members | Section (mm) | Length (m) |
|---|---|---:|
| AB, BC, CD, DE, EF, FG | 20 × 20 × 2 | 2.000 |
| BH, FL | 20 × 20 × 2 | 2.000 |
| HI, IJ, JK, KL | 50 × 50 × 3 | 2.000 |
| CI, DJ, EK | 30 × 30 × 2 | 2.000 |
| HC, ID, KD, LE | 30 × 30 × 2 | 2.828 |
| AH, GL | 55 × 55 × 3 | 2.828 |

Member lengths are measured between joint centers.

### Final Member Forces

| Members | Force (kN) | Minimum FS | L/r |
|---|---:|---:|---:|
| AB, BC, EF, FG | 6.411 | 6.199 | 270.50 |
| CD, DE | 10.260 | 3.874 | 270.50 |
| HI, KL | -10.260 | 3.460 | 104.02 |
| IJ, JK | -11.543 | 3.075 | 104.02 |
| BH, FL | 2.511 | 15.825 | 270.50 |
| CI, EK | -1.327 | 3.774 | 174.52 |
| DJ | -0.036 | 139.860 | 174.52 |
| HC, LE | 5.444 | 11.357 | 246.81 |
| ID, KD | 1.815 | 34.071 | 246.81 |
| AH, GL | -9.067 | 2.649 | 133.01 |

![Final truss design]({{ '/assets/images/pratt-truss.png' | relative_url }})

*Blue members are in tension and red members are in compression.*

### Checking the Support Reactions

I checked the final MATLAB reactions by calculating the weight of one truss and adding it to the pedestrian load.

$$
A_y=G_y=
\frac{15000+(76.81/2)(9.81)}{2}
$$

$$
A_y=G_y\approx7.6884\text{ kN}
$$

This matches the MATLAB results.

### What I Found

The inclined end posts AH and GL ended up having the lowest factor of safety of 2.649.

Although the top chord carried larger compression forces, the end posts were longer, which reduced their resistance to buckling.

Another interesting result was member DJ. It was originally a zero-force member but developed a small compression force once self-weight was included. Its size was mainly determined by the slenderness limit.

### Final Requirements

| Requirement | Result | Status |
|---|---:|---|
| Height: 2–3 m | 2.00 m | Pass |
| Minimum FS: 2 | 2.649 | Pass |
| Maximum deflection: 25 mm | 12.443 mm | Pass |
| Compression L/r: 200 max. | 174.52 | Pass |
| Tension L/r: 300 max. | 270.50 | Pass |

The final design satisfies all the requirements checked in the MATLAB model.

## Limitations

The calculations were based on a simplified 2D truss with perfectly pinned joints and members carrying only axial forces.

The calculated mass of 76.81 kg only includes the two longitudinal trusses. It does not include the deck, transverse beams, connections or lateral bracing.

I also assumed that the compression members were adequately supported against out-of-plane buckling. Uneven loading, vibration, local buckling and connection strength were not considered.

These would need to be checked before considering the design for actual construction.

## Future Work

If I were to continue working on this project, I would compare the Pratt design with a Warren truss and test different numbers of panels.

I would also include the weight of the deck and connections in the analysis and check how the structure behaves under uneven loading. A more complete analysis would need to consider lateral stability and aluminum-specific design standards.

## What I Learned

What interested me most about this project was how changing one parameter could improve one part of the design while making another part worse.

Initially, I expected a taller truss to be more efficient because the forces in the chords would decrease. However, the increase in member lengths and the need for larger sections made the taller designs heavier.

I also found it interesting that some members needed larger sections even though they were nowhere near yielding or buckling. Adding the slenderness limit increased the mass of my initial aluminum design by almost 15%.

This project helped me understand that designing a structure is not just about making it as strong or stiff as possible. It is also about understanding which requirements actually control the design and finding a balance between them.

## MATLAB Code and Results

- [Engineering notebook (PDF)]({{ '/assets/pratt_notebook.pdf' | relative_url }})
- [MATLAB script]({{ '/assets/pratt_final.m' | relative_url }})
- [Height comparison]({{ '/assets/images/aluminum_height_comparison.csv' | relative_url }})
- [Final member calculations]({{ '/assets/images/aluminum_final_members.csv' | relative_url }})

## References

- ENGRD 2020 Mechanics of Solids, Cornell University, Fall 2026. Portfolio project assignment and course notes.

- American Institute of Steel Construction (2022).
  [Specification for Structural Steel Buildings (ANSI/AISC 360-22)](https://welovesteelconstruction.ssi-steel.com/wp-content/uploads/2024/08/Specification-AISC-360-22_Specification-for-Structural-Steel-Buildings.pdf).
  Sections D1 and E2.

## AI Usage


I used Claude (Anthropic) as a checker, not to write code or make design decisions. I used it to get a roadmap of the analysis steps, confirm that my geometry, member forces and section calculations were correct, check whether AISC slenderness limits were reasonable to apply to aluminum, and review the published page for broken links. Partway through, I asked it to reduce its guidance and only confirm whether my steps were right.

I verified its answers with hand calculations of the support reactions and the midspan chord force (M/h), the equilibrium matrix rank and residual, and hand checks of the final section properties, L/r values, buckling factor of safety and mass.

Full conversation: [link to shared chat](https://claude.ai/share/af73ba1b-8311-4184-a55d-843d5885e7cc)
