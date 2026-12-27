;; =====================================================================
;; Multi-vehicle delivery planning - Version 6 (temporal), first temporal model
;; v4 + time: all six actions are durative, walking and driving take
;; time in proportion to the road length, and a "van-free" lock stops
;; one van doing two things at once.
;; =====================================================================
(define (domain delivery_temporal)
    (:requirements :strips :typing :durative-actions :numeric-fluents)

    (:types
        location driver van package shelf - object ; shelf = one package space in a van
    )

    (:predicates
        ;; ---- map ----
        (connected ?from ?to - location)          ; road/path from ?from to ?to (one direction)
        ;; ---- drivers and vans ----
        (driver-at ?d - driver ?l - location)     ; driver on foot at ?l (false while walking or in a van)
        (van-at ?v - van ?l - location)           ; where each van is (false while it is driving)
        (operating ?d - driver ?v - van)          ; ?d is operating ?v
        (no-driver ?v - van)                      ; nobody is operating ?v
        (van-free ?v - van)                       ; NEW: no action is using ?v right now (the lock)
        ;; ---- packages and capacity ----
        (pkg-at ?p - package ?l - location)       ; package on the ground at ?l
        (shelf-of ?s - shelf ?v - van)            ; (static): shelf ?s belongs to van ?v
        (shelf-empty ?s - shelf)                  ; shelf ?s is free
        (on-shelf ?p - package ?s - shelf)        ; package ?p is on shelf ?s
        ;; ---- package-specific rules (static) ----
        (may-carry ?v - van ?p - package)         ; fragile rule
        (may-handover ?d - driver ?p - package)   ; signature rule
        ;; ---- restricted access (static) ----
        (may-enter ?v - van ?l - location)        ; height barrier at royal_college
    )

    (:functions
        (road-length ?from ?to - location)        ; NEW: length of the road in km (static)
    )

    ;; Walk: 12 minutes per km. The driver is "on the road" while walking.
    (:durative-action walk
        :parameters (?d - driver ?from ?to - location)
        :duration (= ?duration (* 12 (road-length ?from ?to)))
        :condition (and (at start (driver-at ?d ?from))
                        (over all (connected ?from ?to)))
        :effect (and (at start (not (driver-at ?d ?from)))
                     (at end (driver-at ?d ?to)))
    )

    ;; Board: 2 minutes to get in. The van is claimed at the start.
    (:durative-action board
        :parameters (?d - driver ?v - van ?l - location)
        :duration (= ?duration 2)
        :condition (and (at start (driver-at ?d ?l))
                        (at start (no-driver ?v))
                        (at start (van-free ?v))
                        (over all (van-at ?v ?l)))
        :effect (and (at start (not (driver-at ?d ?l)))
                     (at start (not (no-driver ?v)))
                     (at start (not (van-free ?v)))
                     (at end (operating ?d ?v))
                     (at end (van-free ?v)))
    )

    ;; Leave: 2 minutes to get out. The van stays claimed until he is out.
    (:durative-action leave
        :parameters (?d - driver ?v - van ?l - location)
        :duration (= ?duration 2)
        :condition (and (at start (operating ?d ?v))
                        (at start (van-free ?v))
                        (over all (van-at ?v ?l)))
        :effect (and (at start (not (operating ?d ?v)))
                     (at start (not (van-free ?v)))
                     (at end (no-driver ?v))
                     (at end (driver-at ?d ?l))
                     (at end (van-free ?v)))
    )

    ;; Drive: 3 minutes per km. The van is at no location while driving.
    (:durative-action drive
        :parameters (?d - driver ?v - van ?from ?to - location)
        :duration (= ?duration (* 3 (road-length ?from ?to)))
        :condition (and (at start (van-at ?v ?from))
                        (at start (van-free ?v))
                        (at start (may-enter ?v ?to))
                        (over all (operating ?d ?v))
                        (over all (connected ?from ?to)))
        :effect (and (at start (not (van-at ?v ?from)))
                     (at start (not (van-free ?v)))
                     (at end (van-at ?v ?to))
                     (at end (van-free ?v)))
    )

    ;; Load: 3 minutes. Package and shelf are claimed at the start.
    (:durative-action load
        :parameters (?d - driver ?v - van ?p - package ?s - shelf ?l - location)
        :duration (= ?duration 3)
        :condition (and (at start (pkg-at ?p ?l))
                        (at start (shelf-empty ?s))
                        (at start (van-free ?v))
                        (at start (may-carry ?v ?p))
                        (at start (shelf-of ?s ?v))
                        (over all (operating ?d ?v))
                        (over all (van-at ?v ?l)))
        :effect (and (at start (not (pkg-at ?p ?l)))
                     (at start (not (shelf-empty ?s)))
                     (at start (not (van-free ?v)))
                     (at end (on-shelf ?p ?s))
                     (at end (van-free ?v)))
    )

    ;; Unload: 5 minutes (hand-over, signature). The shelf is free only at the end.
    (:durative-action unload
        :parameters (?d - driver ?v - van ?p - package ?s - shelf ?l - location)
        :duration (= ?duration 5)
        :condition (and (at start (on-shelf ?p ?s))
                        (at start (van-free ?v))
                        (at start (shelf-of ?s ?v))
                        (at start (may-handover ?d ?p))
                        (over all (operating ?d ?v))
                        (over all (van-at ?v ?l)))
        :effect (and (at start (not (on-shelf ?p ?s)))
                     (at start (not (van-free ?v)))
                     (at end (pkg-at ?p ?l))
                     (at end (shelf-empty ?s))
                     (at end (van-free ?v)))
    )
)
