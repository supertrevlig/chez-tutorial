# Lists

**Pairs**

```scheme
;; cons creates a pair of two values
(cons 1 2) ; => (1 . 2)
(cons 1 '()) ; => (1)
(cons 1 '(2 3)) ; => (1 2 3)

;; car and cdr return the two components
(car (cons 1 2)) ; => 1
(cdr (cons 1 2)) ; => 2

;; pair? recognizes pairs
(pair? (cons 1 2)) ; => #t
(pair? '(1 2)) ; => #t
(pair? '()) ; => #f
```

**Lists**

```scheme
;; the empty list is a special object
'() ; => ()

;; a list is a chain of pairs ending in the empty list
'(1 2 3) ; => (1 2 3)
(list 1 2 3) ; => (1 2 3)
(cons 1 '(2 3)) ; => (1 2 3)

;; nested lists are ordinary list elements
'(1 (2 3) 4) ; => (1 (2 3) 4)

;; an improper list does not end in the empty list
'(1 2 . 3) ; => (1 2 . 3)
```

**List predicates and length**

```scheme
;; list? is true only for proper lists
(list? '()) ; => #t
(list? '(1 2 3)) ; => #t
(list? '(1 2 . 3)) ; => #f
(list? (cons 1 2)) ; => #f

;; null? is true only for the empty list
(null? '()) ; => #t
(null? '(1)) ; => #f

;; length is defined for proper lists
(length '()) ; => 0
(length '(1 2 3)) ; => 3
```

**Accessing list elements**

```scheme
;; car and cdr walk the list
(car '(1 2 3)) ; => 1
(cdr '(1 2 3)) ; => (2 3)
(cadr '(1 2 3)) ; => 2
(caddr '(1 2 3)) ; => 3

;; list-ref indexes from zero
(list-ref '(1 2 3) 0) ; => 1
(list-ref '(1 2 3) 2) ; => 3

;; list-tail returns the sublist starting at an index
(list-tail '(1 2 3) 1) ; => (2 3)
(list-tail '(1 2 3) 3) ; => ()
```

**Constructing and combining lists**

```scheme
;; list creates a new list
(list 1 2 3) ; => (1 2 3)
(cons 1 '(2 3)) ; => (1 2 3)

;; append concatenates lists
(append '(1 2) '(3 4)) ; => (1 2 3 4)
(append '() '(1 2)) ; => (1 2)

;; reverse returns a new reversed list
(reverse '(1 2 3)) ; => (3 2 1)
```

**Searching and association lists**

```scheme
;; memq, memv, and member return the tail starting at the match
(memq 'b '(a b c)) ; => (b c)
(memq 'z '(a b c)) ; => #f
(memv 2 '(1 2 3)) ; => (2 3)
(member '(2) '((1) (2) (3))) ; => ((2) (3))

;; assq, assv, and assoc search association lists
(assq 'b '((a 1) (b 2))) ; => (b 2)
(assv 2 '((1 a) (2 b))) ; => (2 b)
(assoc '(2) '(((1) a) ((2) b))) ; => ((2) b)
```

**Mapping and iteration**

```scheme
;; map applies a procedure to each element and returns a new list
(map (lambda (n) (* n 2)) '(1 2 3)) ; => (2 4 6)

;; with multiple lists, Chez requires equal lengths
(map + '(1 2) '(3 4)) ; => (4 6)

;; for-each is for side effects and returns unspecified
(for-each (lambda (x) (format #t "~a " x)) '(1 2 3)) ; prints: 1 2 3
```

**Mutating pairs and lists**

```scheme
;; set-car! and set-cdr! mutate pairs
(let ([p (list 1 2)])
  (set-car! p 3)
  p) ; => (3 2)

(let ([p (list 1 2)])
  (set-cdr! p '(3 4))
  p) ; => (1 3 4)
```

**More list utilities**

```scheme
;; make-list creates a list of repeated values
(make-list 3 'x) ; => (x x x)

;; iota creates 0 through n-1
(iota 4) ; => (0 1 2 3)

;; list-copy copies the top-level list structure
(list-copy '(1 2 3)) ; => (1 2 3)

;; list-head returns the first n elements
(list-head '(1 2 3 4) 2) ; => (1 2)

;; last-pair returns the final pair
(last-pair '(1 2 3)) ; => (3)

;; filter keeps elements that satisfy a predicate
(filter odd? '(1 2 3 4)) ; => (1 3)

;; fold-left and fold-right combine elements with an accumulator
(fold-left + 0 '(1 2 3)) ; => 6
(fold-right cons '() '(1 2 3)) ; => (1 2 3)
```
