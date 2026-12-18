;; Recursive Fibonacci using raw primitives (calls, if, single-arg env, int ops)
(defn fib (n)
  (if (_<_ n 2)
      n
      (_+_ (fib (_-_ n 1)) (fib (_-_ n 2)))))

(defn bench ()
  (fib 20))
