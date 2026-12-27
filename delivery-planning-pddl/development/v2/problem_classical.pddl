;; =====================================================================
;; Multi-vehicle delivery planning - Version 2 problem
;; Same map, drivers and vans as v1, plus 2 packages.
;; =====================================================================
(define (problem delivery_v2)
    (:domain delivery_classical)

    (:objects
        depot tic barony_hall livingstone_tower royal_college - location
        alex sam - driver
        van_small van_big - van
        p1 p2 - package                                   ; NEW
    )

    (:init
        (connected depot tic)                    (connected tic depot)
        (connected depot barony_hall)            (connected barony_hall depot)
        (connected tic livingstone_tower)        (connected livingstone_tower tic)
        (connected barony_hall livingstone_tower) (connected livingstone_tower barony_hall)
        (connected livingstone_tower royal_college) (connected royal_college livingstone_tower)
        (connected tic royal_college)            (connected royal_college tic)

        (driver-at alex depot)
        (driver-at sam livingstone_tower)

        (van-at van_big depot)         (no-driver van_big)
        (van-at van_small barony_hall) (no-driver van_small)

        ;; NEW: where each package starts (on the ground)
        (pkg-at p1 depot)              ; p1: depot -> royal_college
        (pkg-at p2 barony_hall)        ; p2: barony_hall -> tic
    )

    (:goal (and
        (pkg-at p1 royal_college)      ; delivered = unloaded at its destination
        (pkg-at p2 tic)
        (van-at van_big depot)         ; terminal conditions: big van back at the depot,
        (driver-at alex depot)         ; both drivers out of the vans, at the depot
        (driver-at sam depot)
    ))
)
