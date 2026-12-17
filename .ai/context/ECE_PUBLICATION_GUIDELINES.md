# ECE Publication Guidelines (IEEE / APA / Figures)

## 1. Citation Style
- **IEEE (Primary)**: Numbered square-bracket citations `[1]`, `[2]` in order of appearance; include DOI or IEEE Xplore document ID when available.
- **APA (Secondary)**: Author-date `(Author, Year)` only when explicitly preparing non-IEEE reports.

## 2. Single-Line Diagrams (SLDs) & Schematics
- Export publication schematics and SLDs as crisp vector **SVG** or **300+ DPI PDF/PNG** with legible sans-serif labels (minimum 8 pt at final column width).
- Annotate node voltages, current directions, switching frequencies ($f_{sw}$), and component designators (`Q1`, `L1`, `C_bus`).

## 3. Oscilloscope & Simulation Figures
- Always label both axes with physical quantities and SI units (e.g., `Time (us)`, `V_DS (V)`, `I_L (A)`, `Magnitude (dB)`).
- Keep raw `.csv` captures untouched in `06_Lab_Testing_and_Verification/Scope_and_Logic_Captures/` and save plotted figures separately.
- Include sampling rate ($f_s$) and probe attenuation in figure captions when reporting switching transients or FFTs.
