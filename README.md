# Silicon PN junctions in Sentaurus TCAD

**How sensitive is reverse current to well doping?** At 300 K, doubling both well concentrations increased the magnitude of the simulated reverse current **3,268× at −6 V**. The same change reduced forward current by **1.84% at +1 V**.

![Integrated diode reverse sweeps and abrupt junction forward sweeps](figures/sweeps.svg)

The left panel uses a logarithmic current scale and omits zero bias. The right panel compares a separate set of abrupt junctions. Case letters are local to each experiment. All currents are normalized by out-of-plane width.

[932 solver samples](results/sweeps.csv) · [Integrated diode inputs](integrated/) · [Rebuild instructions](#rebuild-in-sentaurus-workbench)

## Integrated diode

The 1.95 µm × 0.8 µm silicon structure contains a p-well inside an n-well. The model assumes a p-type substrate and 0.10 µm lateral n-well margins. Local refinement resolves the junction and contact edges.

| Doping profile | Finite-element mesh |
|---|---|
| ![Doping profile](figures/Geometry_Doping.png) | ![Refined mesh](figures/RefinedMesh.png) |

The device solver saves equilibrium, sweeps to −6 V, reloads equilibrium and independently sweeps to +1 V. The table shows signed p-contact total current.

| Case | Node | p-well (cm⁻³) | n-well (cm⁻³) | −6 V (A/µm) | +1 V (µA/µm) |
|---|---:|---:|---:|---:|---:|
| A | 2 | 5e18 | 5e17 | −1.70545e−10 | 513.26 |
| B | 25 | 5e18 | 1e18 | −1.91546e−8 | 503.66 |
| C | 21 | 1e19 | 5e17 | −1.73814e−9 | 513.46 |
| D | 29 | 1e19 | 1e18 | −5.57367e−7 | 503.81 |

Starting from A, doubling only the n-well concentration increased reverse current magnitude by **112×** (B). Doubling only the p-well concentration increased it by **10.2×** (C). The n-well change had a larger effect over this range.

### Where generation occurs

At −6 V in case D, the electric field reached approximately 1.69 × 10⁶ V/cm. The generation maps trace the boundary of the p-well. Their color scales differ, so matching colors cannot establish which mechanism contributes more terminal current. The sweep does not establish a unique breakdown voltage.

| Electric field | Band diagram along the cut |
|---|---|
| ![Field magnitude and vectors](figures/ElecField.png) | ![Band energies at X = 0.10 micrometers](figures/Reverse_bias_band_diagram.png) |
| **Band-to-band tunneling** | **Impact ionization** |
| ![Tunneling generation](figures/Band2BandG.png) | ![Impact ionization](figures/AvalancheGeneration.png) |

## Abrupt junctions

The [baseline](baseline/) uses equal boron and phosphorus concentrations of 10¹⁷ cm⁻³. With the n-terminal grounded, the p-terminal current reached **262.98 µA/µm at +1 V**.

The [parameterized study](doping/) fixes Wp at 1 µm and Wn at 5 µm. Both the absolute concentrations and their ratio vary, so these results cannot isolate the effect of swapping polarity alone.

| Case | Node | p_doping (cm⁻³) | n_doping (cm⁻³) | +1 V (µA/µm) |
|---|---:|---:|---:|---:|
| A | 2 | 1e16 | 1e16 | 12.56 |
| B | 9 | 1e18 | 1e20 | 371.47 |
| C | 12 | 1e20 | 1e16 | 46.58 |

## Rebuild in Sentaurus Workbench

1. Create three separate projects in a licensed Sentaurus installation. Add Structure Editor followed by Device in each project. Use the corresponding folder's `sde_dvs.cmd` and `sdevice_des.cmd` as inputs.
2. For baseline, retain the fixed mesh filename `sde_dvs_msh.tdr`. For doping, create one branch per row of [doping.csv](results/doping.csv) using Wp, Wn, p_doping and n_doping.
3. For integrated, use the two concentration columns in [integrated.csv](results/integrated.csv) as Structure Editor parameters. Set Device parameters `VR=-6` and `VD=1`. Current columns are reference outputs.
4. Preprocess and run Structure Editor. Inspect the mesh and contact names in Sentaurus Visual before running Device. Compare p-terminal OuterVoltage and TotalCurrent against [sweeps.csv](results/sweeps.csv). Node numbers may change when projects are rebuilt.

## Data sources

Developed during EE304 Semiconductor Physics Laboratory, Labs 4–6 and Challenge 1. The paired baseline inputs come from the Lab 5 project using the Lab 4 structure. The other inputs come from SimpleDiode_exp and EE304_TCAD_Challenge1. Personal headers, journal output comments and an automatic viewer launch were removed.

The sweep table contains the original p_reg or p_contact OuterVoltage and TotalCurrent columns from IV_n*, Forward_n* and Reverse_n* solver plots. The summary CSVs retain report rounding. The six spatial and band plots are panels from the original Sentaurus Visual screenshots. Full Workbench projects and binary outputs are excluded. The archived results were checked without rerunning Sentaurus.