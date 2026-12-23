# Vectors

**Vector literals**

```scheme
;; vectors are written with #( and ) and must be quoted as literals
'#(1 2 3) ; => #(1 2 3)
'#(a b c) ; => #(a b c)
'#() ; => #()

;; vectors can contain other vectors
'#(1 #(2 3) 4) ; => #(1 #(2 3) 4)
```

**Vector predicates and length**

```scheme
;; vector? recognizes vectors
(vector? '#(1 2 3)) ; => #t
(vector? '(1 2 3)) ; => #f

;; vector-length returns the number of elements
(vector-length '#(1 2 3)) ; => 3
(vector-length '#()) ; => 0
```

**Constructing vectors**

```scheme
;; make-vector creates a vector filled with one value
(make-vector 3 'x) ; => #(x x x)

;; vector builds a vector from its arguments
(vector 1 2 3) ; => #(1 2 3)
(vector) ; => #()

;; vector-copy returns a new vector
(vector-copy '#(1 2 3)) ; => #(1 2 3)
(vector-copy '#(1 2 3 4) 1 2) ; => #(2 3)
```

**Indexing and updating**

```scheme
;; vector-ref uses zero-based indexing
(vector-ref '#(a b c) 0) ; => a
(vector-ref '#(a b c) 2) ; => c

;; vector-set! mutates a vector
(let ([v (vector 1 2 3)])
  (vector-set! v 1 4)
  v) ; => #(1 4 3)
```

**Filling, copying, and appending**

```scheme
;; vector-fill! replaces all elements
(let ([v (vector 1 2 3)])
  (vector-fill! v 'x)
  v) ; => #(x x x)

;; vector-copy! copies elements from one vector into another
(let ([src '#(1 2 3)]
      [dst (vector 0 0 0)])
  (vector-copy! src 1 dst 0 2)
  dst) ; => #(2 3 0)

;; vector-append concatenates vectors
(vector-append '#(1 2) '#(3 4)) ; => #(1 2 3 4)
```

**Conversions**

```scheme
;; vector->list and list->vector convert between vectors and lists
(vector->list '#(1 2 3)) ; => (1 2 3)
(list->vector '(1 2 3)) ; => #(1 2 3)
```

**Iteration and mapping**

```scheme
;; vector-map applies a procedure to each element
(vector-map (lambda (n) (* n 2)) '#(1 2 3)) ; => #(2 4 6)

;; vector-for-each is for side effects
(vector-for-each (lambda (x) (format #t "~a " x)) '#(1 2 3)) ; prints: 1 2 3
```

**Chez-specific vector operations**

```scheme
;; vector-set/copy returns a new vector with one element changed
(vector-set/copy '#(1 2 3) 1 4) ; => #(1 4 3)

;; vectors are mutable by default
(mutable-vector? (vector 1 2 3)) ; => #t
(mutable-vector? (vector->immutable-vector (vector 1 2 3))) ; => #f
(immutable-vector? (vector->immutable-vector (vector 1 2 3))) ; => #t

;; vector-cas! atomically swaps an element when it is eq? to the old value
(let ([v (vector 'old0 'old1 'old2)])
  (list (vector-cas! v 1 'old1 'new1)
        (vector-ref v 1))) ; => (#t new1)

(let ([v (vector 'old0 'old1 'old2)])
  (list (vector-cas! v 2 'old1 'new2)
        (vector-ref v 2))) ; => (#f old2)
```
