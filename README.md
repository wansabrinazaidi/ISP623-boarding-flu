# Agent-Based Simulation of Seasonal Influenza Transmission and Adaptive Protective Behaviour in Malaysian Boarding Schools Using NetLogo

ISP623 Autonomous Agents, group project (30%), Universiti Teknologi MARA.

A NetLogo model of a fully residential school: 400 pupils (370 students and 30 prefects) and 20 teachers follow an hourly timetable through dorm rooms, classrooms, the dining hall, the surau, the field and the sick bay. Influenza spreads through contacts within rooms. Pupils adapt their protective behaviour, choose whether to report symptoms, and respond to six school policies (G0–G5). The design is documented in `report/ISP623_Group_Project_Report.docx` (Sections 3–6).

## Folder structure

```
model/
  boarding-flu.nlogo   interface, declarations, setup and go (open this in NetLogo)
  setup.nls            constants, school layout, agents, friendship network
  schedule.nls         clock, timetable, movement
  disease.nls          contacts, transmission, SEIR progression
  behaviour.nls        sensing, gossip, protection and reporting decisions
  policy.nls           governance strategies G0-G5 and the circuit-breaker
  metrics.nls          reporters for plots, monitors and BehaviorSpace
  tests.nls            verification tests (report Table 5.3)
experiments/           BehaviorSpace experiment definitions (copies of those inside the .nlogo)
data/raw/              BehaviorSpace CSV output (table format)
analysis/analyse.py    statistics (95% CI, Wilson, Kruskal-Wallis, Cliff's delta) and charts
report/                technical report
```

## Running the model

1. Install NetLogo 6.4 or later from https://ccl.northwestern.edu/netlogo/.
2. Open `model/boarding-flu.nlogo`. The `.nls` files must stay in the same folder.
3. Press **setup**, then **go**. Sliders and the **policy** chooser can be changed while the model runs.
4. Press **run tests** to run the verification tests. Results print in the Command Center.

## Running the experiments

Open **Tools → BehaviorSpace**. Run each experiment with **table output** only, and save the CSV into `data/raw/` with the experiment name as the file name (for example, `data/raw/E1-peer-influence-x-transmission.csv`). Running with all processor cores makes it faster. On a 4-core laptop a full run takes about 1 second, so all experiments together take roughly 75 minutes.

Each run seeds the random number generator with its BehaviorSpace run number, so every result can be reproduced exactly.

They can also be run without the GUI (from the repository folder; adjust the NetLogo path if needed):

```
"C:\Program Files\NetLogo 6.4.0\NetLogo_Console.exe" --headless --model model/boarding-flu.nlogo --experiment E1-peer-influence-x-transmission --table data/raw/E1-peer-influence-x-transmission.csv --threads 4
```

## Calibration

`transmission-prob` = 0.0097 was calibrated with experiment T7: one index case in a fully susceptible school with no behavioural response gives R₀ = 1.80 (95% CI 1.65–1.94, 400 runs).

| Experiment | Varies | Runs |
|---|---|---|
| E1-peer-influence-x-transmission | peer-influence × transmission-prob | 1,200 |
| E2-policy-x-compliance | policy × compliance | 1,200 |
| E3-isolation-x-exam-pressure | isolation-days × exam-pressure (G1) | 600 |
| E4-circuit-breaker | cb-threshold × cb-duration (G5) | 600 |
| S1-behaviour-on-off | adaptive-behaviour? × transmission-prob | 200 |
| T7-R0-calibration | single index case, no behaviour | 200 |

## Analysing the results

```
pip install pandas scipy matplotlib
python analysis/analyse.py data/raw analysis/output
```

The script writes charts (named after the report figures, e.g. `fig7_1_epidemic_curve.png`), summary tables (CSV) and `analysis/output/summary.md` with the numbers needed for Sections 7–8.

## Team workflow

Each member owns the modules listed in report Appendix B and commits their own work on their own branch. Use commit messages of the form `module: what changed` (for example, `behaviour: add fatigue decay`). The commit history is part of the assessment (code quality and individual contribution), so commit regularly under your own name:

```
git config user.name "Your Name"
git config user.email "your-student-email"
```
