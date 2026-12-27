;; =====================================================================
;; Multi-vehicle delivery planning - Version 1 (classical)
;; Drivers and vans only: walk, board, leave, drive.
;; Packages arrive in Version 2.
;; =====================================================================
(define (domain delivery_classical)
    (:requirements :strips :typing)

    (:types
        location driver van - object
    )

    (:predicates
        (connected ?from ?to - location)    ; you can go from ?from to ?to (one direction)
        (driver-at ?d - driver ?l - location) ; driver is standing at ?l (NOT in a van)
        (van-at ?v - van ?l - location)     ; van is parked at ?l
        (in-van ?d - driver ?v - van)       ; driver is on board van ?v
        (no-driver ?v - van)                ; nobody is on board ?v, so it is free to board
    )

    ;; 1. A driver walks along one connection.
    (:action walk
        :parameters (?d - driver ?from ?to - location)
        :precondition (and (driver-at ?d ?from)
                           (connected ?from ?to))
        :effect (and (not (driver-at ?d ?from))
                     (driver-at ?d ?to))
    )

    ;; 2. A driver gets into an empty van at the same place.
    (:action board
        :parameters (?d - driver ?v - van ?l - location)
        :precondition (and (driver-at ?d ?l)
                           (van-at ?v ?l)
                           (no-driver ?v))
        :effect (and (not (driver-at ?d ?l))    ; no longer standing on the street
                     (not (no-driver ?v))       ; the van is now taken
                     (in-van ?d ?v))
    )

    ;; 3. A driver gets out of a van, wherever the van is.
    (:action leave
        :parameters (?d - driver ?v - van ?l - location)
        :precondition (and (in-van ?d ?v)
                           (van-at ?v ?l))
        :effect (and (not (in-van ?d ?v))
                     (no-driver ?v)              ; the van is free again
                     (driver-at ?d ?l))          ; the driver appears where the van is
    )

    ;; 4. The driver on board drives the van along one connection.
    (:action drive
        :parameters (?d - driver ?v - van ?from ?to - location)
        :precondition (and (in-van ?d ?v)
                           (van-at ?v ?from)
                           (connected ?from ?to))
        :effect (and (not (van-at ?v ?from))
                     (van-at ?v ?to))
    )
)
