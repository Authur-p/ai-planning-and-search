;; =====================================================================
;; Multi-vehicle delivery planning - Version 1 problem
;; 5 locations, 6 two-way roads, 2 drivers, 2 vans. No packages yet.
;; =====================================================================
(define (problem delivery_v1)
    (:domain delivery_classical)

    (:objects
        depot tic barony_hall livingstone_tower royal_college - location
        alex sam - driver
        van_small van_big - van
    )

    (:init
        ;; ---- road network: 6 roads, each listed in both directions ----
        (connected depot tic)                    (connected tic depot)
        (connected depot barony_hall)            (connected barony_hall depot)
        (connected tic livingstone_tower)        (connected livingstone_tower tic)
        (connected barony_hall livingstone_tower) (connected livingstone_tower barony_hall)
        (connected livingstone_tower royal_college) (connected royal_college livingstone_tower)
        (connected tic royal_college)            (connected royal_college tic)

        ;; ---- drivers: standing at a location, not in a van ----
        (driver-at alex depot)
        (driver-at sam livingstone_tower)

        ;; ---- vans: parked, nobody on board ----
        (van-at van_big depot)        (no-driver van_big)
        (van-at van_small barony_hall) (no-driver van_small)
    )

    (:goal (and
        (van-at van_small royal_college)   ; move the small van to Royal College
        (van-at van_big tic)               ; move the big van to the TIC
        (driver-at alex depot)             ; both drivers end back at the depot,
        (driver-at sam depot)              ; out of their vans
    ))
)
