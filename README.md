# Battery-Supercapacitor Hybrid Vehicle Modelling

MATLAB/Simulink model of a battery-supercapacitor hybrid energy storage system (HESS) for electric vehicles.

This repository accompanies the paper:

> S. Sahu, R. Dutt and A. Acharyya, "Control Strategy for Efficient Utilisation of Regenerative Power through Optimal Load Distribution in Hybrid Energy Storage System," *2021 IEEE International Symposium on Circuits and Systems (ISCAS)*, 2021.
> DOI: [10.1109/ISCAS51556.2021.9401476](https://doi.org/10.1109/ISCAS51556.2021.9401476) · [IEEE Xplore](https://ieeexplore.ieee.org/document/9401476)

![Poster preview](docs/poster-preview.png)

The ISCAS 2021 poster is in [`docs/ISCAS-2021-poster.pdf`](docs/ISCAS-2021-poster.pdf). It has the circuit diagrams, the cascaded control blocks and all the simulation plots.

## What this project is

An EV battery gives high energy density, and a supercapacitor (SC) gives high power density. Together they form a hybrid energy storage system. The SC supplies acceleration peaks and captures regenerative braking energy, so the battery sees lower discharge currents, which helps its health and life.

The paper proposes a **control strategy that splits the power demand between the battery and the SC and makes better use of regenerative braking energy**. It uses simple PID/PI controllers, with no machine learning or complex optimization, so it is low-cost and easy to implement.

### Proposed topology

The battery and SC are connected in parallel and separated by a diode, as in the state-of-the-art topology of Pancholi et al. (ICICIC 2017). The paper adds two things:

- a **DC/DC boost converter** between the battery and the SC, with a controller (`cb1`) that limits battery discharge current, and
- a **dedicated charging path** with its own controller (`cb2`), so the battery can be charged from regenerative braking power when the SC is nearly full.

### Control blocks

| Block | Purpose | Structure |
|-------|---------|-----------|
| `cb1`: battery discharge control | Sets the boost converter duty cycle from SC voltage and inductor current | Cascaded PI. The outer loop turns the SC voltage error (`Vref - Vsc`) into an inductor-current reference. The inner loop turns the current error into a duty ratio, which goes to a PWM. |
| `cb2`: battery charge control | Charges the battery from regenerative power when the SC is nearly full (active only when `Vsc` > 58 V) | Cascaded PID. The outer loop turns the battery voltage error into a charging-current reference, limited to 10% of battery capacity (Ah). The inner loop turns the current error into a duty ratio, which goes to a PWM. |

The SC reference voltage `Vref` depends on vehicle speed. At higher speed `Vref` is lower, which leaves room in the SC to absorb regenerative energy.

| Vehicle speed `v` | `Vref` |
|-------------------|-------:|
| v < 3 m/s | 58.5 V |
| 3 to 7 m/s | 54 V |
| 7 to 10 m/s | 50 V |
| v >= 10 m/s | 48 V |

[`matlab/vref_lookup.m`](matlab/vref_lookup.m) implements this schedule.

## Simulation setup

| Item | Value |
|------|-------|
| Tools | MATLAB, Simulink, Simscape |
| Vehicle | 500 kg model with a permanent-magnet DC motor |
| Drive cycle | NYCC (New York City Cycle), with frequent speed changes and a lot of regenerative energy. A single 1.8 km run was simulated |
| Battery | 48 V, 12.6 Ah |
| Supercapacitor | 50 F, 60 V maximum, ESR 0.1 mOhm |
| Scenarios compared | (i) battery only, (ii) battery and SC in parallel separated by a diode (state of the art), (iii) the proposed topology and controllers |

## Results (from the paper)

- Battery SOC at the end of the run improved from **84% to 94.4%** compared with a battery-only system (a gain of 10.4 percentage points).
- Depth of discharge improved by **10.4%**, which extends range on a single charge.
- Maximum battery discharge current was **reduced by more than half** compared with the battery-only system.
- The SC supplies peak power in the proposed design. In the state-of-the-art parallel topology it fails to.
- Converter current is kept below 60 A. Regenerative charging current into the battery is limited to 1.2 A.

The poster and the paper have the figures: power split between battery and SC, SC voltage, battery currents and the SOC comparison.

## Repository contents

```
README.md
CITATION.cff
docs/
  ISCAS-2021-poster.pdf   conference poster
  poster-preview.png      preview image used in this README
matlab/
  vref_lookup.m      speed-dependent SC reference voltage (from the paper)
```

The Simulink model files (`.slx`) are not yet in this repository. They will be added under `model/`.

## Citation

If you use this work, please cite the paper above. GitHub's "Cite this repository" button uses [`CITATION.cff`](CITATION.cff). BibTeX:

```bibtex
@inproceedings{sahu2021control,
  author    = {Sahu, Souris and Dutt, Rashi and Acharyya, Amit},
  title     = {Control Strategy for Efficient Utilisation of Regenerative Power through Optimal Load Distribution in Hybrid Energy Storage System},
  booktitle = {2021 IEEE International Symposium on Circuits and Systems (ISCAS)},
  year      = {2021},
  doi       = {10.1109/ISCAS51556.2021.9401476}
}
```

## Acknowledgement

AESICD Laboratory, Indian Institute of Technology Hyderabad. The work was partially funded by the Science and Engineering Research Board (SERB), Government of India, under the IMPRINT program (grant IMP/2018/000375). CAD tools were supported under the Special Manpower Development Program (SMDP) of MeitY, Government of India.
