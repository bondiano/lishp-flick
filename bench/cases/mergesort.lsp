;; Merge sort on 250 deterministic pseudo-random integers (cons, car, cdr, structural recursion)
(defn lcg-list (n seed acc)
  (if (_=_ n 0)
      acc
      (do
        (def next (_%_ (_+_ (_*_ seed 1103515245) 12345) 65536))
        (lcg-list (_-_ n 1) next (cons next acc)))))

(defn split-list (xs left right)
  (if (_=_ xs nil)
      (cons left (cons right nil))
      (split-list (cdr xs) right (cons (car xs) left))))

(defn merge-rev (a b acc)
  (if (_=_ a nil)
      (append-reverse acc b)
      (if (_=_ b nil)
          (append-reverse acc a)
          (if (_<_ (car a) (car b))
              (merge-rev (cdr a) b (cons (car a) acc))
              (merge-rev a (cdr b) (cons (car b) acc))))))

(defn mergesort (xs)
  (if (_=_ xs nil)
      nil
      (if (_=_ (cdr xs) nil)
          xs
          (do
            (def parts (split-list xs nil nil))
            (merge-rev (mergesort (car parts))
                       (mergesort (car (cdr parts)))
                       nil)))))

(defn checksum (xs idx acc)
  (if (_=_ xs nil)
      acc
      (checksum (cdr xs) (_+_ idx 1) (_%_ (_+_ acc (_*_ (car xs) idx)) 1000000007))))

(defn bench ()
  (checksum (mergesort (lcg-list 250 42 nil)) 1 0))
