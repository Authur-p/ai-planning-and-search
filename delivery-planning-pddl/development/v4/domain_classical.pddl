;; =====================================================================
;; Multi-vehicle delivery planning - Version 4 (classical) = final classical model
;; v3 + a restricted-access location: vans may only enter places
;; they are allowed into (Royal College has a height barrier).
;; Only true/false facts: no numbers, no durations (STRIPS + typing).
;; =====================================================================
(define (domain delivery_classical)
    (:requirements :strips :typing)

    (:types
        location driver van package shelf - object ; shelf = one package space in a van
    )

    (:predicates
        ;; ---- map ----
        (connected ?from ?to - location)          ; road/path from ?from to ?to (one direction)
        ;; ---- drivers and vans ----
        (driver-at ?d - driver ?l - location)     ; driver on foot at ?l (false while operating a van)
        (van-at ?v - van ?l - location)           ; where each van is
        (operating ?d - driver ?v - van)          ; ?d is operating ?v
        (no-driver ?v - van)                      ; nobody is operating ?v
        ;; ---- packages and capacity ----
        (pkg-at ?p - package ?l - location)       ; package on the ground at ?l
        (shelf-of ?s - shelf ?v - van) ; (static): shelf ?s belongs to van ?v
        (shelf-empty ?s - shelf) ; shelf ?s is free
        (on-shelf ?p - package ?s - shelf) ; package ?p is on shelf ?s (replaces pkg-in)
        ;; ---- package-specific rules (static) ----
        (may-carry ?v - van ?p - package)         ; van ?v is allowed to carry ?p (fragile rule)
        (may-handover ?d - driver ?p - package)   ; driver ?d may unload ?p (signature rule)
        ;; ---- restricted access (static) ----
        (may-enter ?v - van ?l - location)        ; NEW: van ?v is allowed to drive into ?l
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
                     (operating ?d ?v))
    )

    (:action leave
        :parameters (?d - driver ?v - van ?l - location)
        :precondition (and (operating ?d ?v)
                           (van-at ?v ?l))
        :effect (and (not (operating ?d ?v))
                     (no-driver ?v)
                     (driver-at ?d ?l))
    )

    (:action drive
        :parameters (?d - driver ?v - van ?from ?to - location)
        :precondition (and (operating ?d ?v)
                           (van-at ?v ?from)
                           (connected ?from ?to)
                           (may-enter ?v ?to))       ; NEW: restricted access
        :effect (and (not (van-at ?v ?from))
                     (van-at ?v ?to))
    )

    ;; Load: the van's operator puts a package on one of the van's empty shelves.
    (:action load
        :parameters (?d - driver ?v - van ?p - package ?s - shelf ?l - location)
        :precondition (and (operating ?d ?v)
                           (van-at ?v ?l)
                           (pkg-at ?p ?l)
                           (may-carry ?v ?p) ; fragile parcels only in padded vans
                           (shelf-of ?s ?v) ; a shelf of THIS van...
                           (shelf-empty ?s)) ; ...that is free (else the van is full)
        :effect (and (not (pkg-at ?p ?l))
                     (not (shelf-empty ?s)) ; the shelf is now used
                     (on-shelf ?p ?s)) ;
    )

    ;; Unload: the van's operator takes a package off its shelf, here.
    (:action unload
        :parameters (?d - driver ?v - van ?p - package ?s - shelf ?l - location)
        :precondition (and (operating ?d ?v)
                           (van-at ?v ?l)
                           (shelf-of ?s ?v) ; the shelf is in this van...
                           (on-shelf ?p ?s) ; ...and holds this package
                           (may-handover ?d ?p)) ; signed-for parcels: named driver only
        :effect (and (not (on-shelf ?p ?s))
                     (shelf-empty ?s) ; space freed
                     (pkg-at ?p ?l))
    )
)
