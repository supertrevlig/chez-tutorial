Literal values.

```scheme
;; a boolean literal evaluates to itself
#t ; => #t

;; a number literal evaluates to itself
5 ; => 5
```

Compound expressions.

```scheme
;; a compound expression applies + to its two operands
(+ 2 3) ; => 5

;; nested compound expressions are evaluated inside out
(+ 1 (* 2 3)) ; => 7

;; parentheses are required to show the operator's scope
(* (+ 1 2) (- 5 3)) ; => 6
```

Variables and binding.

```scheme
;; let binds x to 2 and y to 3 within its body
(let ((x 2)
      (y 3))
  (+ x y)) ; => 5

;; the body can use the bound values in any expression
(let ((x 2)
      (y 3))
  (* x y)) ; => 6

;; an inner let can bind another variable while x stays visible
(let ((x 2))
  (let ((y 3))
    (+ x y))) ; => 5
```

Definitions.

```scheme
;; define creates a top-level binding for x and has no value
(define x 2)

;; define creates a top-level binding for y and has no value
(define y 3)

;; later expressions can refer to the top-level bindings
(+ x y) ; => 5

;; a local binding shadows the top-level y inside its body
(let ((y 4))
  (+ x y)) ; => 6

;; nested bindings shadow from the inside out
(let ((y 4))
  (let ((y 5))
    (+ x y))) ; => 7
```

Forms.

```scheme
;; a definition is a form whose first subform is the keyword define
(define x 2)

;; an expression is also a form; here the first subform is the variable *
(* x 3) ; => 6

;; define, y, and 2 are subforms of this form
(define y 2)
```
