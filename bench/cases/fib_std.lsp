;; Recursive Fibonacci using std.lsp variadic +, -, < (variadic args, reduce, cond macro)
(defn fib-std (n)
  (if (< n 2)
      n
      (+ (fib-std (- n 1)) (fib-std (- n 2)))))

(defn bench ()
  (fib-std 14))
