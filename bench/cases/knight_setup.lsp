;; Dynamic eval + symbol + string concat + set! modeled directly on examples/knight.lsp
(defn knight-run (n m)
  (def knight-moves '((2 1) (2 -1) (-2 1) (-2 -1) (1 2) (1 -2) (-1 2) (-1 -2)))
  (defn check-pos? (p) (and (<= 1 (car p) n) (<= 1 (car (cdr p)) m)))
  (def all-cells
    (concat (map (lambda (r)
                   (map (lambda (c) (list r c))
                        (range 1 (+ 1 m))))
                 (range 1 (+ 1 n)))))
  (def valid-steps
    (concat (map (lambda (cell)
                   (filter (lambda (step) (check-pos? (car step)))
                           (map (lambda (delta-move) (list (zip-with + cell delta-move) cell))
                                knight-moves)))
                 all-cells)))
  (def steps-init-code
    (cons do (map (lambda (step) (list def (symbol (++ step)) false)) valid-steps)))
  (defn steps-set-gen ()
    (eval steps-init-code)
    (defn add (x) (eval (list set! (symbol (++ x)) true)))
    (defn has? (x) (eval (symbol (++ x))))
    (lambda (cmd) (eval cmd)))
  (def s (steps-set-gen))
  (def first-step (car valid-steps))
  ((s 'add) first-step)
  (if ((s 'has?) first-step) (length valid-steps) 0))

(defn bench ()
  (knight-run 5 4))
