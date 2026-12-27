;; EXPERIMENT: Experiment 3 - coordination: the signature rule is removed
;; (copy of problem_classical.pddl with ONE change, marked CHANGED)
(define (problem exp3_no_signature)
    (:domain delivery_domain_classical)
    (:objects 
      depot TIC royal_college livingstone_tower Barony_hall - location
      van_big van_small - van
      Authur Xavier - driver
      p1 p2 p3 p4 - package
      big_s1 big_s2 small_s1 - shelf  
    )
    (:init
        (connects depot TIC) (connects TIC depot)
        (connects TIC royal_college) (connects royal_college TIC)
        (connects TIC livingstone_tower) (connects livingstone_tower TIC)
        (connects royal_college livingstone_tower) (connects livingstone_tower royal_college)
        (connects livingstone_tower Barony_hall) (connects Barony_hall livingstone_tower)
        (connects depot Barony_hall) (connects Barony_hall depot)

        (van-at van_big depot) (van-at van_small Barony_hall)

        ;; Initial driver locations, initial empty vans
        (driver-at Authur depot) (driver-at Xavier livingstone_tower)
        (no-driver van_big) (no-driver van_small)

        (package-at p1 depot) (package-at p2 Barony_hall)
        (package-at p3 depot) (package-at p4 TIC)

        (shelf-of big_s1 van_big) (shelf-empty big_s1)
        (shelf-of big_s2 van_big)  (shelf-empty big_s2)
        (shelf-of small_s1 van_small) (shelf-empty small_s1)

        ;; ---- rule 1, fragile: p3 may only travel in van_big ----
        (may-carry van_big p1)  (may-carry van_small p1)
        (may-carry van_big p2)  (may-carry van_small p2)
        (may-carry van_big p3)
        (may-carry van_big p4)  (may-carry van_small p4)

        ;; ---- rule 2, signature: only authur may hand over p1, only xavier may hand over p4 ----
        ;; CHANGED: signature rule removed - both drivers may hand over every package
        (may-handover Authur p1)  (may-handover Xavier p1)
        (may-handover Authur p2)  (may-handover Xavier p2)
        (may-handover Authur p3)  (may-handover Xavier p3)
        (may-handover Authur p4)  (may-handover Xavier p4)

        (may-enter van_big depot)        (may-enter van_small depot)
        (may-enter van_big tic)          (may-enter van_small tic)
        (may-enter van_big barony_hall)  (may-enter van_small barony_hall)
        (may-enter van_big livingstone_tower) (may-enter van_small livingstone_tower)
                                         (may-enter van_small royal_college)


    )

    (:goal 
        (and
            (van-at van_small depot) 
            (van-at van_big depot)            
            (driver-at Authur depot)        
            (driver-at Xavier depot)

            (package-at p1 royal_college)
            (package-at p2 TIC)
            (package-at p3 livingstone_tower)
            (package-at p4 Barony_hall)
        )
    )



)