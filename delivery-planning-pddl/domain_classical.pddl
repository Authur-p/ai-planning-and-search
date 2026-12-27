;; =====================================================================
;; Multi-vehicle delivery planning - classical domain (instantaneous actions, STRIPS + typing).
;; Drivers walk, board/leave and drive vans; vans load/unload packages
;; onto shelves (capacity); permission tables encode the package rules.
;; Author: Opeyemi Daniel Inioluwa
;; =====================================================================
(define 
    (domain delivery_domain_classical)
    (:requirements :strips :typing)
    (:types location van driver package shelf) ; all objects
    (:predicates
        (connects ?from ?to - location) ;  road path

        (van-at ?v - van ?l - location) ; van at location
        (driver-at ?d - driver ?l - location) ; driver on foot at location (false while in van)
        (no-driver ?v - van) ; nobody is operating van ?v
        (operating-van ?d - driver ?v - van) ; driver ?d is operating van ?v

        (package-at ?p - package ?l - location) ; package ?p is on the ground at location ?l
        (shelf-of ?s - shelf ?v - van) ; shelf ?s belongs to van ?v
        (shelf-empty ?s - shelf) ; shelf ?s is free
        (on-shelf ?p - package ?s - shelf) ; package ?p is on shelf ?s

        (may-carry ?v - van ?p - package) ; fragile rule
        (may-handover ?d - driver ?p - package) ; signature rule

        (may-enter ?v - van ?l - location) ; restricted access (height barrier at royal_college)

    )

    ;; driver walking on foot
    (:action walk
        :parameters (?d - driver ?from ?to - location)
        :precondition   
            (and 
                (driver-at ?d ?from) ; driver-at: driver ?d is at ?from.
                (connects ?from ?to) ; road are connected from initial to destination 
            )
        :effect 
            (and
                (not (driver-at ?d ?from)) ; driver no longer at initial location
                (driver-at ?d ?to) ; driver at destination location
            )
    )
    ;; Driver enters a van
    (:action board-van
        :parameters (?d - driver ?v - van ?l - location)
        :precondition 
            (and 
                (driver-at ?d ?l) ; driver ?d is at location
                (van-at ?v ?l) ; same as the van, it is at the same location
                (no-driver ?v)  ; van ?v has no driver
            )
        :effect 
            (and
                (not (no-driver ?v)) ; van now has a driver
                (not (driver-at ?d ?l)) ; driver ?d no longer at location
                (operating-van ?d ?v) ; van ?v gets an operating driver 
            )
    )
    ;; Driver exits the van 
    (:action leave-van
        :parameters (?d - driver ?v - van ?l - location)
        :precondition 
            (and 
                (operating-van ?d ?v) ; van ?v has an operating driver
                (van-at ?v ?l) ; van ?v is at location
            )
        :effect 
            (and
                (not (operating-van ?d ?v)) ; van no longer has an operating driver 
                (driver-at ?d ?l) ; driver is now at location, he is on foot
                (no-driver ?v) ; the van has no driver
            )
    )
    ;; drive van from one location to the next connected location of choice
    (:action drive-van
        :parameters (?d - driver ?v - van ?from ?to - location)
        :precondition 
            (and 
                (van-at ?v ?from) ; van ?v is at initial location
                (connects ?from ?to) ; locations are connected
                (operating-van ?d ?v) ; van has an operating driver ?d
                (may-enter ?v ?to) ; van has access to destination location
            )
        :effect 
            (and
                (not (van-at ?v ?from)) ; van is no longer at initial location, and has moved to destination location
                (van-at ?v ?to)
            )
    )

    ;; driver loads up van 
    (:action load-van
        :parameters (?d - driver ?v - van ?l - location ?p - package ?s - shelf)
        :precondition 
            (and 
                (van-at ?v ?l) ; van ?v is at location ?l
                (operating-van ?d ?v) ; van has an operating driver ?d
                (package-at ?p ?l) ; package ?p is at the same location
                (may-carry ?v ?p) ; fragile rule: van ?v may carry package ?p
                (shelf-of ?s ?v) ; shelf ?s belongs to van ?v
                (shelf-empty ?s) ; requires that the shelf ?s is empty
            )
        :effect 
            (and
                (not (package-at ?p ?l)) ; package is no longer at location
                (not (shelf-empty ?s)) ; shelf is no longer empty
                (on-shelf ?p ?s) ; package is on shelf
            )
    )

    (:action unload-van
        :parameters (?d - driver ?v - van ?l - location ?s - shelf ?p - package)
        :precondition 
            (and 
                (van-at ?v ?l) ; van ?v is at location ?l
                (operating-van ?d ?v) ; van has an operating driver ?d
                (shelf-of ?s ?v) ; shelf ?s belongs to van ?v
                (on-shelf ?p ?s) ; package ?p is on shelf
                (may-handover ?d ?p) ; driver has rights to handover the package
            )
        :effect 
            (and
                (not (on-shelf ?p ?s)) ; package is no longer on shelf
                (shelf-empty ?s) ; shelf is now empty
                (package-at ?p ?l) ; package is at the destination location, no longer inside the van
            )
    )
)