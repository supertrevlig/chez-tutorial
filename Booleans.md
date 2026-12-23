# Booleans

**Boolean literals**

```scheme
#t ; => #t
#f ; => #f

;; Chez also accepts alternative spellings and case variations
#true ; => #t
#false ; => #f
#T ; => #t
#TRUE ; => #t
```

**Truthiness**

```scheme
;; only #f is false
(if #f 'yes 'no) ; => no
(if #t 'yes 'no) ; => yes

;; every other value is true
(if 0 'yes 'no) ; => yes
(if "" 'yes 'no) ; => yes
(if '() 'yes 'no) ; => yes
```

**Negation**

```scheme
(not #t) ; => #f
(not #f) ; => #t
(not 0) ; => #f
(not '()) ; => #f
```

**Boolean predicates**

```scheme
;; boolean? recognizes the two boolean values
(boolean? #t) ; => #t
(boolean? #f) ; => #t
(boolean? 0) ; => #f

;; boolean=? compares boolean values
(boolean=? #t #t) ; => #t
(boolean=? #t #f) ; => #f
(boolean=? #t #t #t) ; => #t
```

**Boolean forms**

```scheme
;; and returns the last value if all values are true, otherwise #f
(and #t #t) ; => #t
(and 1 2) ; => 2
(and #f (error "not reached")) ; => #f

;; or returns the first true value, otherwise #f
(or #f #f) ; => #f
(or #f 2) ; => 2
(or 1 (error "not reached")) ; => 1

;; identity values
(and) ; => #t
(or) ; => #f
```
