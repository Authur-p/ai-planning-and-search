;; =====================================================================
;; Multi-vehicle delivery planning - Version 3 (classical) = final classical model
;; v2 + capacity (shelves), occupancy renamed to "operating",
;; and two package-specific rules: fragile parcels, signed-for parcels.
;; Only true/false facts: no numbers, no durations (STRIPS + typing).
;; =====================================================================
(define (domain delivery_classical)
    (:requirements :strips :typing)

    (:types
        location driver van package shelf - object   ; NEW: shelf = one package space in a van
    )

    (:predicates
        ;; ---- map ----
        (connected ?from ?to - location)          ; road/path from ?from to ?to (one direction)
        ;; ---- drivers and vans ----
        (driver-at ?d - driver ?l - location)     ; driver on foot at ?l (false while operating a van)
        (van-at ?v - van ?l - location)           ; where each van is
        (operating ?d - driver ?v - van)          ; RENAMED from in-van: ?d is operating ?v
        (no-driver ?v - van)                      ; nobody is operating ?v
        ;; ---- packages and capacity ----
        (pkg-at ?p - package ?l - location)       ; package on the ground at ?l
        (shelf-of ?s - shelf ?v - van)            ; NEW (static): shelf ?s belongs to van ?v
        (shelf-empty ?s - shelf)                  ; NEW: shelf ?s is free
        (on-shelf ?p - package ?s - shelf)        ; NEW: package ?p is on shelf ?s (replaces pkg-in)
        ;; ---- package-specific rules (static) ----
        (may-carry ?v - van ?p - package)         ; NEW: van ?v is allowed to carry ?p (fragile rule)
        (may-handover ?d - driver ?p - package)   ; NEW: driver ?d may unload ?p (signature rule)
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
                           (connected ?from ?to))
        :effect (and (not (van-at ?v ?from))
                     (van-at ?v ?to))
    )

    ;; Load: the van's operator puts a package on one of the van's empty shelves.
    (:action load
        :parameters (?d - driver ?v - van ?p - package ?s - shelf ?l - location)
        :precondition (and (operating ?d ?v)
                           (van-at ?v ?l)
                           (pkg-at ?p ?l)
                           (may-carry ?v ?p)          ; NEW: fragile parcels only in padded vans
                           (shelf-of ?s ?v)           ; NEW: a shelf of THIS van...
                           (shelf-empty ?s))          ; NEW: ...that is free (else the van is full)
        :effect (and (not (pkg-at ?p ?l))
                     (not (shelf-empty ?s))           ; NEW: the shelf is now used
                     (on-shelf ?p ?s))                ; NEW
    )

    ;; Unload: the van's operator takes a package off its shelf, here.
    (:action unload
        :parameters (?d - driver ?v - van ?p - package ?s - shelf ?l - location)
        :precondition (and (operating ?d ?v)
                           (van-at ?v ?l)
                           (shelf-of ?s ?v)           ; NEW: the shelf is in this van...
                           (on-shelf ?p ?s)           ; NEW: ...and holds this package
                           (may-handover ?d ?p))      ; NEW: signed-for parcels: named driver only
        :effect (and (not (on-shelf ?p ?s))
                     (shelf-empty ?s)                 ; NEW: space freed
                     (pkg-at ?p ?l))
    )
)
