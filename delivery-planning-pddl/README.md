# Multi-Vehicle Delivery Planning

**A campus parcel-delivery system modelled in PDDL, first as a classical planning problem and then as a temporal one with durations, a deadline, opening hours, numeric capacity and concurrency. Solved with the OPTIC planner and formally validated with VAL.**

![PDDL](https://img.shields.io/badge/PDDL-2.1%20%2F%202.2-4B5563)
![Planner](https://img.shields.io/badge/planner-OPTIC-1F6FEB)
![Validator](https://img.shields.io/badge/validator-VAL%204-1F6FEB)
![Docker](https://img.shields.io/badge/runs%20in-Docker-2496ED?logo=docker&logoColor=white)
![Plans](https://img.shields.io/badge/all%20plans-VAL%20valid-success)

**[Read the full technical report (PDF, 22 pages)](report/Delivery_Planning_Report.pdf)**

---

## Contents

1. [The problem](#the-problem)
2. [Results at a glance](#results-at-a-glance)
3. [Classical model](#classical-model)
4. [Temporal model](#temporal-model)
5. [Experiments](#experiments)
6. [Classical vs temporal](#classical-vs-temporal)
7. [Repository layout](#repository-layout)
8. [How to run](#how-to-run)
9. [How the model was built](#how-the-model-was-built)
10. [References](#references)

---

## The problem

Five campus locations are joined by six two-way roads. Two drivers share two vans of different sizes and must deliver four packages, each with its own rules. The plan must finish with both vans parked and both drivers on foot at the depot.

<p align="center"><img src="figures/Figure_1.1_road_network.png" width="760" alt="Road network with road lengths, drive and walk times and starting positions"></p>

| Object | Type | Starts at | Rules |
|---|---|---|---|
| `depot`, `tic`, `barony_hall`, `livingstone_tower`, `royal_college` | location | n/a | `royal_college` is restricted |
| `authur` | driver | depot (on foot) | the only driver allowed to hand over p1 |
| `xavier` | driver | livingstone_tower (on foot) | the only driver allowed to hand over p4 |
| `van_big` | van | depot | 2 shelves (classical) / 3 units (temporal); padded, so it may carry the fragile p3; too tall for Royal College |
| `van_small` | van | barony_hall | 1 shelf / 1 unit; may enter every location |

| Package | Route | Size (temporal) | Requirement |
|---|---|---|---|
| p1 | depot → royal_college | 1 | signed for by authur; must travel in van_small (height barrier); temporal model: only while Royal College is open, 10:00–11:30 |
| p2 | barony_hall → tic | 1 | none |
| p3 | depot → livingstone_tower | 2 | fragile, so van_big only; temporal model: deadline 10:00 |
| p4 | tic → barony_hall | 1 | signed for by xavier |

No single van or driver can do the job alone: p1 needs van_small and authur, p3 needs van_big, and p4 needs xavier. So every valid plan must coordinate both drivers and both vans.

---

## Results at a glance

| | Classical | Temporal |
|---|---|---|
| Plan | 28 instantaneous actions | 37 durative actions |
| Quality measure | plan length | makespan **123.012 min** (09:00 → 11:03) |
| Search effort (OPTIC) | 368 states, 0.19 s | 5,024 states, about 14 s |
| Validation | VAL: plan valid | VAL: plan valid |
| Concurrency | none | 239 min of work done in 123 min |
| Best known plan | 26 actions (Fast Downward, optimal configuration, VAL valid) | 85.004 min (hand-built schedule, VAL valid) |

The last row is the main lesson: OPTIC is a **satisficing** planner. Its plans are valid, but not necessarily the best. A hand-built temporal schedule beats OPTIC's by 38 minutes.

---

## Classical model

[`domain_classical.pddl`](domain_classical.pddl) · [`problem_classical.pddl`](problem_classical.pddl) · requirements `:strips :typing`

**Types:** `location`, `driver`, `van`, `package`, `shelf`.

**Predicates (12), in three groups:**

- *Road map:* `connects`
- *Changing state:* `driver-at`, `van-at`, `operating-van`, `no-driver`, `package-at`, `on-shelf`, `shelf-empty`
- *Static rule tables:* `shelf-of`, `may-carry`, `may-handover`, `may-enter`

**Actions (6):**

| Action | Needs | Deletes | Adds |
|---|---|---|---|
| `walk d from to` | `driver-at d from`, `connects from to` | `driver-at d from` | `driver-at d to` |
| `board-van d v l` | `driver-at d l`, `van-at v l`, `no-driver v` | `driver-at d l`, `no-driver v` | `operating-van d v` |
| `leave-van d v l` | `operating-van d v`, `van-at v l` | `operating-van d v` | `driver-at d l`, `no-driver v` |
| `drive-van d v from to` | `van-at v from`, `connects from to`, `operating-van d v`, `may-enter v to` | `van-at v from` | `van-at v to` |
| `load-van d v l p s` | `van-at v l`, `operating-van d v`, `package-at p l`, `may-carry v p`, `shelf-of s v`, `shelf-empty s` | `package-at p l`, `shelf-empty s` | `on-shelf p s` |
| `unload-van d v l s p` | `van-at v l`, `operating-van d v`, `shelf-of s v`, `on-shelf p s`, `may-handover d p` | `on-shelf p s` | `package-at p l`, `shelf-empty s` |

**Design choices:**

- **One fact per position.** A driver is either `driver-at` a place or `operating-van` a van, never both. A package is either `package-at` a place or `on-shelf` in a van. This makes "a driver in two vans" or "a van with two drivers" impossible by construction.
- **Capacity as shelf objects.** Each van owns shelves, each holding one package. This keeps the model pure STRIPS, at the cost of identical packages and some symmetric states.
- **Rules as permission tables.** The fragile, signature and access rules are each one static predicate checked by one precondition, so adding a rule means adding facts, not rewriting actions. For example, `(may-enter van_big royal_college)` is simply absent.

**Result.** VAL's parser reports no errors. OPTIC returns a [28-action plan](plans/classical_baseline_optic.txt) after 368 states, and VAL accepts it. authur takes van_small with p1 to Royal College while xavier delivers p3, p2 and p4 with van_big.

---

## Temporal model

[`domain_temporal.pddl`](domain_temporal.pddl) · [`problem_temporal.pddl`](problem_temporal.pddl) · requirements `:strips :typing :durative-actions :numeric-fluents :timed-initial-literals`

The same six actions become **durative**. Travel time depends on road length.

| Action | Duration (min) | At start | Over all | At end |
|---|---|---|---|---|
| `walk` | 12 × road-length | needs and deletes `driver-at d from` | `connects` | adds `driver-at d to` |
| `board-van` | 2 | claims `driver-at`, `no-driver`, `van-free` | `van-at v l` | adds `operating-van`, `van-free` |
| `leave-van` | 2 | claims `operating-van`, `van-free` | `van-at v l` | adds `driver-at`, `no-driver`, `van-free` |
| `drive-van` | 3 × road-length | claims `van-at v from`, `van-free`; checks `may-enter` | `connects`, `operating-van` | adds `van-at v to`, `van-free` |
| `load-van` | 3 | claims `package-at`, `van-free`; checks `space-used + size ≤ capacity`; increases `space-used` | `van-at`, `operating-van` | adds `package-in`, `van-free` |
| `unload-van` | 5 | claims `package-in`, `van-free`; checks `may-handover` | `van-at`, `operating-van`, `open l` | needs `in-time p`; adds `package-at`; decreases `space-used` |

**One rule places every condition and effect:** an action *claims* what it uses at the start, *requires* what must stay true throughout, and *releases* its results at the end. Consequences:

- A walking driver has no location, so they cannot board a van mid-walk.
- `drive-van` deletes `van-at` at start, and loading, unloading and leaving need `van-at` over all, so none of them can happen while the van is moving.
- A `van-free` lock, claimed and released by every van action, stops one van doing two things at once.
- `space-used` rises at the *start* of a load and falls at the *end* of an unload, so two overlapping loads can never both see the old value and overfill a van.

**Capacity becomes numeric** (`size-package`, `capacity-van`, `space-used`), so packages can differ in size. p3 is a 2-unit box, and van_big (3 units) can carry it with one small package.

**Time windows use timed initial literals** (time 0 = 09:00):

```lisp
(at 60  (open royal_college))         ; Royal College opens at 10:00
(at 150 (not (open royal_college)))   ; and closes at 11:30
(at 60  (not (in-time p3)))           ; p3's deadline passes at 10:00
(:metric minimize (total-time))
```

**Result.** OPTIC found four successively better plans (132.023 → 129.012 → 126.013 → **123.012 min**) and the final [37-action schedule](plans/temporal_baseline_optic.txt) is VAL-valid. p3 is delivered at 48–53 min (before its deadline), and p1 at 89–94 min (inside opening hours).

<p align="center"><img src="figures/Figure_5.1_temporal_schedule.png" alt="Temporal schedule found by OPTIC"></p>

The schedule is valid but wasteful: authur spends the first 72 minutes walking to Barony Hall and back. A [hand-constructed plan](plans/temporal_hand_constructed.txt) in which authur takes van_big at once finishes in **85.004 min** and is also VAL-valid.

---

## Experiments

Each experiment changes **one line** of a copy of the problem. The domain is never changed. OPTIC used default settings (60 s per temporal run), and every plan found was validated with VAL. A configuration is only called unsolvable if the planner proves it or a written argument shows it.

### Classical model

| Configuration | Change | Solvable? | Actions | States | Time (s) | VAL |
|---|---|---|---|---|---|---|
| Baseline | n/a | yes | 28 | 368 | 0.19 | valid |
| [Exp 1](experiments/classical/exp1_bigvan_one_shelf.pddl) | van_big has one shelf | yes | 32 | 575 | 0.26 | valid |
| [Exp 2](experiments/classical/exp2_road_closed.pddl) | TIC–Royal College road closed | yes | 34 | 271 | 0.08 | valid |
| [Exp 3](experiments/classical/exp3_no_signature.pddl) | signature rule removed | yes | 32 | 394 | 0.22 | valid |
| [Exp 4](experiments/classical/exp4_no_van_access.pddl) | no van may enter Royal College | **no**, proved by OPTIC before search | n/a | n/a | n/a | n/a |

Exp 1 and Exp 3 show satisficing behaviour: the baseline plan is still valid in both, yet OPTIC returns *longer* plans because it follows a different search path.

**Cross-check with Fast Downward** ([`experiments/classical/fd_val/`](experiments/classical/fd_val/)). The same problems were also solved with Fast Downward, using LAMA (`*.lama.*`) and an optimal configuration (`*.opt.*`). The optimal plans and the OPTIC plans were all checked with VAL (8 reports, all *Plan valid*). The optimal lengths are 26 (baseline), 28 (Exp 1), 28 (Exp 2) and 24 (Exp 3), so OPTIC's baseline plan is 2 actions longer than the shortest possible. Fast Downward also proves Exp 4 unsolvable.

### Temporal model

| Exp | Change | Outcome | Makespan (min) | States | Time (s) | Interpretation |
|---|---|---|---|---|---|---|
| A | none (baseline) | plan found, improved 4 times | 123.012 | 5,024 | 13.8 | OPTIC is satisficing and anytime |
| B | analysis of A | overlaps identified | n/a | n/a | n/a | 239 min of actions within 123 min |
| [C1](experiments/temporal/expC1_deadline30.pddl) | p3 deadline 10:00 → 09:30 | plan found | 114.006 | 2,026 | 1.7 | a tighter deadline steered OPTIC to a better plan |
| [C2](experiments/temporal/expC2_deadline20.pddl) | p3 deadline → 09:20 | no plan in 60 s | n/a | n/a | n/a | **infeasible:** p3 cannot arrive before about 22 min |
| [D1](experiments/temporal/expD1_bigvan_cap2.pddl) | van_big capacity 3 → 2 | plan found | 123.012 | 5,278 | 5.0 | unchanged: p3 travels alone in OPTIC's plan |
| [D2](experiments/temporal/expD2_bigvan_cap1.pddl) | van_big capacity → 1 | no plan in 60 s | n/a | n/a | n/a | **infeasible:** p3 (size 2) only fits van_big |
| [D3](experiments/temporal/expD3_rc_closes_90.pddl) | Royal College closes 11:30 → 10:30 | plan found | 114.006 | 3,564 | 2.2 | a tighter window also gave a better plan |

**C2 lower bound.** The fastest possible delivery of p3 is board-van (2) + load-van (3) + drive depot → Barony Hall → Livingstone Tower (12) + unload-van (5) = **22 minutes**. That is later than a 20-minute deadline, so no plan can exist. OPTIC "not finding a plan" alone proves nothing. This argument does.

**Why tighter constraints helped (C1, D3).** Tightening a window can never improve the *best possible* plan, but it removed wasteful options from OPTIC's search, so the plan it returned improved.

---

## Classical vs temporal

| Aspect | Classical | Temporal |
|---|---|---|
| Optimised | nothing timed; OPTIC's "metric 0.017" only counts steps | makespan (total-time), in minutes |
| Plan | sequence of 28 actions | schedule of 37 actions, ending at 123.012 min |
| Concurrency | none | both drivers work in parallel |
| Deadlines, opening hours | cannot be expressed | timed initial literals |
| Capacity | shelf objects (true/false facts) | numbers, so packages can differ in size |
| Mutual exclusion | not needed | claim at start / release at end, plus a `van-free` lock |
| Search effort | 368 states, 0.19 s | 5,024 states, about 14 s |
| Unsolvability | OPTIC proves it (Exp 4) | OPTIC does not terminate (C2, D2), so reasoning is needed |

In the classical model a 48-minute walk costs the same as a 2-minute boarding. Once durations exist, walking becomes expensive and good schedules favour vans. The temporal model is far more realistic, but harder to solve and harder to prove unsolvable.

---

## Repository layout

```text
delivery-planning-pddl/
├── domain_classical.pddl              classical domain (STRIPS + typing)
├── problem_classical.pddl             classical problem
├── domain_temporal.pddl               temporal domain (durative actions, numeric fluents, TILs)
├── problem_temporal.pddl              temporal problem
├── plans/
│   ├── classical_baseline_optic.txt   28 actions, VAL valid
│   ├── temporal_baseline_optic.txt    37 actions, makespan 123.012
│   ├── temporal_hand_constructed.txt  28 actions, makespan 85.004
│   └── temporal_exp*.txt              plans for experiments C1, D1, D3
├── experiments/
│   ├── classical/                     Exp 1–4 problems
│   │   ├── optic_output/              OPTIC logs and plans
│   │   └── fd_val/                    Fast Downward plans, statistics and VAL reports
│   └── temporal/                      C1, C2, D1, D2, D3 problems
├── development/                       v1 → v6, the model as it was built
├── tools/run.sh                       syntax check → plan → validate, in one command
│                                      (add OPTIC and VAL binaries yourself, see How to run)
├── docker-compose.yaml, optic.Dockerfile
├── figures/                           road network and temporal schedule
└── report/
    ├── Delivery_Planning_Report.pdf      full technical report (22 pages)
    └── references.bib
```

---

## How to run

### 1. Get the tools

The planner and validator binaries are **not** included in this repository.

- **OPTIC**, the temporal planner (Benton, Coles and Coles, 2012). A Linux build (`optic-cplex`) is available from the [KCL Planning group](https://nms.kcl.ac.uk/planning/software/optic.html). Place the binary in this folder as `optic-cplex`.
- **VAL**, the plan validator (Howey, Long and Fox, 2004), from [KCL-Planning/VAL](https://github.com/KCL-Planning/VAL). Place its `Parser` and `Validate` executables in `tools/` as `tools/parser` and `tools/validate`.

### 2. Start the container

OPTIC is a Linux binary, so it runs in a small Alpine container. The folder is mounted inside it, so results appear on your machine.

```bash
COMPOSE_PROJECT_NAME=optic docker compose up -d --build
docker exec -it optic sh
```

### 3. Plan and validate

Inside the container, one command checks the syntax, runs OPTIC, keeps its best plan and validates it with VAL:

```bash
# sh tools/run.sh DOMAIN PROBLEM NAME [SECONDS]
sh tools/run.sh domain_classical.pddl problem_classical.pddl classical
sh tools/run.sh domain_temporal.pddl  problem_temporal.pddl  temporal 60

# any experiment, e.g. the tighter deadline
sh tools/run.sh domain_temporal.pddl experiments/temporal/expC1_deadline30.pddl C1 60
```

Everything is written to `results/`:

| File | Contents |
|---|---|
| `NAME.syntax.txt` | VAL parser check of both PDDL files |
| `NAME.optic.txt` | full OPTIC output and statistics |
| `NAME.plan` | the last (best) plan OPTIC printed |
| `NAME.val.txt` | VAL's verdict: `Plan valid` and the final metric value, or the reason it failed |

VAL is run with tolerance `-t 0.0001`, because OPTIC separates dependent actions by 0.001 time units (epsilon separation).

---

## How the model was built

The model was developed incrementally. Each version adds one idea and was planned and validated before moving on. Versions v1–v6 are kept in [`development/`](development/). The final version is the pair of temporal files in the main folder. (The numbering skips v5.)

| Version | Adds |
|---|---|
| v1 | drivers and vans only: `walk`, `board-van`, `leave-van`, `drive-van` |
| v2 | packages: `load-van`, `unload-van` |
| v3 | capacity (shelves), fragile and signed-for parcels |
| v4 | restricted access (`may-enter`): the final classical model |
| v6 | first temporal model: durative actions, distance-based durations, the `van-free` lock |
| final ([`domain_temporal.pddl`](domain_temporal.pddl), [`problem_temporal.pddl`](problem_temporal.pddl), in the main folder) | numeric capacity, package sizes, opening hours and deadline as timed initial literals, makespan metric |

---

## References

1. J. Benton, A. Coles and A. Coles (2012). *Temporal Planning with Preferences and Time-Dependent Continuous Costs.* ICAPS. (OPTIC)
2. R. Howey, D. Long and M. Fox (2004). *VAL: Automatic Plan Validation, Continuous Effects and Mixed Initiative Planning Using PDDL.* ICTAI.
3. M. Fox and D. Long (2003). *PDDL2.1: An Extension to PDDL for Expressing Temporal Planning Domains.* JAIR 20.
4. S. Edelkamp and J. Hoffmann (2004). *PDDL2.2: The Language for the Classical Part of the 4th International Planning Competition.* Technical report.

BibTeX entries are in [`report/references.bib`](report/references.bib).
