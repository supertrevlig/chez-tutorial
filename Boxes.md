# Boxes

**Creating boxes**

```scheme
;; box wraps a value in a mutable cell
(box 3) ; prints: #&3
(box 'a) ; prints: #&a

;; boxes can contain other boxes
(box (box 3)) ; prints: #&#&3
```

**Reading and testing boxes**

```scheme
;; box? recognizes boxes
(box? (box 3)) ; => #t
(box? 3) ; => #f

;; unbox extracts the contents
(unbox (box 3)) ; => 3
(unbox (box 'a)) ; => a
(unbox (box (box 3))) ; prints: #&3
```

**Updating boxes**

```scheme
;; set-box! replaces the contents
(let ([b (box 3)])
  (set-box! b 4)
  b) ; prints: #&4

;; the updated value is visible through the box
(let ([b (box 3)])
  (set-box! b (+ (unbox b) 1))
  (unbox b)) ; => 4

;; multiple references share the same box
(let ([b (box 3)])
  (let ([read (lambda () (unbox b))])
    (set-box! b 4)
    (list (read) (unbox b)))) ; => (4 4)
```

**Shared mutable state across closures**

```scheme
;; two closures can share the same mutable cell
(let ([count (box 0)])
  (let ([inc! (lambda ()
                (set-box! count (+ (unbox count) 1)))]
        [get  (lambda () (unbox count))])
    (inc!)
    (inc!)
    (get))) ; => 2

;; each call to make-counter creates an independent box
(define make-counter
  (lambda ()
    (let ([count (box 0)])
      (lambda ()
        (set-box! count (+ (unbox count) 1))
        (unbox count)))))

(define counter (make-counter))
(counter) ; => 1
(counter) ; => 2
```

**Mutable and immutable boxes**

```scheme
;; boxes are mutable by default
(mutable-box? (box 3)) ; => #t
(mutable-box? (box-immutable 3)) ; => #f

;; box-immutable creates a box that cannot be modified
(immutable-box? (box-immutable 3)) ; => #t
```

**Atomic compare-and-swap**

```scheme
;; box-cas! changes the box when its current contents are eq? to old
(let ([b (box 'old)])
  (list (box-cas! b 'old 'new)
        (unbox b))) ; => (#t new)

;; the box is unchanged when the comparison fails
(let ([b (box 'new)])
  (list (box-cas! b 'old 'wrong)
        (unbox b))) ; => (#f new)
```
