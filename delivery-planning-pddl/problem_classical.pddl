;; =====================================================================
;; Multi-vehicle delivery planning - classical problem (5 locations, 2 drivers, 2 vans,
;; 4 packages, fragile and signature rules, restricted access).
;; Author: Opeyemi Daniel Inioluwa
;; =====================================================================
(define (problem delivery_problem_classical)
    (:domain delivery_domain_classical)
    (:objects 
      depot tic royal_college livingstone_tower barony_hall - location ;; The 5 locations are objects of type location
      van_big van_small - van ;; The 2 vans are objects of type van
      authur xavier - driver ;; The 2 drivers are objects of type driver
      p1 p2 p3 p4 - package ;; The 4 packages are objects of type package
      big_s1 big_s2 small_s1 - shelf  ;; shelves of both vans

      ;; Exp 1 (van_big one shelf): remove big_s2 here and delete the big_s2 shelf line below
    )
    (:init
        ;; The 5 locations are connected in a graph. The connections are bidirectional.
        (connects depot tic)                        (connects tic depot)
        (connects tic royal_college)                (connects royal_college tic) ;; Exp 2 (road closed): delete this line (both directions)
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

        ;; shelves capacity for both vans, and initialized to empty for all
        (shelf-of big_s1 van_big)       (shelf-empty big_s1)
        (shelf-of big_s2 van_big)       (shelf-empty big_s2) ;; Exp 1: delete this line
        (shelf-of small_s1 van_small)   (shelf-empty small_s1)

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
        ;; Exp 3 (no signature rule): add (may-handover xavier p1) (may-handover authur p4)

        ;; Only the small van can enter Royal College, all other locations are accessible to both vans
        (may-enter van_big depot)               (may-enter van_small depot)
        (may-enter van_big tic)                 (may-enter van_small tic)
        (may-enter van_big barony_hall)         (may-enter van_small barony_hall)
        (may-enter van_big livingstone_tower)   (may-enter van_small livingstone_tower)
                                                (may-enter van_small royal_college) ;; Exp 4 (no van may enter Royal College): delete this line


    )

    (:goal 
        (and
            (van-at van_small depot) 
            (van-at van_big depot)            
            (driver-at authur depot)        
            (driver-at xavier depot)

            (package-at p1 royal_college)
            (package-at p2 tic)
            (package-at p3 livingstone_tower)
            (package-at p4 barony_hall)
        )
    )



)