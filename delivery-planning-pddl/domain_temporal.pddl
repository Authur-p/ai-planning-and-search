;; =====================================================================
;; Multi-vehicle delivery planning - temporal domain (durative actions, numeric fluents,
;; timed initial literals). Durations depend on road length; capacity is
;; numeric; a van-free lock gives one action per van at a time.
;; Author: Opeyemi Daniel Inioluwa
;; =====================================================================
(define 
    (domain delivery_domain_temporal)
    (:requirements :strips :typing :durative-actions :numeric-fluents :timed-initial-literals)
    (:types location van driver package) ;; all objects
    (:predicates

        (connects ?from ?to - location) ; road path

        (van-at ?v - van ?l - location) ; van at location
        (driver-at ?d - driver ?l - location) ; driver on foot at location (false while in van)
        (no-driver ?v - van) ; nobody is operating van ?v
        (operating-van ?d - driver ?v - van) ; driver ?d is operating van ?v
        (van-free ?v - van) ; no action is using ?v right now 

        (package-at ?p - package ?l - location) ; package ?p is on the ground at location ?l
        (package-in ?p - package ?v - van) ; package ?p in van ?v

        (may-carry ?v - van ?p - package) ; fragile rule
        (may-handover ?d - driver ?p - package) ; signature rule

        (may-enter ?v - van ?l - location) ; restricted access (height barrier at royal_college)

        (in-time ?p - package) ; package ?p deadline has not passed yet
        (open ?l - location) ; location ?l accepts deliveries right now

    )

    (:functions
        (road-length ?from ?to - location) ; length of road in km
        (size-package ?p - package) ; space a package takes, in units
        (capacity-van ?v - van) ; capacity of a van in units
        (space-used ?v - van) ; space already used by van
    )

     ;; Walk: 12 minutes per km. The driver is "on the road" while walking.
    (:durative-action walk
        :parameters (?d - driver ?from ?to - location)
        :duration (= ?duration (* 12 (road-length ?from ?to)))
        :condition 
            (and 
                (at start (driver-at ?d ?from)) ; driver is at initial location
                (over all (connects ?from ?to))  ; from and to are always connected
            )
        :effect 
            (and
                ;; driver goes from initial location to next connected location of choosing
                (at start (not (driver-at ?d ?from))) 
                (at end (driver-at ?d ?to))
            )
    )
    ;; Board-van. 2 minutes to get in, the van is claimed at start
    (:durative-action board-van
        :parameters (?d - driver ?v - van ?l - location)
        :duration (= ?duration 2)
        :condition 
            (and 
                (at start (driver-at ?d ?l)) ; driver is at location ?l at start
                (over all (van-at ?v ?l)) ; van remains at ?l throughout
                (at start (no-driver ?v)) ; van has no assigned driver at start
                (at start (van-free ?v))  ; van is not being used by any other action
            )
        :effect 
            (and
                (at start (not (no-driver ?v))) 
                (at start (not (driver-at ?d ?l)))
                (at start (not (van-free ?v))) ; van cant be used by any other action till end
                (at end (operating-van ?d ?v)) ; van has an operating driver at end
                (at end (van-free ?v)) ; van is free to other action at end
            )
    )
    ;; Leave van. 2 minutes to get out. The van stays claimed until he is out.
    (:durative-action leave-van
        :parameters (?d - driver ?v - van ?l - location)
        :duration (= ?duration 2)
        :condition 
            (and 
                (at start (operating-van ?d ?v)) ; driver ?d is operating van ?v
                (over all (van-at ?v ?l)) ; van stays at ?l during the whole exit
                (at start (van-free ?v))  ; van is not in use by any other actions
            )
        :effect 
            (and
                (at start (not (operating-van ?d ?v))) ; driver no longer operating van at start
                (at start (not (van-free ?v))) ; van cant be used by any other action till end
                (at end (driver-at ?d ?l)) ; driver at location on foot at end
                (at end (no-driver ?v)) ; van has no driver assigned to it
                (at end (van-free ?v))) ; van is free to other action at end
        
    )
    ;; Drive: 3 minutes per km. The van is at no location while driving.
    (:durative-action drive-van
        :parameters (?d - driver ?v - van ?from ?to - location)
        :duration (= ?duration (* 3 (road-length ?from ?to)))
        :condition 
            (and 
                (at start (van-at ?v ?from)) ; van is at ?from at start
                (over all (connects ?from ?to)) ; road is always connected
                (over all (operating-van ?d ?v)) ; driver ?d operates van ?v throughout
                (at start (may-enter ?v ?to)) ; van ?v is permitted to enter destination location
                (at start (van-free ?v)) ; van is not in use by any other actions 
            )
        :effect 
            (and
                (at start (not (van-at ?v ?from))) ; at start van ?v no longer at start location
                (at start (not (van-free ?v))) ; van cant be used by any other action till end
                (at end (van-at ?v ?to)) ; at end, van at destination location 
                (at end (van-free ?v)) ; van is free to other action at end
            )
    )
    ;; Load van: 3 minutes. Capacity of van and size of package are considered.
    (:durative-action load-van
        :parameters (?d - driver ?v - van ?l - location ?p - package)
        :duration (= ?duration 3)
        :condition 
            (and 
                (over all (van-at ?v ?l)) ; van stays at ?l during loading.
                (at start (van-free ?v)) ; van is not in use by any other actions
                (over all (operating-van ?d ?v)) ; driver ?d operates van ?v throughout
                (at start (package-at ?p ?l)) ; package ?p is at ?l at the start.
                (at start (may-carry ?v ?p)) ; van ?v is allowed to carry package ?p
                (at start (<= (+ (space-used ?v) (size-package ?p)) (capacity-van ?v)))
            )
        :effect 
            (and
                (at start (not (package-at ?p ?l))) ; package no longer at location (now inside van)
                (at start (not (van-free ?v))) ; van cant be used by any other action till end
                (at start (increase (space-used ?v) (size-package ?p)))
                (at end (package-in ?p ?v)) ; package ?p is in van ?v
                (at end (van-free ?v)) ; van is free to other action at end
            )
    )

    ;; Unload van: 5 minutes (hand-over, signature). The space (space in the van) is free only at the end.
    (:durative-action unload-van
        :parameters (?d - driver ?v - van ?l - location ?p - package)
        :duration (= ?duration 5)
        :condition 
            (and 
                (over all (van-at ?v ?l)) ; van ?v remains at location throughout
                (over all (operating-van ?d ?v)) ; driver ?d operates van ?v throughout
                (at start (van-free ?v)) ; van is not in use by any other actions
                (at start (package-in ?p ?v)) ; package is in van ?v
                (at start (may-handover ?d ?p)) ; driver ?d may hand over (sign for) package ?p
                (over all (open ?l)) ; the location is opened for delivery
                (at end (in-time ?p)) ; the package would be delivered before deadline
            )
        :effect 
            (and
                (at start (not (package-in ?p ?v))) ; package is no longer in van
                (at start (not (van-free ?v))) ; van cant be used by any other action till end
                (at end (package-at ?p ?l)) ; package ?p is delivered at ?l at the end
                (at end (van-free ?v)) ; van is free for other action at end
                (at end (decrease (space-used ?v) (size-package ?p))) ; space freed at the end
            )
    )
)