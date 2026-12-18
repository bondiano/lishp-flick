;; Tail-recursive Collatz step counter over 1..300 (tight tail recursion, %, if, int ops)
(defn collatz-steps (n acc)
  (if (_=_ n 1)
      acc
      (if (_=_ (_%_ n 2) 0)
          (collatz-steps (_/_ n 2) (_+_ acc 1))
          (collatz-steps (_+_ (_*_ 3 n) 1) (_+_ acc 1)))))

(defn sum-collatz (i limit total)
  (if (_>_ i limit)
      total
      (sum-collatz (_+_ i 1) limit (_+_ total (collatz-steps i 0)))))

(defn bench ()
  (sum-collatz 1 300 0))
