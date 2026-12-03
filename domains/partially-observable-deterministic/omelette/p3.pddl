(define (problem p3)
    (:domain egg-omelette)
    (:requirements :strips :typing :existential-preconditions :partial-observability)
    (:objects
        e1 e2 e3 - egg
        b1 b2 - bowl
    )
    (:init
        (in-carton e1) (in-carton e2) (in-carton e3)
        (bowl-empty b1) (bowl-empty b2)
        (not (bowl-contaminated b1))
        (not (bowl-contaminated b2))
        (not (omelette-made))
    )
    (:goal
        (and
            (omelette-made)
            (used e1)
            (used e2)
            (used e3)
        )
    )
)
