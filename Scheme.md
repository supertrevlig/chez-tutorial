Literal values.

```scheme
;; a boolean literal evaluates to itself
#t ; => #t

;; a number literal evaluates to itself
23 ; => 23
```

Compound expressions.

```scheme
;; a compound expression applies + to its two operands
(+ 23 42) ; => 65

;; nested compound expressions are evaluated inside out
(+ 14 (* 23 42)) ; => 980

;; parentheses are required to show the operator's scope
(* (+ 1 2) (- 10 4)) ; => 18
```
