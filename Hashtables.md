# Hashtables

**Creating hashtables**

```scheme
;; make-eq-hashtable compares keys with eq?
(define eq-table (make-eq-hashtable))

;; make-eqv-hashtable compares keys with eqv?
(define eqv-table (make-eqv-hashtable))

;; make-hashtable takes a hash function and an equivalence function
(define equal-table (make-hashtable equal-hash equal?))
```

**Hashtable predicates and size**

```scheme
(hashtable? (make-eq-hashtable)) ; => #t
(hashtable? '(not a table)) ; => #f

(hashtable-size (make-eq-hashtable)) ; => 0
```

**Setting and reading entries**

```scheme
(define h (make-eq-hashtable))

(hashtable-set! h 'a 1)
(hashtable-set! h 'b 2)

(hashtable-ref h 'a 0) ; => 1
(hashtable-ref h 'c 0) ; => 0
(hashtable-contains? h 'a) ; => #t
(hashtable-contains? h 'c) ; => #f
(hashtable-size h) ; => 2

(hashtable-delete! h 'a)
(hashtable-size h) ; => 1
(hashtable-ref h 'a 0) ; => 0
```

**Updating entries**

```scheme
(define counts (make-hashtable equal-hash equal?))

;; hashtable-update! applies a procedure to the existing value or a default
(hashtable-update! counts 'a (lambda (n) (+ n 1)) 0)
(hashtable-update! counts 'a (lambda (n) (+ n 1)) 0)
(hashtable-update! counts 'b (lambda (n) (+ n 1)) 0)

(hashtable-ref counts 'a 0) ; => 2
(hashtable-ref counts 'b 0) ; => 1
```

**Equality and keys**

```scheme
;; eq? keys compare by identity
(define by-identity (make-eq-hashtable))
(hashtable-set! by-identity (list 1 2) 'found)
(hashtable-ref by-identity (list 1 2) 'missing) ; => missing

;; equal? keys compare by contents
(define by-contents (make-hashtable equal-hash equal?))
(hashtable-set! by-contents (list 1 2) 'found)
(hashtable-ref by-contents (list 1 2) 'missing) ; => found

;; eqv? works well for numbers
(define by-number (make-eqv-hashtable))
(hashtable-set! by-number 3 'three)
(hashtable-ref by-number 3 'missing) ; => three
```

**Iterating over entries**

```scheme
(define h (make-eq-hashtable))
(hashtable-set! h 'a 1)
(hashtable-set! h 'b 2)

;; entry order is unspecified
(hashtable-keys h) ; => #(a b) or #(b a)
(hashtable-values h) ; => #(1 2) or #(2 1)
(hashtable-entries h) ; returns two vectors: keys and values
```

**Copying and clearing**

```scheme
(define h (make-eq-hashtable))
(hashtable-set! h 'a 1)

;; hashtable-copy is immutable unless the second argument is true
(define immutable-copy (hashtable-copy h))
(hashtable-ref immutable-copy 'a 0) ; => 1

(define mutable-copy (hashtable-copy h #t))
(hashtable-set! mutable-copy 'b 2)
(hashtable-size mutable-copy) ; => 2

;; hashtable-clear! removes all entries
(hashtable-clear! h)
(hashtable-size h) ; => 0
```

**Chez-specific hashtable operations**

```scheme
(define h (make-eq-hashtable))

;; hashtable-cell returns a mutable key/value cell
(define cell (hashtable-cell h 'a 1))
cell ; => (a . 1)
(hashtable-ref h 'a 0) ; => 1
(set-cdr! cell 2)
(hashtable-ref h 'a 0) ; => 2

;; hashtable-ref-cell returns #f when the key is missing
(hashtable-ref-cell h 'a) ; => (a . 2)
(hashtable-ref-cell h 'missing) ; => #f

;; hashtable-values returns a vector of the values
(hashtable-values h) ; => #(2)

;; eq-hashtable? identifies eq-specific hashtables
(eq-hashtable? h) ; => #t
(eq-hashtable? (make-eqv-hashtable)) ; => #f
```
