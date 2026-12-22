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

Variables and binding.

```scheme
;; let binds x to 23 and y to 42 within its body
(let ((x 23)
      (y 42))
  (+ x y)) ; => 65

;; the body can use the bound values in any expression
(let ((x 23)
      (y 42))
  (* x y)) ; => 966

;; an inner let can bind another variable while x stays visible
(let ((x 23))
  (let ((y 42))
    (+ x y))) ; => 65
```
