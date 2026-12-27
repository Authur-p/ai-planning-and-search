;; =====================================================================
;; Multi-vehicle delivery planning - Version 2 (classical)
;; v1 + packages: load and unload.
;; New lines are marked NEW. Capacity arrives in Version 3.
;; =====================================================================
(define (domain delivery_classical)
    (:requirements :strips :typing)

    (:types
        location driver van package - object        ; NEW: package
    )

    (:predicates
        (connected ?from ?to - location)
        (driver-at ?d - driver ?l - location)
        (van-at ?v - van ?l - location)
        (in-van ?d - driver ?v - van)
        (no-driver ?v - van)
        (pkg-at ?p - package ?l - location)   ; NEW: package is lying at ?l (not in a van)
        (pkg-in ?p - package ?v - van)        ; NEW: package is inside van ?v
    )

    (:action walk
        :parameters (?d - driver ?from ?to - location)
        :precondition (and (driver-at ?d ?from)
                           (connected ?from ?to))
        :effect (and (not (driver-at ?d ?from))
                     (driver-at ?d ?to))
    )

    (:action board
        :parameters (?d - driver ?v - van ?l - location)
        :precondition (and (driver-at ?d ?l)
                           (van-at ?v ?l)
                           (no-driver ?v))
        :effect (and (not (driver-at ?d ?l))
                     (not (no-driver ?v))
                     (in-van ?d ?v))
    )

    (:action leave
        :parameters (?d - driver ?v - van ?l - location)
        :precondition (and (in-van ?d ?v)
                           (van-at ?v ?l))
        :effect (and (not (in-van ?d ?v))
                     (no-driver ?v)
                     (driver-at ?d ?l))
    )

    (:action drive
        :parameters (?d - driver ?v - van ?from ?to - location)
        :precondition (and (in-van ?d ?v)
                           (van-at ?v ?from)
                           (connected ?from ?to))
        :effect (and (not (van-at ?v ?from))
                     (van-at ?v ?to))
    )

    ;; NEW 5. The van's driver loads a package that is lying where the van is.
    (:action load
        :parameters (?d - driver ?v - van ?p - package ?l - location)
        :precondition (and (in-van ?d ?v)        ; the van has its driver
                           (van-at ?v ?l)        ; the van is here
                           (pkg-at ?p ?l))       ; the package is here, on the ground
        :effect (and (not (pkg-at ?p ?l))        ; no longer on the ground...
                     (pkg-in ?p ?v))             ; ...it is in the van
    )

    ;; NEW 6. The van's driver unloads a package where the van is.
    (:action unload
        :parameters (?d - driver ?v - van ?p - package ?l - location)
        :precondition (and (in-van ?d ?v)
                           (van-at ?v ?l)
                           (pkg-in ?p ?v))       ; the package is in this van
        :effect (and (not (pkg-in ?p ?v))
                     (pkg-at ?p ?l))             ; it is now on the ground here
    )
)
