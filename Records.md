# Records

**Defining a record type**

```scheme
;; define-record-type defines a constructor, predicate, and field accessors
(define-record-type (point make-point point?)
  (fields (immutable x point-x)
          (immutable y point-y)))

(define p (make-point 1 2))

(point? p) ; => #t
(point? 3) ; => #f
(point-x p) ; => 1
(point-y p) ; => 2
```

**Mutable fields**

```scheme
;; mutable fields name a getter and a setter
(define-record-type (counter make-counter counter?)
  (fields (mutable count counter-count set-counter-count!)
          (immutable label counter-label)))

(define c (make-counter 0 'demo))

(counter-count c) ; => 0
(counter-label c) ; => demo

(set-counter-count! c 1)
(counter-count c) ; => 1
```

**Record introspection**

```scheme
;; continuing with c from the mutable fields example
(record? c) ; => #t
(record? 3) ; => #f

(record-type-name (record-rtd c)) ; => counter
(record-type-field-names (record-rtd c)) ; => #(count label)

(record-field-mutable? (record-rtd c) 0) ; => #t
(record-field-mutable? (record-rtd c) 1) ; => #f
```

**Nongenerative record types**

```scheme
(define-record-type (point make-point point?)
  (nongenerative point-type)
  (fields (immutable x point-x)
          (immutable y point-y)))

(define-record-type (point2 make-point2 point2?)
  (nongenerative point-type)
  (fields (immutable x point2-x)
          (immutable y point2-y)))

;; both declarations share the same record type descriptor
(eq? (record-rtd (make-point 1 2))
     (record-rtd (make-point2 3 4))) ; => #t
```
