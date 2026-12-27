# Route Search on a UK Road Network

**Uniform Cost Search and Enforced Hill-Climbing Search implemented from scratch in Python, validated independently against networkx, and compared with DFS, BFS, Greedy Best-First Search and A\* on a 37-city graph from Glasgow to London.**

![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![Jupyter](https://img.shields.io/badge/Jupyter-notebooks-F37626?logo=jupyter&logoColor=white)
![heapq](https://img.shields.io/badge/priority%20queue-heapq-4B5563)
![networkx](https://img.shields.io/badge/networkx-independent%20check-2C7BB6)
![Tests](https://img.shields.io/badge/tests-22%20passing-success)
![Validation](https://img.shields.io/badge/1%2C369%20pairs-0%20failures-success)

**[Read the full technical report (PDF)](report/Route_Search_Report.pdf)**

---

## Contents

1. [Overview](#overview)
2. [Headline results](#headline-results)
3. [The dataset](#the-dataset)
4. [Implementation](#implementation)
5. [Verification](#verification)
6. [Experiments](#experiments)
7. [Key findings](#key-findings)
8. [Repository layout](#repository-layout)
9. [How to run](#how-to-run)
10. [References](#references)

---

## Overview

| | |
|---|---|
| **Task** | find a route from **Glasgow** to **London** on a weighted, undirected graph of UK cities |
| **Implemented** | **UCS** (`ucs.ipynb`), **EHCS** (`ehcs.ipynb`), plus DFS, BFS, GBFS and A\* as baselines |
| **Edge weights** | road distances in kilometres |
| **Heuristic** | supplied estimate of distance to London, checked for admissibility and consistency |
| **Ground truth** | networkx shortest-path distances, used only to check results, never inside a search |

<p align="center"><img src="figures/figure1.png" width="560" alt="The UK city graph with road distances"></p>

---

## Headline results

**Experiment A: Glasgow → London** (optimum 633 km; median of 51 timed runs)

| Algorithm | Cost (km) | Roads | Cities expanded | Max frontier | Optimal? |
|---|---:|---:|---:|---:|:---:|
| DFS | 1,399 | 17 | 29 | 33 | ✗ |
| BFS | 659 | 6 | 24 | 11 | ✗ |
| **UCS** | **633** | 6 | 26 | 9 | ✓ |
| GBFS | 729 | 7 | 7 | 17 | ✗ |
| A\* | 633 | 6 | 15 | 16 | ✓ |
| **EHCS** | 729 | 7 | **7** | **5** | ✗ |

The optimal route is **Glasgow → Edinburgh → Newcastle → Leeds → Manchester → Birmingham → London**.

<p align="center"><img src="figures/figure2.png" alt="The route each algorithm found"></p>

- **UCS** guarantees the cheapest route.
- **A\*** finds the same route while expanding 42% fewer cities (15 vs 26).
- **EHCS** is the most frugal (7 expansions, a frontier of only 5), but it follows the heuristic through Belfast and pays 96 km extra.

<p align="center"><img src="figures/figure3.png" alt="Path cost, cities expanded and median time for each algorithm"></p>

---

## The dataset

The graph data (cities, roads, heuristic) is stored separately from the algorithms. The data is checked **before** any experiment, and problems are reported rather than silently fixed.

| Check | Finding |
|---|---|
| Size | 37 cities, 68 rows in the edge list, **67** roads stored, 37 heuristic values |
| Duplicate edges | row 52 (Southampton–Bristol, 107 km) repeats row 20 with the same weight, so it is stored once |
| Undefined cities, inconsistent weights | none |
| Heuristic admissibility | the supplied h **overestimates** the true distance at 10 cities, so it is not admissible |
| Heuristic consistency | **inconsistent** on 5 roads |
| Plateaus | Coleraine, Lisburn and Sunderland have no neighbour with a lower h, so plain hill climbing would stop there |

Because the supplied heuristic is not admissible, A\* is **not guaranteed** to be optimal on this graph. Experiment B shows this happening.

---

## Implementation

### Uniform Cost Search (`ucs.ipynb`)

- **Priority queue** (`heapq`) ordered by accumulated path cost g(n).
- **Lazy deletion:** when a cheaper route to a city is found, a new entry is pushed and the dearer one is skipped when it is popped. Both events are counted (`cost_improvements`, `stale_skipped`).
- **Goal test on expansion**, not on generation, which is what makes UCS optimal.
- **Predecessor map** for path reconstruction.
- **Robust inputs:** unknown cities and `None` return `invalid_input` without searching; unreachable goals return `no_path` after exploring the reachable component; start = goal returns a 0 km path.
- **Uniform result record** for every algorithm: `status`, `path`, `cost`, and statistics (`expanded`, `generated`, `max_frontier`, `time`).

### Enforced Hill-Climbing Search (`ehcs.ipynb`)

EHCS (Hoffmann and Nebel, 2001) keeps one current city. From it, `bfs_improve` runs a **breadth-first search until it finds any city with a strictly lower h**, then jumps there and repeats. Because the search is breadth-first, EHCS can cross plateaus and climb out of local minima that would trap plain hill climbing. It stays incomplete (it can stop when nothing better is reachable) and it is not optimal.

### Baselines

DFS, BFS, GBFS and A\* share the same graph code, result format and tests, so all six algorithms are compared like for like. A\* re-opens a closed city when it finds a cheaper route, which matters here because the heuristic is inconsistent.

---

## Verification

Results are never trusted just because a search returned them.

**Independent validator.** `validate()` checks each result without using the search code:

- the path starts and ends at the right cities;
- every step is a real road;
- the reported cost equals the sum of the road lengths;
- the cost matches the networkx optimum where optimality is claimed.

**UCS against networkx on every pair:** 37 × 37 = **1,369 start/goal pairs, 0 failures**.

**Unit tests** on tiny hand-made graphs where the right answer can be checked by eye:

| `ucs.ipynb` (10 tests) | `ehcs.ipynb` (12 tests) |
|---|---|
| path reconstruction | bidirectional roads and cycles (all six algorithms) |
| adjacency and cost | invalid inputs (all six) |
| bidirectional roads | unsuccessful search (all six) |
| cycles and repeated nodes | start = goal (all six) |
| equal-cost paths | equal heuristic values |
| cheaper-path update and duplicate entries | BFS finds fewest roads, not fewest km |
| invalid inputs | A\* re-opens with an inconsistent heuristic |
| disconnected graph | EHCS through a non-improving city |
| start = goal | EHCS through an equal-h city |
| UCS invariant on the real graph | EHCS stops when nothing better is reachable |
| | EHCS invariant on the real graph |
| | expected sub-optimality is not an error |

All 22 tests pass.

---

## Experiments

Every experiment works on a **copy** of the data. The original edge list is never modified. Timings are medians of 51 runs, and the random perturbation uses a fixed seed (823) so it can be repeated. All results are saved to [`experiment_results.json`](experiment_results.json).

### B: Multiple routes

Seven starts chosen to cover different regions, route lengths and connectivity:

| Start | Why chosen | Optimum (km) | Optimal algorithms |
|---|---|---:|---|
| Glasgow | baseline | 633 | UCS, A\* |
| Aberdeen | far north, dead end | 754 | BFS, UCS, A\* |
| Lisburn | its only neighbour has a *higher* h | 575 | BFS, UCS, A\* |
| Plymouth | south-west dead end | 322 | **UCS only** |
| Hull | northern dead end | 363 | BFS, UCS, A\* |
| Bath | heavily connected; h overestimates here | 134 | **UCS only** |
| Cambridge | one road from London | 93 | all six |

At Plymouth and Bath, **A\* returns a sub-optimal route** (357 km and 169 km). This is exactly what an inadmissible heuristic allows.

**Across all 37 starts:**

<p align="center"><img src="figures/figure5.png" alt="Optimal paths and total cities expanded across 37 starts"></p>

| | DFS | BFS | UCS | GBFS | A\* | EHCS |
|---|---:|---:|---:|---:|---:|---:|
| Optimal (out of 37) | 3 | 29 | **37** | 15 | 30 | 15 |
| Total cities expanded | 848 | 487 | 570 | 130 | 212 | **130** |

### C: Heuristic quality

| Heuristic | Overestimates at | Inconsistent roads | A\* optimal | A\* total expanded | GBFS / EHCS optimal |
|---|---:|---:|---:|---:|---:|
| supplied | 10 cities | 5 | 30 / 37 | 212 | 15 / 37 |
| scaled × 0.68 | **0** | **0** | **37 / 37** | 260 | 15 / 37 |
| noisy ± 30% | 19 cities | 24 | 22 / 37 | 177 | 14 / 37 |

0.68 sits just below the smallest ratio of true distance to h (Bristol: 115 / 169 = 0.6805), so scaling by it makes the heuristic admissible and consistent. A\* then becomes optimal everywhere, at the price of 23% more expansions. This is the classic trade-off between accuracy and informativeness.

### D: Edge-weight sensitivity

| Change | New optimum | UCS | A\* | BFS | GBFS / EHCS |
|---|---:|---:|---:|---:|---:|
| D1: Edinburgh–Newcastle 119 → 160 km (roadworks on the optimal route) | 659 | 659 ✓ | 659 ✓ | 659 ✓ | 729 |
| D2: Belfast–Newcastle 115 → 80 km (a faster ferry) | 624 | 624 ✓ | 624 ✓ | 624 ✓ | 694 |

UCS and A\* adapt to the new costs. GBFS and EHCS follow the same heuristic path regardless, because they ignore g(n).

### E: Edge cases

| Case | Expected | Observed (all six) |
|---|---|---|
| start = goal | success, 0 km | ✓ |
| misspelt city (`"Londn"`) | `invalid_input`, no search | ✓ |
| isolated city (Inverness, no roads) | `no_path` after the reachable cities | ✓ |
| Northern Ireland cut off | `no_path` from Belfast | ✓ |
| cycles and several routes to one city | every algorithm terminates; UCS replaces dearer routes (3 improvements, 3 stale entries skipped) | ✓ |
| two equal-cost optimal routes | UCS and A\* return a 633 km route | ✓ |
| dead end with a worse neighbour (Lisburn) | EHCS escapes via BFS | ✓ (645 km) |
| reverse tie-breaking (Z → A) | UCS, GBFS, A\*, EHCS unchanged; DFS and BFS change | ✓ |

<p align="center"><img src="figures/figure4.png" width="640" alt="Heuristic value along the EHCS path from Glasgow and from Lisburn"></p>

*Above: h along the EHCS path. From Lisburn, the first step goes **up** (511 → 518), which plain hill climbing would never take. EHCS's breadth-first step makes it possible.*

---

## Key findings

1. **UCS is the only algorithm optimal from every start**, because it relies on true costs alone.
2. **A\* is the most efficient optimal search when its heuristic is admissible.** With the supplied (inadmissible) heuristic it was wrong at 7 of 37 starts. Scaled to be admissible, it was right at all 37.
3. **EHCS and GBFS are the cheapest to run** (130 expansions over 37 searches), but only optimal 15 times out of 37. Their quality is only as good as the heuristic.
4. **BFS minimises roads, not kilometres**, so it is optimal only where those coincide (29 of 37).
5. On a graph this small every search takes well under a millisecond, so **cities expanded** and **frontier size** are better measures of cost than wall-clock time.

---

## Repository layout

```text
route-search-algorithms/
├── ucs.ipynb                  data checks, UCS, validation, 10 tests
├── ehcs.ipynb                 EHCS, baselines, 12 tests, experiments A–E, figures
├── annotated/
│   ├── ucs_annotated.ipynb    same code with line-by-line beginner comments
│   └── ehcs_annotated.ipynb
├── experiment_results.json    all experiment results (A–D) as data
├── figures/
│   ├── figure1.png            the UK city graph
│   ├── figure2.png            the route each algorithm found
│   ├── figure3.png            cost, expansions and time (Glasgow → London)
│   ├── figure4.png            h along the EHCS path (Glasgow, Lisburn)
│   └── figure5.png            optimality and effort over 37 starts
└── report/
    ├── Route_Search_Report.pdf
    └── references.bib
```

The notebooks in `annotated/` contain the same code with comments that explain every step for a reader new to search algorithms. Start there if you are learning.

---

## How to run

Tested with Python 3.12, networkx 3.7 and matplotlib 3.11.

```bash
cd route-search-algorithms
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
jupyter lab
```

Or, with [uv](https://docs.astral.sh/uv/):

```bash
uv venv && uv pip install -r requirements.txt && uv run jupyter lab
```

Open **`ucs.ipynb`** first, then **`ehcs.ipynb`**, and choose *Run → Run All Cells*. Each notebook is self-contained: it builds the graph, checks the data, runs its tests, and (for `ehcs.ipynb`) re-runs every experiment and regenerates the figures and `experiment_results.json`.

To search a different route, change `START` (and `GOAL`, if you also supply a heuristic for that goal) near the top of either notebook.

---

## References

1. S. Russell and P. Norvig (2021). *Artificial Intelligence: A Modern Approach*, 4th ed. Pearson.
2. E. W. Dijkstra (1959). A note on two problems in connexion with graphs. *Numerische Mathematik* 1.
3. P. E. Hart, N. J. Nilsson and B. Raphael (1968). A formal basis for the heuristic determination of minimum cost paths. *IEEE Transactions on Systems Science and Cybernetics* 4(2).
4. A. Martelli (1977). On the complexity of admissible search algorithms. *Artificial Intelligence* 8(1).
5. J. Hoffmann and B. Nebel (2001). The FF planning system: fast plan generation through heuristic search. *JAIR* 14.
6. A. Hagberg, D. Schult and P. Swart (2008). Exploring network structure, dynamics, and function using NetworkX. *SciPy 2008*.
7. J. D. Hunter (2007). Matplotlib: a 2D graphics environment. *Computing in Science & Engineering* 9(3).

BibTeX entries are in [`report/references.bib`](report/references.bib).
