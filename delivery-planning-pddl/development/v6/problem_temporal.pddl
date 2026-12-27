;; =====================================================================
;; Multi-vehicle delivery planning - Version 6 problem (temporal)
;; The v4 problem + a length for every road, and "van-free" for each van.
;; Durations come from the domain: walk 12 min/km, drive 3 min/km,
;; board 2, leave 2, load 3, unload 5. The planner minimises total time.
;; =====================================================================
(define (problem delivery_v6)
    (:domain delivery_temporal)

    (:objects
        depot tic barony_hall livingstone_tower royal_college - location
        alex sam - driver
        van_big van_small - van
        p1 p2 p3 p4 - package
        big_s1 big_s2 small_s1 - shelf              ; van_big: 2 shelves, van_small: 1 shelf
    )

    (:init
        ;; ---- road network: 6 two-way roads ----
        (connected depot tic)                       (connected tic depot)
        (connected depot barony_hall)               (connected barony_hall depot)
        (connected tic livingstone_tower)           (connected livingstone_tower tic)
        (connected barony_hall livingstone_tower)   (connected livingstone_tower barony_hall)
        (connected livingstone_tower royal_college) (connected royal_college livingstone_tower)
        (connected tic royal_college)               (connected royal_college tic)

        ;; ---- NEW: road lengths in km (same both ways) ----
        (= (road-length depot tic) 4)                     (= (road-length tic depot) 4)
        (= (road-length depot barony_hall) 3)             (= (road-length barony_hall depot) 3)
        (= (road-length tic livingstone_tower) 1)         (= (road-length livingstone_tower tic) 1)
        (= (road-length barony_hall livingstone_tower) 1) (= (road-length livingstone_tower barony_hall) 1)
        (= (road-length livingstone_tower royal_college) 1) (= (road-length royal_college livingstone_tower) 1)
        (= (road-length tic royal_college) 2)             (= (road-length royal_college tic) 2)

        ;; ---- drivers ----
        (driver-at alex depot)
        (driver-at sam livingstone_tower)

        ;; ---- vans and their shelves (capacity) ----
        (van-at van_big depot)          (no-driver van_big)
        (van-at van_small barony_hall)  (no-driver van_small)
        (van-free van_big)              (van-free van_small)   ; NEW: nobody is using either van yet
        (shelf-of big_s1 van_big)  (shelf-empty big_s1)
        (shelf-of big_s2 van_big)  (shelf-empty big_s2)
        (shelf-of small_s1 van_small) (shelf-empty small_s1)

        ;; ---- packages: where they start ----
        (pkg-at p1 depot)               ; p1: depot -> royal_college      (SIGNED FOR by alex)
        (pkg-at p2 barony_hall)         ; p2: barony_hall -> tic
        (pkg-at p3 depot)               ; p3: depot -> livingstone_tower  (FRAGILE)
        (pkg-at p4 tic)                 ; p4: tic -> barony_hall          (SIGNED FOR by sam)

        ;; ---- rule 1, fragile: p3 may only travel in van_big ----
        (may-carry van_big p1)  (may-carry van_small p1)
        (may-carry van_big p2)  (may-carry van_small p2)
        (may-carry van_big p3)
        (may-carry van_big p4)  (may-carry van_small p4)

        ;; ---- rule 2, signature: only alex may hand over p1, only sam may hand over p4 ----
        (may-handover alex p1)
        (may-handover alex p2)  (may-handover sam p2)
        (may-handover alex p3)  (may-handover sam p3)
                                (may-handover sam p4)

        ;; ---- restricted access: van_big may not enter royal_college ----
        (may-enter van_big depot)        (may-enter van_small depot)
        (may-enter van_big tic)          (may-enter van_small tic)
        (may-enter van_big barony_hall)  (may-enter van_small barony_hall)
        (may-enter van_big livingstone_tower) (may-enter van_small livingstone_tower)
                                         (may-enter van_small royal_college)
    )

    (:goal (and
        ;; all four packages delivered (on the ground at their destinations)
        (pkg-at p1 royal_college)
        (pkg-at p2 tic)
        (pkg-at p3 livingstone_tower)
        (pkg-at p4 barony_hall)
        ;; terminal conditions: both vans parked at the depot, both drivers out, at the depot
        (van-at van_big depot)
        (van-at van_small depot)
        (driver-at alex depot)
        (driver-at sam depot)
    ))

    ;; NEW: finish everything as early as possible
    (:metric minimize (total-time))
)
