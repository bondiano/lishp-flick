;; Heavy macro expansion: cond, and, or, when, match, +=, -=, custom let1 macro
(defmacro let1 (var expr body)
  (list (list 'lambda (list var) body) expr))

(defn classify-step (n)
  (let1 r (_%_ n 6)
    (cond
      (or (_=_ r 0) (_=_ r 3)) 3
      (and (_>_ r 0) (_<_ r 3)) 2
      (_=_ r 4) 5
      1)))

(defn macro-loop (i limit total)
  (if (_>_ i limit)
      total
      (do
        (def pair (list i (_+_ i 1) (_*_ i 2)))
        (match (a b . rest) pair)
        (def delta (classify-step a))
        (when (_=_ (_%_ b 2) 0)
          (+= total delta))
        (when (_=_ (_%_ a 3) 0)
          (-= total 1))
        (macro-loop (_+_ i 1) limit (_+_ total (car rest))))))

(defn bench ()
  (macro-loop 1 80 0))
