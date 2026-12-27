#!/bin/sh
# ------------------------------------------------------------------
# Run OPTIC on a domain + problem, save everything, then check it.
#   usage:  sh tools/run.sh DOMAIN PROBLEM NAME [SECONDS]
#   e.g.    sh tools/run.sh domain_classical.pddl problem_classical.pddl baseline
# Results go in the folder "results":
#   NAME.optic.txt   full OPTIC output (planner statistics)
#   NAME.plan        the best plan OPTIC printed (plan lines only)
#   NAME.syntax.txt  VAL parser check of the two PDDL files
#   NAME.val.txt     VAL check of the plan ("Plan valid" or why not)
# ------------------------------------------------------------------
D="$1"; P="$2"; N="$3"; T="${4:-30}"
if [ -z "$N" ]; then echo "usage: sh tools/run.sh DOMAIN PROBLEM NAME [SECONDS]"; exit 1; fi
mkdir -p results

echo "1) Checking syntax with VAL..."
./tools/parser "$D" "$P" > results/"$N".syntax.txt 2>&1
tail -n 1 results/"$N".syntax.txt

echo "2) Running OPTIC for up to $T seconds (it keeps looking for better plans)..."
timeout "$T" ./optic-cplex "$D" "$P" > results/"$N".optic.txt 2>&1

# keep only the LAST plan OPTIC printed
awk '/Plan found/ || /Solution Found/ {buf=""; next}
     /^[0-9.]+: \(/ {buf = buf $0 "\n"}
     END {printf "%s", buf}' results/"$N".optic.txt > results/"$N".plan

if [ ! -s results/"$N".plan ]; then
  echo "   No plan found in $T seconds. Look at results/$N.optic.txt"
  grep -i "unsolvable" results/"$N".optic.txt | head -n 3
  exit 0
fi
echo "   Plan saved: results/$N.plan ($(grep -c '' results/"$N".plan) actions)"
grep "Plan found" results/"$N".optic.txt | tail -n 1
grep "States evaluated so far" results/"$N".optic.txt | tail -n 1

echo "3) Validating the plan with VAL..."
./tools/validate -v -t 0.0001 "$D" "$P" results/"$N".plan > results/"$N".val.txt 2>&1
grep -E "^Plan valid|^Plan failed|^Final value" results/"$N".val.txt
echo "Done. Everything is in the results folder."
