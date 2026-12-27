<div align="center">

# AI Planning and Search

**Two projects in classical AI: automated planning in PDDL, and graph search implemented from scratch in Python.**

![PDDL](https://img.shields.io/badge/PDDL-2.1%20%2F%202.2-4B5563)
![Planner](https://img.shields.io/badge/planner-OPTIC-1F6FEB)
![Validator](https://img.shields.io/badge/validator-VAL-1F6FEB)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-notebooks-F37626?logo=jupyter&logoColor=white)
![networkx](https://img.shields.io/badge/networkx-validation-2C7BB6)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

---

## Projects

| | Project | What it does | Highlights |
|---|---|---|---|
| **1** | [**Multi-vehicle delivery planning**](delivery-planning-pddl/) | Models a campus parcel-delivery system in PDDL twice: once as a classical (instantaneous) planning problem, once as a temporal problem with durations, deadlines, opening hours, numeric capacity and concurrency. Solved with OPTIC and checked with VAL. | 28-action classical plan, 123-minute temporal schedule, 9 controlled experiments, every plan formally validated |
| **2** | [**Route search on a UK road network**](route-search-algorithms/) | Implements Uniform Cost Search and Enforced Hill-Climbing Search from scratch, then compares them with DFS, BFS, Greedy Best-First and A* on a 37-city graph from Glasgow to London. | Independent validation against networkx on all 1,369 start/goal pairs, 22 unit tests, 5 experiments on routes, heuristic quality and edge weights |

<table>
<tr>
<td width="50%"><img src="delivery-planning-pddl/figures/Figure_5.1_temporal_schedule.png" alt="Temporal delivery schedule found by OPTIC"></td>
<td width="50%"><img src="route-search-algorithms/figures/figure2.png" alt="Routes found by six search algorithms"></td>
</tr>
<tr>
<td align="center"><sub>Project 1: the temporal schedule OPTIC found (two drivers working in parallel, makespan 123 min)</sub></td>
<td align="center"><sub>Project 2: the Glasgow → London route found by each of the six algorithms</sub></td>
</tr>
</table>

---

## Repository structure

```text
.
├── delivery-planning-pddl/        Project 1: PDDL domains, problems, plans, experiments, report
│   ├── domain_classical.pddl      classical model (STRIPS + typing)
│   ├── domain_temporal.pddl       temporal model (durative actions, numeric fluents, TILs)
│   ├── problem_*.pddl             the two problem instances
│   ├── plans/                     validated plans from OPTIC and a hand-built schedule
│   ├── experiments/               modified problems and their planner / validator output
│   ├── development/               the model as it was built, version by version
│   ├── tools/run.sh               one command: syntax check → plan → validate
│   └── report/                    full written report (PDF) and BibTeX references
│
├── route-search-algorithms/       Project 2: search algorithms in Jupyter
│   ├── ucs.ipynb                  Uniform Cost Search, validation and tests
│   ├── ehcs.ipynb                 Enforced Hill-Climbing, 4 baselines, tests, experiments, figures
│   ├── annotated/                 the same notebooks with line-by-line beginner comments
│   ├── experiment_results.json    every experiment result as machine-readable data
│   ├── figures/                   the five figures used in the report
│   └── report/                    written report (PDF) and BibTeX references
│
├── LICENSE
└── README.md
```

---

## Skills demonstrated

- **Knowledge representation:** designing PDDL types, predicates and action schemas so that every real-world rule (capacity, permissions, restricted access, signatures) is enforced by a precondition rather than assumed.
- **Temporal reasoning:** durative actions with *at start / over all / at end* conditions, epsilon separation, mutual exclusion through claimed facts, timed initial literals for deadlines and opening hours, and makespan optimisation.
- **Algorithm implementation:** priority-queue search with lazy deletion, predecessor-based path reconstruction, breadth-first plateau escape in EHCS, and A* with node re-opening.
- **Verification:** formal plan validation with VAL; independent result checking against networkx's Dijkstra; unit tests on hand-built graphs whose answers can be checked by eye.
- **Experimental method:** one change per experiment, fixed random seeds, medians over repeated runs, and a clear separation between "the planner gave up" and "the problem is provably unsolvable".
- **Technical writing:** two full reports that explain design decisions, limitations and results.

---

## Getting started

Each project has its own README with full instructions. In short:

**Project 1 (PDDL).** You need the OPTIC planner and the VAL validator (not included, see [the project README](delivery-planning-pddl/README.md#how-to-run)). Then:

```bash
cd delivery-planning-pddl
sh tools/run.sh domain_classical.pddl problem_classical.pddl classical
sh tools/run.sh domain_temporal.pddl  problem_temporal.pddl  temporal 60
```

**Project 2 (Python).**

```bash
cd route-search-algorithms
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter lab                                            # open ucs.ipynb, then ehcs.ipynb
```

---

## Author

**Opeyemi Daniel Inioluwa**, MSc Machine Learning and Deep Learning, University of Strathclyde

[GitHub](https://github.com/Authur-p) · [LinkedIn](https://linkedin.com/in/daniel-opeyemi-i) · [Portfolio](https://authur-p.github.io)

## Licence

Code and PDDL files are released under the [MIT License](LICENSE). The written reports are © Opeyemi Daniel Inioluwa, all rights reserved.
