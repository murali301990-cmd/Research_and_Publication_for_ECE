# Power Inductor and Magnetics Design (seed design guide)

## Inductance from the core A_L value
For a gapped ferrite core with inductance factor A_L:

L = A_L·N^2

## Peak flux density (saturation check)
Faraday's law gives the peak flux density at the peak current:

B_pk = L·I_pk / (N·A_e)

where
- N is the number of turns
- A_e is the effective core cross-section (m²)
- B_pk must stay below the core saturation flux density (about 0.3 T for power ferrite at 100 °C)

## Stored energy
E = L·I^2/2

## Worked example
A_L = 100 nH, N = 20, so L = 40 µH. With I_pk = 3 A and A_e = 0.00005 m² (50 mm²): B_pk = 0.12 T, well below saturation.

Core loss rises steeply with flux swing and frequency (Steinmetz equation), so check AC flux ripple as well as peak flux.
