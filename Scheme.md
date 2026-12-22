# Scheme R6RS

**Literal values**

```scheme
;; a boolean literal evaluates to itself
#t ; => #t

;; a number literal evaluates to itself
5 ; => 5
```

**Compound expressions**

```scheme
;; a compound expression applies + to its two operands
(+ 2 3) ; => 5

;; nested compound expressions are evaluated inside out
(+ 1 (* 2 3)) ; => 7

;; parentheses are required to show the operator's scope
(* (+ 1 2) (- 5 3)) ; => 6
```

**Variables and binding**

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

**Definitions**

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

**Forms**

```scheme
;; a definition is a form whose first subform is the keyword define
(define x 2)

;; an expression is also a form; here the first subform is the variable *
(* x 3) ; => 6

;; define, y, and 2 are subforms of this form
(define y 2)
```

**Procedures**

```scheme
;; define creates a procedure named f that adds 3 to its argument
(define (f x)
  (+ x 3))

;; calling f binds x to 2 and evaluates the body
(f 2) ; => 5

;; procedures are objects and can be passed as arguments
(define (g p x)
  (p x))

;; the parameter p receives the procedure f
(g f 2) ; => 5

;; built-in operations such as + and * are procedures too
(define (h op x y)
  (op x y))

(h + 2 3) ; => 5
(h * 2 3) ; => 6

;; lambda evaluates to an unnamed procedure
((lambda (x) (+ x 3)) 2) ; => 5
```

**Procedure calls and syntactic keywords**

```scheme
;; define is a syntactic keyword, so this form is a definition, not a call
(define (f x)
  (+ x 3))

;; f is bound to a procedure rather than a keyword, so this is a procedure call
(f 2) ; => 5

;; the first subform can be an expression that evaluates to a procedure
((lambda (x) (+ x 3)) 2) ; => 5

;; let is a syntactic keyword, so this form follows let's rules rather than being a call
(let ((x 2))
  (+ x 3)) ; => 5
```

**Assignment**

```scheme
;; the body of let evaluates its expressions in order, and the last value is the result
(let ((x 2))
  (set! x 3)
  x) ; => 3

;; set! can update the same binding more than once
(let ((x 2))
  (set! x 3)
  (set! x (+ x 2))
  x) ; => 5

;; set! also updates a top-level binding
(define y 2)
(set! y 3)
y ; => 3
```

**Derived forms and macros**

```scheme
;; let can be written as an application of a lambda expression
(let ((x 2) (y 3))
  (+ x y)) ; => 5

((lambda (x y) (+ x y)) 2 3) ; => 5

;; the procedure definition shorthand is a derived form
(define (f x)
  (+ x 3))

;; it is equivalent to an explicit lambda definition
(define g
  (lambda (x)
    (+ x 3)))

(f 2) ; => 5
(g 2) ; => 5

;; define-syntax creates a new syntactic keyword named def
(define-syntax def
  (syntax-rules ()
    ((def name (arg ...) body)
     (define (name arg ...)
       body))))

;; the def form expands to a procedure definition
(def add3 (x)
  (+ x 3))

(add3 2) ; => 5
```

**Syntactic data and datum values**

```scheme
;; a quoted number evaluates to the number itself
'5 ; => 5

;; a quoted boolean evaluates to the boolean itself
'#t ; => #t

;; a quoted symbol evaluates to the symbol whose name is foo
'foo ; => foo

;; a quoted list evaluates to a list of datum values
'(1 2 3) ; => (1 2 3)

;; a quoted vector evaluates to a vector of datum values
'#(1 2 3) ; => #(1 2 3)

;; quoted code is just data: a list whose first element is the symbol +
'(+ 1 2) ; => (+ 1 2)

;; quoted forms can represent whole Scheme definitions
'(define (f x) (+ x 3)) ; => (define (f x) (+ x 3))
```

**Continuations**

```scheme
;; escape is called with 3, abandoning (+ 2 ...) and returning 3 to the caller of call-with-current-continuation
(+ 1 (call-with-current-continuation
       (lambda (escape)
         (+ 2 (escape 3))))) ; => 4

;; the escape procedure can be saved for later use
(define saved #f)

(+ 1 (call-with-current-continuation
       (lambda (escape)
         (set! saved escape)
         2))) ; => 3

;; calling the saved escape procedure reinstates the captured continuation
(saved 4) ; => 5

;; an escape procedure can be called multiple times
(saved 5) ; => 6

;; call/cc is the common short alias for call-with-current-continuation
(+ 1 (call/cc
       (lambda (escape)
         (+ 2 (escape 3))))) ; => 4
```

**Libraries**

```scheme
;; file hello.sls
(library (hello)
  (export hello-world)
  (import (rnrs base)
          (rnrs io simple))
  (define (hello-world)
    (display "Hello World")
    (newline)))
```

**Using a library**

```scheme
;; with hello.sls on the library path, import and call the exported procedure
(import (hello))
(hello-world) ; prints: Hello World
```
