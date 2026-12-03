(define (domain egg-omelette) 
    (:requirements :strips :typing :existential-preconditions :partial-observability)
    (:types egg bowl)
    (:predicates
        (in-carton ?e - egg)                ; egg is still whole in the carton
        (broken ?e - egg)                   ; egg has been cracked open
        (rotten ?e - egg)                   ; hidden: egg is rotten
        (in-bowl ?e - egg ?b - bowl)        ; egg's contents are in bowl ?b
        (bowl-empty ?b - bowl)
        (bowl-contaminated ?b - bowl)       ; a rotten egg was broken into ?b
        (used ?e - egg)                     ; egg's contents went into the omelette
        (omelette-made)
    )

    ;; Hidden state variable for each egg
    (:obs-variable (rotten-var ?e - egg) (rotten ?e))         ; binary
    (:obs-variable (fresh-var ?e - egg) (not (rotten ?e)))    ; binary
    (:state-variable (contaminated-var ?i - bowl) (bowl-contaminated ?b))                     ; binary variable

    ;; Sensing: only available once the egg has been broken
    (:sensing-model
        :parameters (?e - egg)
        :model-for (rotten ?e)
        :precondition (broken ?e)
        :such-that (rotten ?e)
    )

    (:sensing-model
        :parameters (?e - egg)
        :model-for (not (rotten ?e))
        :precondition (broken ?e)
        :such-that (not (rotten ?e))
    )

    ;; Break an egg into a bowl. Breaking a rotten egg contaminates the bowl.
    (:action break-egg
        :parameters (?e - egg ?b - bowl)
        :precondition (and (in-carton ?e)
                           (not (bowl-contaminated ?b))
                           (not (omelette-made)))
        :effect (and (not (in-carton ?e))
                     (broken ?e)
                     (in-bowl ?e ?b)
                     (not (bowl-empty ?b))
                     (when (rotten ?e) (bowl-contaminated ?b))
                     (when (not (rotten ?e)) (not (bowl-contaminated ?b))))
    )

    ;; Transfer all contents of ?from into ?to (both must be clean and ?from non-empty)
    (:action transfer
        :parameters (?from - bowl ?to - bowl)
        :precondition (and (not (= ?from ?to))
                           (not (bowl-empty ?from))
                           (not (bowl-contaminated ?from))
                           (not (bowl-contaminated ?to))
                           (not (omelette-made)))
        :effect (and (bowl-empty ?from)
                     (not (bowl-empty ?to))
                     (forall (?e - egg)
                         (when (in-bowl ?e ?from)
                               (and (not (in-bowl ?e ?from))
                                    (in-bowl ?e ?to)))))
    )

    ;; Throw away the contents of a contaminated bowl
    (:action discard
        :parameters (?b - bowl)
        :precondition (bowl-contaminated ?b)
        :effect (and (bowl-empty ?b)
                     (not (bowl-contaminated ?b))
                     (forall (?e - egg)
                         (when (in-bowl ?e ?b)
                               (and (not (in-bowl ?e ?b))
                                 (used ?e)
                               ))))
    )

    ;; Cook the contents of a clean, non-empty bowl into the one omelette
    (:action make-omelette
        :parameters (?b - bowl)
        :precondition (and (not (bowl-empty ?b))
                           (not (bowl-contaminated ?b))
                           (not (omelette-made)))
        :effect (and (omelette-made)
                     (bowl-empty ?b)
                     (forall (?e - egg)
                         (when (in-bowl ?e ?b)
                               (and (used ?e)
                                    (not (in-bowl ?e ?b))))))
    )
)
