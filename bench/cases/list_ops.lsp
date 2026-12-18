;; std.lsp list pipeline: range-tail, map-tail, filter, reverse, zip-with, foldl
(defn even? (x) (_=_ (_%_ x 2) 0))

(defn bench ()
  (def xs (range-tail 0 180))
  (def doubled (map-tail (fn (x) (_*_ x 2)) xs))
  (def evens (filter (fn (x) (_=_ (_%_ x 4) 0)) doubled))
  (def rev (reverse evens))
  (def pairs (zip-with (fn (a b) (_+_ a b)) evens rev))
  (foldl (fn (acc x) (_+_ acc x)) 0 pairs))
