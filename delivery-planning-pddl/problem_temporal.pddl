;; =====================================================================
;; Multi-vehicle delivery planning - temporal problem (road lengths, package sizes, van
;; capacities, Royal College opening hours 10:00-11:30, p3 deadline 10:00).
;; Author: Opeyemi Daniel Inioluwa
;; =====================================================================
(define (problem delivery_problem_temporal)
    (:domain delivery_domain_temporal)
    (:objects 
      depot tic royal_college livingstone_tower barony_hall - location ;; The 5 locations are objects of type location
      van_big van_small - van           ;; The 2 vans are objects of type van
      authur xavier - driver            ;; The 2 drivers are objects of type driver
      p1 p2 p3 p4 - package             ;; The 4 packages are objects of type package
    )
    (:init
        ;; The 5 locations are connected in a graph. The connections are bidirectional.
        (connects depot tic)                        (connects tic depot)
        (connects tic royal_college)                (connects royal_college tic)
        (connects tic livingstone_tower)            (connects livingstone_tower tic)
        (connects royal_college livingstone_tower)  (connects livingstone_tower royal_college)
        (connects livingstone_tower barony_hall)    (connects barony_hall livingstone_tower)
        (connects depot barony_hall)                (connects barony_hall depot)

        ;; The 2 vans are initially parked at a location, nobody is on board
        (van-at van_big depot)  (van-at van_small barony_hall)
        (no-driver van_big)     (no-driver van_small)

        ;; Initial driver locations
        (driver-at authur depot) (driver-at xavier livingstone_tower)

        ;; Initial package locations
        (package-at p1 depot) (package-at p2 barony_hall)
        (package-at p3 depot) (package-at p4 tic)

        ;; rule 1, fragile: p3 can only travel in van_big 
        (may-carry van_big p1)  (may-carry van_small p1)
        (may-carry van_big p2)  (may-carry van_small p2)
        (may-carry van_big p3)
        (may-carry van_big p4)  (may-carry van_small p4)

        ;; rule 2, signature: only authur may hand over p1, only xavier may hand over p4
        (may-handover authur p1)
        (may-handover authur p2)  (may-handover xavier p2)
        (may-handover authur p3)  (may-handover xavier p3)
                                  (may-handover xavier p4)

        ;; Only the small van can enter Royal College, all other locations are accessible to both vans
        (may-enter van_big depot)               (may-enter van_small depot)
        (may-enter van_big tic)                 (may-enter van_small tic)
        (may-enter van_big barony_hall)         (may-enter van_small barony_hall)
        (may-enter van_big livingstone_tower)   (may-enter van_small livingstone_tower)
                                                (may-enter van_small royal_college)

        ;; The distance between locations, (represented in km, and later multiplied by pace, to get the time for both walking and driving)
        (= (road-length depot tic) 4)                           (= (road-length tic depot) 4)
        (= (road-length depot barony_hall) 3)                   (= (road-length barony_hall depot) 3)
        (= (road-length tic royal_college) 2)                   (= (road-length royal_college tic) 2)
        (= (road-length tic livingstone_tower) 1)               (= (road-length livingstone_tower tic) 1)
        (= (road-length barony_hall livingstone_tower) 1)       (= (road-length livingstone_tower barony_hall) 1)
        (= (road-length livingstone_tower royal_college) 1)     (= (road-length royal_college livingstone_tower) 1)
        
        ;; Initializing vans as not being used by any other action
        (van-free van_big)  (van-free van_small)

          ;; Opening hours. Every place is open all day except Royal College. note, 09:00 is 0, 10:00 is 60, and so on
        (open depot) (open tic) (open barony_hall) (open livingstone_tower)
        (at 60 (open royal_college))           ; 10:00 Royal College opens by 10:00
        (at 150 (not (open royal_college)))    ; 11:30 Royal College closes by 11:30
        ;; Exp D3 (closes 10:30): (at 90 (not (open royal_college)))

        ;; Deadlines. Only p3 has one
        (in-time p1) (in-time p2) (in-time p3) (in-time p4)
        (at 60 (not (in-time p3)))             ; 10:00 p3's deadline passes
        ;; Exp C1 (deadline 09:30): (at 30 (not (in-time p3)))
        ;; Exp C2 (deadline 09:20): (at 20 (not (in-time p3)))

        ;; size of individual packages
        (= (size-package p1) 1) (= (size-package p2) 1)
        (= (size-package p3) 2) (= (size-package p4) 1)

        ;; Capacity of both vans, and space used by vans
        (= (capacity-van van_big) 3) (= (capacity-van van_small) 1)
        (= (space-used van_big) 0)   (= (space-used van_small) 0)
        ;; Exp D1 (van_big capacity 2): (= (capacity-van van_big) 2)
        ;; Exp D2 (van_big capacity 1): (= (capacity-van van_big) 1)
    )

    (:goal 
        (and

            ;; all must return to depot at the end
            (van-at van_small depot) 
            (van-at van_big depot)            
            (driver-at authur depot)        
            (driver-at xavier depot)

            ;; all packages must arrive at the desired location
            (package-at p1 royal_college)
            (package-at p2 tic)
            (package-at p3 livingstone_tower)
            (package-at p4 barony_hall)
        )
    )

    ;; Finish everything as early as possible
    (:metric minimize (total-time))

)