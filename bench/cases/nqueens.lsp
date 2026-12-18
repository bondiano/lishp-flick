;; N-Queens solver (N = 7 -> 40 solutions): backtracking, lists, recursion, closures
(defn safe? (col dist placed)
  (if (_=_ placed nil)
      true
      (do
        (def q (car placed))
        (if (_=_ col q)
            false
            (if (_=_ (_-_ col q) dist)
                false
                (if (_=_ (_-_ q col) dist)
                    false
                    (safe? col (_+_ dist 1) (cdr placed))))))))

(defn try-cols (n row col placed acc)
  (if (_>_ col n)
      acc
      (if (safe? col 1 placed)
          (try-cols n row (_+_ col 1) placed (_+_ acc (solve n (_+_ row 1) (cons col placed))))
          (try-cols n row (_+_ col 1) placed acc))))

(defn solve (n row placed)
  (if (_>_ row n)
      1
      (try-cols n row 1 placed 0)))

(defn bench ()
  (solve 7 1 nil))
