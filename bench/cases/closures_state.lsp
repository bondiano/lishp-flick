;; Closures, nested lexical chains, currying, set! mutation and dambda dynamic scope
(defn make-counter (start step)
  (def val start)
  (lambda (n)
    (do
      (set! val (_+_ val (_*_ step n)))
      val)))

(defn deep-chain (a)
  (lambda (b)
    (lambda (c)
      (lambda (d)
        (_+_ a (_+_ b (_+_ c d)))))))

(def dyn-add (dambda (k) (_+_ dyn-base k)))

(defn run-dyn (dyn-base k)
  (dyn-add k))

(defn loop-state (i limit ctr add1 acc)
  (if (_>_ i limit)
      acc
      (do
        (def v1 (ctr (_%_ i 5)))
        (def v2 (((add1 2) 3) i))
        (def v3 (run-dyn i 7))
        (loop-state (_+_ i 1) limit ctr add1 (_+_ acc (_+_ v1 (_+_ v2 v3)))))))

(defn bench ()
  (def ctr (make-counter 10 3))
  (def add1 (deep-chain 1))
  (loop-state 1 1200 ctr add1 0))
