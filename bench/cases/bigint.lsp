;; Arbitrary-precision BigInt arithmetic: iterative fib(250) and factorial(100)
(defn fib-big-loop (n a b)
  (if (_=_ n 0)
      a
      (fib-big-loop (_-_ n 1) b (_+_ a b))))

(defn fact-big-loop (n acc)
  (if (_<_ n 2)
      acc
      (fact-big-loop (_-_ n 1) (_*_ acc n))))

(defn repeat-big (k acc)
  (if (_=_ k 0)
      acc
      (do
        (def f1 (fib-big-loop 250 0 1))
        (def f2 (fact-big-loop 100 1))
        (repeat-big (_-_ k 1) (_+_ acc (_%_ (_+_ f1 f2) 1000000000000000000000000000000))))))

(defn bench ()
  (repeat-big 30 0))
