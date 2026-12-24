;;; Chez Scheme: A Brief Introduction
;;;
;;; This tutorial introduces the basic syntax, evaluation rules, binding
;;; forms, procedures, and data types of Chez Scheme. It is intended to be
;;; read and evaluated in one sitting; it is not a complete language manual.
;;;
;;; Start Chez Scheme with the shell command "scheme". At the > prompt,
;;; enter (load "tutorial.ss"), or copy individual expressions into the
;;; REPL (read-evaluate-print loop) as you read.
;;;
;;; A semicolon starts a comment that continues to the end of the line.
;;; This file uses the following conventions:
;;;
;;;   ; => value     the preceding expression evaluates to value
;;;   ; prints: ...  evaluation produces the indicated output
;;;
;;; No result is shown for definitions or forms whose values are unspecified.
;;; Chez Scheme extends R6RS Scheme. Chez-specific features are identified
;;; as such when they are introduced.


;;; 1. Forms, expressions, and evaluation
;;; =====================================

;; Form is the general name for a syntactic part of a Scheme program.
;; Two important kinds of forms are expressions and definitions.
;;
;; An expression can be evaluated to produce a value. More generally,
;; Scheme expressions can produce multiple values, although most expressions
;; in this tutorial produce exactly one.
;;
;; A definition establishes a binding. Definitions are not expressions and
;; cannot appear everywhere an expression is required.
;;
;; For example:
;;
;;   (define x 23)   is a definition.
;;   (* x 2)         is an expression.
;;   23              is a subform of the definition above.

;; Compound expressions are written using prefix notation. In a procedure
;; call, the operator precedes its operands:
;;
;;   (operator operand ...)
;;
;; Parentheses indicate program structure; they are not optional grouping
;; symbols as they often are in mathematics. Adding another pair of
;; parentheses can change the meaning of an expression.

;; The evaluation rule depends on the kind of expression being evaluated.

;; Literal expressions for numbers, booleans, characters, and strings
;; evaluate to the objects they denote. These objects are often described
;; as self-evaluating.

42                                             ; => 42
"hello"                                        ; => "hello"

;; A variable reference evaluates to the value stored in the location
;; associated with the variable. The identifier + is an ordinary variable
;; whose initial value is the addition procedure.
;;
;; A predicate is a procedure that returns a boolean; predicate names
;; conventionally end in ?. procedure? reports whether its argument is a
;; procedure.

(procedure? +)                                 ; => #t

;; A procedure call has the general form:
;;
;;   (operator-expression operand-expression ...)
;;
;; Scheme evaluates the operator expression and the operand expressions,
;; then applies the resulting procedure to the resulting argument values.
;; Nested expressions are evaluated by applying this rule recursively.

(+ 1 2)                                        ; => 3
(* (+ 1 2) (- 10 4))                           ; => 18

;; The order in which the operator and operand expressions are evaluated
;; is unspecified. Do not write code that depends on their relative order
;; when evaluation has side effects.

;; Not every parenthesized form is a procedure call. A form whose first
;; subform is a syntactic keyword follows the rules associated with that
;; keyword. Such forms are commonly called special forms; the Scheme
;; literature also calls them syntactic forms.
;;
;; For example, if evaluates its test and then evaluates only the selected
;; branch. The division below is therefore never performed.

(if #t 'yes (/ 1 0))                           ; => yes

;; Similarly, quote does not evaluate its subform. It returns the datum
;; written after the keyword.

(quote (+ 1 2))                                ; => (+ 1 2)

;; If if and quote were ordinary procedures, their argument expressions
;; would all be evaluated before the procedure was called. Their specialized
;; evaluation rules are why they are syntactic forms rather than procedures.

;; A small set of core forms includes quote, lambda, if, and set!. Many
;; other familiar forms, including let, cond, and, and or, are derived
;; forms, also called syntactic extensions. They can be explained and
;; implemented in terms of more fundamental forms.


;;; 2. Constants and quotation
;;; ==========================

;; Booleans represent true and false.

#t                                             ; => #t
#f                                             ; => #f

;; Numbers may be exact or inexact. Exact integers and rational numbers
;; can have arbitrary precision. Inexact numbers are commonly represented
;; using floating-point arithmetic.

42                                             ; => 42
-17                                            ; => -17
3/4                                            ; => 3/4
5.0                                            ; => 5.0
3+5i                                           ; => 3+5i

;; exact? reports whether its argument is an exact number.

(exact? 3/4)                                   ; => #t
(exact? 5.0)                                   ; => #f

;; Characters use #\ notation, and strings are enclosed in double quotes.

#\a                                            ; => #\a
#\space                                        ; => #\space
"hello"                                        ; => "hello"

;; An unquoted identifier is a variable reference, not a symbol constant.
;; Use quote when the symbol itself is the desired value.

'foo                                           ; => foo
(quote foo)                                    ; => foo

;; The apostrophe is an abbreviation: 'datum means (quote datum).
;; Quote returns the datum represented by its subform without evaluating
;; that subform as program code.

(+ 1 2)                                        ; => 3
'(+ 1 2)                                       ; => (+ 1 2)

'()                                            ; => ()
'(1 2 3)                                       ; => (1 2 3)
'#(1 2 3)                                      ; => #(1 2 3)

;; Thus Scheme source code can also be represented as Scheme data. A quoted
;; list beginning with + is data; the corresponding unquoted expression is
;; a procedure call.
;;
;; Quoting numbers and strings is permitted but unnecessary because they
;; are already self-evaluating. Quoted objects are literal constants and
;; should not be modified. Use constructors such as list, string, and
;; vector when fresh mutable objects are required.

;; Quasiquote constructs data while allowing selected subexpressions to be
;; evaluated. A backquote (`) introduces a quasiquoted datum, a comma (,)
;; marks an expression to evaluate, and comma-at (,@) evaluates an
;; expression whose list value is spliced into the surrounding list.
;;
;; These are abbreviations for quasiquote, unquote, and unquote-splicing,
;; respectively.

`(a ,(+ 1 1))                                  ; => (a 2)
`(a ,@(list 1 2) z)                            ; => (a 1 2 z)


;;; 3. Variables, definitions, and local bindings
;;; =============================================

;; At the interactive top level, define adds a variable binding to the
;; current interaction environment. The binding is available to subsequent
;; expressions unless it is shadowed by a local binding.

(define x 2)
(define y 3)

(+ x y)                                        ; => 5

;; The let form creates local variable bindings:
;;
;;   (let ([variable init] ...) body ...)
;;
;; Each init is evaluated in the environment outside the let, before any
;; of the new bindings is established. Their evaluation order is unspecified.
;; The body is then evaluated with the new bindings in scope.

(let ([a 2]
      [b 3])
  (+ a b))                                     ; => 5

;; The bindings are visible only within the body of the let. A body may
;; contain several expressions; they are evaluated sequentially, and the
;; values of the last expression become the values of the let expression.
;;
;; Chez Scheme treats matching brackets like matching parentheses. Brackets
;; are conventionally used around bindings and conditional clauses to make
;; the structure easier to read; they do not alter the evaluation rules.

;; The difference between let and let* becomes visible when one initializer
;; refers to another variable being bound. With let, every initializer sees
;; the surrounding environment.

(define z 10)

(let ([z 1]
      [w (+ z 1)])
  (list z w))                                  ; => (1 11)

;; With let*, bindings are established sequentially from left to right.
;; The initializer for w therefore sees the new binding of z.

(let* ([z 1]
       [w (+ z 1)])
  (list z w))                                  ; => (1 2)

z                                              ; => 10

;; Scheme is lexically scoped: a variable reference is associated with the
;; innermost surrounding binding for that variable. An inner binding with
;; the same name shadows the outer binding.

(let ([x 10])
  (let ([x (+ x 1)])
    x))                                        ; => 11

;; The initializer (+ x 1) refers to the outer x, because the inner binding
;; is not yet in scope there. The body refers to the inner x.

;; The procedure values returns its arguments as multiple values. Most
;; expression contexts expect exactly one value, so multiple results must
;; be received by a context that supports them. let-values binds the values
;; returned by an expression using parameter lists similar to those of
;; lambda.

(let-values ([(x y) (values 1 2)])
  (+ x y))                                     ; => 3

;; Multiple-value returns are also used by library procedures. div-and-mod
;; returns both the quotient and remainder of its two numeric arguments.

(let-values ([(q r) (div-and-mod 17 5)])
  (list q r))                                  ; => (3 2)

;; call-with-values provides another way to consume multiple values. It
;; calls the first procedure with no arguments, then passes all of its
;; results as arguments to the second procedure.

(call-with-values
  (lambda () (values 1 2))
  +)                                           ; => 3

;; let*-values is the sequential counterpart of let-values, just as let*
;; is the sequential counterpart of let.

;; set! is assignment, not definition. It evaluates an expression and stores
;; the resulting value in the location of an existing variable binding.
;; The result of the set! expression itself is unspecified.

(define counter 0)

(set! counter (+ counter 1))
counter                                        ; => 1

(let ([n 10])
  (set! n (- n 1))
  n)                                           ; => 9

;; Use begin to group expressions where only one expression is expected.
;; Its subexpressions are evaluated from left to right, normally for their
;; side effects, and the values of the last expression are returned.

(begin
  (set! counter (+ counter 1))
  counter)                                     ; => 2


;;; 4. Procedures
;;; =============

;; A lambda expression creates a procedure:
;;
;;   (lambda (parameter ...) body ...)
;;
;; Evaluating lambda does not evaluate the procedure body. Instead, it
;; produces a procedure that remembers the lexical environment in which
;; the lambda expression was evaluated.

(procedure? (lambda (x) (* x x)))              ; => #t

;; A procedure can be applied immediately. The operator position contains
;; an expression whose value is the procedure to be called.

((lambda (x) (* x x)) 5)                       ; => 25

;; When the procedure is called, its parameters are bound to fresh locations
;; containing the argument values. The body is evaluated in that extended
;; environment, and the values of its last expression are returned.

;; A procedure is a value independently of any name given to it. The
;; following definition binds the name square to a procedure.

(define square
  (lambda (x)
    (* x x)))

(square 5)                                     ; => 25

;; Procedure-definition syntax is a convenient derived form. The following
;; definition is equivalent to the preceding definition of square.

(define (square-alternative x)
  (* x x))

(square-alternative 5)                         ; => 25

;; Procedures can accept several parameters and have several expressions
;; in their bodies.

(define (average x y)
  (/ (+ x y) 2))

(average 3 5)                                  ; => 4

;; Definitions may also appear at the beginning of a body. These internal
;; definitions create bindings local to that body and must precede its
;; expressions.

(let ([x 3])
  (define (add-x y)
    (+ x y))
  (add-x 4))                                   ; => 7

;; Procedures are first-class values: they can be passed as arguments,
;; returned by other procedures, and stored in data structures.

(define (apply-twice f x)
  (f (f x)))

(apply-twice square 3)                         ; => 81
(apply-twice (lambda (n) (+ n 1)) 10)          ; => 12

;; The parameter specification of lambda can also describe a variable number
;; of arguments. A single variable receives a list containing every argument.
;; In a dotted parameter list, the variable after the dot receives a list of
;; the arguments remaining after the named parameters have been bound.

((lambda args args) 1 2 3)                     ; => (1 2 3)
((lambda (x . rest) (list x rest)) 1 2 3)      ; => (1 (2 3))

;; apply calls a procedure with arguments taken from a list. Its final
;; argument must be a proper list. Any preceding arguments are supplied
;; individually before the elements of that list.

(apply + '(1 2 3 4))                           ; => 10
(apply + 1 2 '(3 4))                           ; => 10

;; A procedure retains the environment in effect when its lambda expression
;; was evaluated. Such a procedure is commonly called a closure.

(define (make-adder n)
  (lambda (x)
    (+ x n)))

(define add5 (make-adder 5))

(add5 10)                                      ; => 15

;; The procedure returned by make-adder retains the binding of n even
;; though the call to make-adder has returned.

;; Closures can also retain mutable state. Each call to make-counter creates
;; a new binding of n, so each resulting counter has independent state.

(define (make-counter)
  (let ([n 0])
    (lambda ()
      (set! n (+ n 1))
      n)))

(define counter-a (make-counter))
(define counter-b (make-counter))

(counter-a)                                    ; => 1
(counter-a)                                    ; => 2
(counter-b)                                    ; => 1


;;; 5. Conditionals
;;; ===============

;; An if expression has the form:
;;
;;   (if test consequent alternate)
;;
;; The test is evaluated first. Only one of the consequent and alternate
;; is then evaluated.

(if (> 3 2) 'yes 'no)                          ; => yes
(if (> 2 3) 'yes 'no)                          ; => no

;; In a conditional test, only #f counts as false. Every other value,
;; including 0 and the empty list, counts as true.

(if #f 'true 'false)                           ; => false
(if 0 'true 'false)                            ; => true
(if '() 'true 'false)                          ; => true

;; The alternate may be omitted. If the test is then false, the result is
;; unspecified. For side-effecting conditionals, when and unless are often
;; clearer than an if with no alternate.

;; cond evaluates tests in order and selects the first clause whose test
;; yields a true value. The expressions in that clause are evaluated, and
;; the values of its last expression are returned.
;;
;; not returns #t only when its argument is #f and returns #f otherwise.
;; real? reports whether its argument is a real number.

(define (classify-number x)
  (cond
    [(not (real? x)) 'not-a-real]
    [(> x 0) 'positive]
    [(< x 0) 'negative]
    [else 'zero]))

(classify-number -1)                           ; => negative
(classify-number 0)                            ; => zero

;; The optional else clause is selected if no preceding test is true.
;; Without an else clause, cond returns unspecified values when no test
;; succeeds.

;; case compares its key with literal data using eqv?. The data in each
;; clause are not expressions and are not evaluated.

(case 2
  [(1) 'a]
  [(2 3) 'b]
  [else 'other])                               ; => b

;; and and or evaluate their subexpressions from left to right and stop
;; as soon as the result is determined. This is called short-circuit
;; evaluation. They return the value of the relevant subexpression, not
;; necessarily #t or #f.

(and)                                          ; => #t
(and #t 2 'done)                               ; => done
(and #f (/ 1 0))                               ; => #f

(or)                                           ; => #f
(or #f 42 (/ 1 0))                             ; => 42

;; when evaluates its body only if its test is true; unless evaluates its
;; body only if its test is false. If the body is not selected, the result
;; is unspecified.

(let ([x 0])
  (when (< x 1)
    (set! x 10))
  x)                                           ; => 10

(let ([x 0])
  (unless (< x 1)
    (set! x 10))
  x)                                           ; => 0


;;; 6. Recursion and iteration
;;; ==========================

;; A recursive procedure calls itself, directly or indirectly. Every
;; recursive computation needs at least one base case that does not recur
;; and a way for recursive calls to approach that base case.

(define (factorial n)
  (if (= n 0)
      1
      (* n (factorial (- n 1)))))

(factorial 5)                                  ; => 120

;; A named let binds a local procedure that can be called recursively. Its
;; general form is:
;;
;;   (let name ([variable init] ...) body ...)
;;
;; The initial values are computed outside the new bindings. Calling name
;; within the body supplies new values for the variables and evaluates the
;; body again.

(let loop ([i 0]
           [s ""])
  (if (= i 4)
      s
      (loop (+ i 1) (string-append s "x"))))   ; => "xxxx"

;; A call in tail position is a call whose values are returned directly,
;; with no further computation waiting for it. Scheme implementations must
;; be properly tail-recursive, so an unbounded number of active tail calls
;; can run without growing the control stack.

(define (factorial-iterative n)
  (let loop ([n n]
             [acc 1])
    (if (= n 0)
        acc
        (loop (- n 1) (* acc n)))))

(factorial-iterative 5)                        ; => 120

;; The recursive call in factorial-iterative is in tail position. In the
;; first factorial definition, multiplication must wait for the recursive
;; call, so that call is not in tail position.

;; The do form provides another way to express iteration:
;;
;;   (do ([variable init step] ...)
;;       (test result ...)
;;     body ...)
;;
;; The variables are initialized, then the test is evaluated. If it is
;; false, the body and steps are evaluated and the process repeats. If it
;; is true, the result expressions are evaluated. Step updates occur in
;; parallel, as with let bindings.

(do ([i 0 (+ i 1)]
     [s "" (string-append s "x")])
    ([= i 4] s))                               ; => "xxxx"

;; The letrec form makes all of its variables visible in every initializer
;; as well as in the body. This permits local recursive and mutually
;; recursive procedures. The evaluation order of its initializers is
;; unspecified.

(letrec ([even? (lambda (n)
                  (if (= n 0)
                      #t
                      (odd? (- n 1))))]
         [odd? (lambda (n)
                 (if (= n 0)
                     #f
                     (even? (- n 1))))])
  (even? 10))                                  ; => #t

;; Initializers must not need the value of a letrec variable before that
;; variable has been initialized. Using lambda expressions, as above, is
;; the common case: their bodies are not evaluated until after initialization.
;;
;; letrec* has the same scope rules but evaluates and assigns its bindings
;; sequentially from left to right. A later initializer can therefore use
;; the value established by an earlier one.

(letrec* ([double (lambda (n) (* n 2))]
          [answer (double 21)])
  answer)                                      ; => 42

;; Internal definitions have letrec* semantics.


;;; 7. Symbols
;;; ==========

;; A symbol is a value with a name. Symbols are useful as labels, tags,
;; enumerated values, and representations of identifiers in source code.
;; Quote distinguishes a symbol from a variable reference with the same name.

(define some-number 3)

some-number                                    ; => 3
'some-number                                   ; => some-number

'symbol                                        ; => symbol
'hello-world                                   ; => hello-world
'foo?                                          ; => foo?

;; symbol? reports whether its argument is a symbol. A string with the same
;; printed name is not a symbol.

(symbol? 'foo)                                 ; => #t
(symbol? "foo")                                ; => #f

(symbol->string 'foo)                          ; => "foo"
(string->symbol "foo")                         ; => foo

;; Ordinary symbols are interned: two symbols with the same name are the
;; same object in the sense of eq?. Symbol names are case-sensitive by
;; default in Chez Scheme.

(eq? 'foo 'foo)                                ; => #t
(eq? 'foo 'Foo)                                ; => #f
(eq? 'foo (string->symbol "foo"))              ; => #t

;; Chez Scheme also supports uninterned symbols. The reader syntax #:foo
;; creates a fresh uninterned symbol each time it is read.

(symbol? '#:foo)                               ; => #t
(eq? '#:foo '#:foo)                            ; => #f
(symbol->string '#:foo)                        ; => "foo"

;; The Chez-specific gensym procedure is another way to create uninterned
;; symbols. It is especially useful when generating identifiers in macros.

(symbol? (gensym))                             ; => #t
(eq? (gensym) (gensym))                        ; => #f
(symbol->string (gensym "tmp"))                ; => "tmp"


;;; 8. Pairs and lists
;;; ==================

;; A pair is an object with two components, traditionally called its car
;; and cdr. cons constructs a pair; car and cdr select its components.

(cons 1 2)                                     ; => (1 . 2)
'(1 . 2)                                       ; => (1 . 2)

(car '(1 . 2))                                 ; => 1
(cdr '(1 . 2))                                 ; => 2

;; pair? recognizes pairs. The empty list is not a pair.

(pair? '(1 . 2))                               ; => #t
(pair? '())                                    ; => #f

;; A proper list is either the empty list or a pair whose cdr is a proper
;; list. Lists are therefore chains of pairs ending in '(). A chain ending
;; in any other object is an improper list and uses dotted notation.

(cons 1 '())                                   ; => (1)
(cons 1 '(2 3))                                ; => (1 2 3)
(cons 1 2)                                     ; => (1 . 2)

;; list? reports whether its argument is a proper list. A nonempty proper
;; list is also a pair, because its first pair is part of the list.

(list? '(1 2 3))                               ; => #t
(list? '(1 . 2))                               ; => #f
(pair? '(1 2 3))                               ; => #t

;; null? recognizes only the empty list, which has its own distinct type.

'()                                            ; => ()
(null? '())                                    ; => #t
(null? '(1))                                   ; => #f

;; list constructs a proper list containing its arguments. make-list
;; constructs a list of a given length. list-copy returns a fresh copy of
;; the pair structure of a proper list.

(list 1 2 3)                                   ; => (1 2 3)
(make-list 3 'x)                               ; => (x x x)
(list-copy '(1 2 3))                           ; => (1 2 3)

;; iota is a Chez extension that generates a list of consecutive integers.

(iota 4)                                       ; => (0 1 2 3)

;; car and cdr decompose lists. cadr is an abbreviation for
;; (car (cdr ...)); several similar compositions are predefined.

(car '(1 2 3))                                 ; => 1
(cdr '(1 2 3))                                 ; => (2 3)
(cadr '(1 2 3))                                ; => 2

(length '())                                   ; => 0
(length '(1 2 3))                              ; => 3
(list-ref '(1 2 3) 0)                          ; => 1
(list-tail '(1 2 3) 1)                         ; => (2 3)

;; Chez Scheme also provides list-head, which returns the first n elements,
;; and last-pair, which returns the final pair rather than the final element.

(list-head '(1 2 3) 2)                         ; => (1 2)
(last-pair '(1 2 3))                           ; => (3)

;; append concatenates lists. The final argument need not be a list; when
;; it is a list, the result is proper.

(append '(1 2) '(3 4))                         ; => (1 2 3 4)

;; Freshly constructed pairs are mutable. set-car! and set-cdr! replace
;; their components. Their results are unspecified, so the expressions
;; below return the modified pair separately.
;;
;; Do not mutate quoted constants such as '(1 2); use fresh objects instead.

(let ([p (list 1 2)])
  (set-car! p 3)
  p)                                           ; => (3 2)

(let ([p (list 1 2)])
  (set-cdr! p (list 3 4))
  p)                                           ; => (1 3 4)

;; Scheme provides several general equivalence predicates. eq? is the
;; finest-grained predicate and is commonly used for object identity and
;; symbols. eqv? additionally specifies value equivalence for numbers and
;; characters. equal? recursively compares pairs and vectors and compares
;; strings and bytevectors by contents.

(eqv? 2 2)                                     ; => #t
(eqv? 2 2.0)                                   ; => #f
(equal? '(1 (2)) '(1 (2)))                     ; => #t

;; memq, memv, and member search a list using eq?, eqv?, and equal?,
;; respectively. On success they return the tail beginning with the matching
;; element, not merely #t; on failure they return #f.

(memq 'b '(a b c))                             ; => (b c)
(memq 'z '(a b c))                             ; => #f
(memv 2 '(1 2 3))                              ; => (2 3)
(member '(2) '((1) (2) (3)))                   ; => ((2) (3))

;; An association list is a list of key-value pairs. assq, assv, and assoc
;; find the first entry whose car matches the key using their corresponding
;; equivalence predicate.

(assq 'b '((a 1) (b 2)))                       ; => (b 2)
(assv 2 '((1 a) (2 b)))                        ; => (2 b)
(assoc "foo" '(("xyz" 1) ("foo" 2)))           ; => ("foo" 2)

;; map applies a procedure to corresponding elements of one or more lists
;; and returns a list of the results.

(map (lambda (n) (* n 2)) '(1 2 3))            ; => (2 4 6)
(map + '(1 2) '(3 4))                          ; => (4 6)

;; for-each applies a procedure for its side effects and returns an
;; unspecified value. display writes a human-readable representation of its
;; argument to the current output port without adding a newline; it also
;; returns an unspecified value.

(for-each
  (lambda (x)
    (display x)
    (display " "))
  '(1 2 3))                                    ; prints: 1 2 3

;; filter returns a list containing only the elements for which the
;; predicate returns true, preserving their original order. odd? returns
;; #t for odd integers and #f for other integers.

(filter odd? '(1 2 3 4))                       ; => (1 3)

;; reverse returns a list containing the same elements in reverse order.

(reverse '(1 2 3))                             ; => (3 2 1)

;; fold-left combines list elements from left to right. Each procedure
;; application receives the current accumulator followed by the next list
;; element, and its result becomes the next accumulator. The call below is
;; equivalent to:
;;
;;   (+ (+ (+ (+ 0 1) 2) 3) 4)

(fold-left + 0 '(1 2 3 4))                     ; => 10

;; fold-right combines list elements from right to left. The initial value
;; is placed at the right-hand end, and each list element is combined with
;; the accumulated result to its right. The call below is equivalent to:
;;
;;   (cons 1 (cons 2 (cons 3 '())))

(fold-right cons '() '(1 2 3))                 ; => (1 2 3)


;;; 9. Characters
;;; =============

;; Characters represent Unicode scalar values. In addition to writing the
;; character itself, Chez Scheme recognizes names such as space, newline,
;; tab, and esc.

#\a                                            ; => #\a
#\λ                                            ; => #\λ
#\😀                                           ; => #\😀
#\space                                        ; => #\space
#\tab                                          ; => #\tab
#\esc                                          ; => #\esc

;; Chez Scheme also accepts a three-digit octal representation for
;; characters whose scalar values are less than 256.

#\044                                          ; => #\$

;; char? recognizes characters. char=? compares characters case-sensitively,
;; while char-ci=? ignores case.

(char? #\a)                                    ; => #t
(char=? #\a #\a)                               ; => #t
(char-ci=? #\a #\A)                            ; => #t

;; char->integer returns the Unicode scalar value, and integer->char
;; performs the inverse conversion.

(char->integer #\A)                            ; => 65
(char->integer #\😀)                           ; => 128512
(integer->char 65)                             ; => #\A
(integer->char 128512)                         ; => #\😀


;;; 10. Strings
;;; ===========

;; Strings are fixed-length sequences of characters. Literal strings are
;; constants and should not be modified. Constructors such as string,
;; make-string, and string-copy return fresh mutable strings.

"abc"                                          ; => "abc"
"A😀B"                                         ; => "A😀B"

;; string constructs a string from characters. make-string constructs a
;; string of a given length, optionally with a fill character. string-copy
;; returns a fresh mutable copy.

(string #\A #\😀 #\C)                          ; => "A😀C"
(make-string 3 #\😀)                           ; => "😀😀😀"
(string-copy "A😀C")                           ; => "A😀C"

(let ([s (string-copy "ABC")])
  (string-set! s 1 #\😀)
  s)                                           ; => "A😀C"

;; string? recognizes strings. String indices are zero-based character
;; indices, not byte offsets, and string-length counts characters rather
;; than encoded bytes.

(string? "A😀B")                               ; => #t
(string-length "A😀C")                         ; => 3
(string-ref "A😀C" 1)                          ; => #\😀
(substring "A😀C" 0 2)                         ; => "A😀"
(string-append "A😀C" "C😀A")                  ; => "A😀CC😀A"
(string->list "A😀C")                          ; => (#\A #\😀 #\C)

;; Conversions are provided between strings and several other types.

(string->number "99")                          ; => 99
(string->number "aa")                          ; => #f
(number->string 99)                            ; => "99"
(string->symbol "abc")                         ; => abc
(symbol->string 'abc)                          ; => "abc"

;; string-for-each applies a procedure to each character from left to
;; right for its side effects.

(string-for-each
  (lambda (ch)
    (display ch)
    (display " "))
  "cat")                                       ; prints: c a t


;;; 11. Boxes
;;; =========

;; A box is a cell that contains a single value. Boxes provide a simple way
;; to share mutable state and are a Chez Scheme extension. box creates a
;; fresh mutable box, and the printer uses #& notation for boxes.

(box 3)                                        ; => #&3
(box 'a)                                       ; => #&a

;; box? recognizes boxes, and unbox returns the value stored in a box.

(box? (box 3))                                 ; => #t
(box? 3)                                       ; => #f
(unbox (box 'a))                               ; => a

;; Every call to box creates a fresh cell, even when the contents are equal.

(eq? (box 3) (box 3))                          ; => #f

;; set-box! replaces the contents of a mutable box and returns an
;; unspecified value.

(let ([b (box 3)])
  (set-box! b (+ (unbox b) 1))
  (unbox b))                                   ; => 4

;; Binding a box to another name does not copy the cell. A change made
;; through one name is therefore visible through every name for that box.

(let* ([b (box 3)]
       [alias b])
  (set-box! alias 4)
  (unbox b))                                   ; => 4

;; box-immutable creates a box whose contents cannot be replaced.
;; mutable-box? and immutable-box? distinguish the two kinds of boxes.
;; unbox can be used with either kind.

(mutable-box? (box 3))                         ; => #t
(immutable-box? (box-immutable 3))             ; => #t
(unbox (box-immutable 3))                      ; => 3


;;; 12. Vectors
;;; ===========

;; Vectors are fixed-length sequences of arbitrary objects. Unlike lists,
;; vectors provide constant-time access by integer index. Freshly created
;; vectors are mutable.

;; A vector literal is quoted when used as an expression. Like other quoted
;; constants, it should not be modified.

'#()                                           ; => #()
'#(1 2 3)                                      ; => #(1 2 3)

;; vector constructs a vector from its elements. make-vector constructs a
;; vector of a given length, optionally with a fill value. vector-copy
;; returns a fresh copy.

(vector 1 2 3)                                 ; => #(1 2 3)
(make-vector 3 'x)                             ; => #(x x x)
(vector-copy '#(1 2 3))                        ; => #(1 2 3)

;; vector? recognizes vectors. vector-length returns the number of elements,
;; and vector-ref selects an element by its zero-based index.

(vector? '#(1))                                ; => #t
(vector-length '#(a b c))                      ; => 3
(vector-ref '#(a b c) 1)                       ; => b

;; vector-set! replaces one element, and vector-fill! replaces every
;; element. Both return unspecified values.

(let ([v (vector 1 1 1)])
  (vector-set! v 0 9)
  v)                                           ; => #(9 1 1)

(let ([v (vector 1 1 1)])
  (vector-fill! v 9)
  v)                                           ; => #(9 9 9)

(vector->list '#(1 2 3))                       ; => (1 2 3)
(list->vector '(1 2 3))                        ; => #(1 2 3)

;; vector-map returns a fresh vector containing procedure results.
;; vector-for-each applies a procedure for its side effects.

(vector-map
  (lambda (n) (* n 2))
  '#(1 2 3))                                   ; => #(2 4 6)

(vector-for-each
  (lambda (x)
    (display x)
    (display " "))
  '#(1 2 3))                                   ; prints: 1 2 3


;;; 13. Bytevectors
;;; ===============

;; Bytevectors are fixed-length sequences of 8-bit bytes. They are useful
;; for binary data. The #vu8(...) notation displays unsigned byte values.

#vu8()                                         ; => #vu8()
#vu8(1 2 3)                                    ; => #vu8(1 2 3)

;; The Chez-specific bytevector constructor accepts values from -128
;; through 255 and stores their two's-complement byte representations.
;; make-bytevector takes a length and an optional fill byte.

(bytevector 1 2 3)                             ; => #vu8(1 2 3)
(bytevector -1)                                ; => #vu8(255)
(make-bytevector 3 255)                        ; => #vu8(255 255 255)
(bytevector-copy #vu8(1 2 3))                  ; => #vu8(1 2 3)

(bytevector-length #vu8(1 2 3))                ; => 3

;; Unsigned access interprets a byte as a value from 0 through 255.
;; Signed access interprets the same bits as a value from -128 through 127.

(bytevector-u8-ref #vu8(0 255) 1)              ; => 255
(bytevector-s8-ref #vu8(0 255) 1)              ; => -1

(let ([bv (bytevector 0 0 0)])
  (bytevector-u8-set! bv 1 255)
  bv)                                          ; => #vu8(0 255 0)

(let ([bv (bytevector 0 0 0)])
  (bytevector-s8-set! bv 1 -1)
  bv)                                          ; => #vu8(0 255 0)

(bytevector->u8-list #vu8(0 255 0))            ; => (0 255 0)
(bytevector->s8-list #vu8(0 255 0))            ; => (0 -1 0)

;; Operations are also provided for multi-byte integers. The index is a
;; byte offset, and the endianness specifies whether the most significant
;; byte comes first (big) or last (little).

(bytevector-u16-ref #vu8(0 1) 0 'big)          ; => 1
(bytevector-u16-ref #vu8(0 1) 0 'little)       ; => 256

(let ([bv (bytevector 0 0)])
  (bytevector-u16-set! bv 0 256 'little)
  bv)                                          ; => #vu8(0 1)

(let ([bv (bytevector 0 0)])
  (bytevector-u16-set! bv 0 256 'big)
  bv)                                          ; => #vu8(1 0)


;;; 14. Hashtables
;;; ==============

;; A hashtable is a mutable mapping from keys to values. Its equivalence
;; predicate determines which keys are considered the same, and its hash
;; function must be consistent with that predicate.
;;
;; make-eq-hashtable and make-eqv-hashtable provide common cases based on
;; eq? and eqv?. make-hashtable accepts an explicit hash function and
;; equivalence predicate.

(define ht-eq (make-eq-hashtable))
(define ht-eqv (make-eqv-hashtable))

;; equal-hash and equal? allow lists and other structured objects to be
;; used as keys by contents rather than by identity.

(define ht (make-hashtable equal-hash equal?))

(hashtable-set! ht '(x x) 99)

;; hashtable-ref returns the value associated with a key. Its third
;; argument is returned when no association exists.

(hashtable-ref ht '(x x) -1)                   ; => 99

;; hashtable-update! applies a procedure to the current value, or to the
;; supplied default if the key is absent, and stores the result.

(hashtable-update! ht '(x x) (lambda (n) (+ n 1)) 0)
(hashtable-ref ht '(x x) -1)                   ; => 100

(hashtable-delete! ht '(x x))
(hashtable-ref ht '(x x) -1)                   ; => -1

(hashtable-update! ht '(x x) (lambda (n) (+ n 1)) 0)
(hashtable-ref ht '(x x) -1)                   ; => 1

(hashtable-size ht)                            ; => 1

;; hashtable-keys and hashtable-values return vectors. The order of entries
;; is unspecified.

(hashtable-keys ht)                            ; => #((x x))
(hashtable-values ht)                          ; => #(1)

;; hashtable-entries returns two values: a vector of keys and a vector of
;; corresponding values. let-values binds the results of a multiple-value
;; expression in its body.

(let-values ([(ks vs) (hashtable-entries ht)])
  (list ks vs))                                ; => (#((x x)) #(1))


;;; 15. Records
;;; ===========

;; A record type describes a fixed collection of named fields. A record is
;; an instance of a record type. Records are useful when the components of
;; a value should have names rather than being selected by position.
;;
;; The simplified define-record-type form used below has the shape:
;;
;;   (define-record-type (type-name constructor-name predicate-name)
;;     (fields field-spec ...))
;;
;; It binds a constructor and a predicate for the record type, together
;; with an accessor for each field. The constructor accepts one argument
;; for each field in the order the fields are declared.

(define-record-type (point make-point point?)
  (fields (immutable x point-x)
          (immutable y point-y)))

;; An immutable field receives its value when the record is constructed
;; and cannot subsequently be changed.

(define p (make-point 1 2))

(point? p)                                     ; => #t
(point? '(1 2))                                ; => #f
(point-x p)                                    ; => 1
(point-y p)                                    ; => 2

;; The predicate defined with the record type recognizes instances of that
;; type. The general record? predicate recognizes records of any type.

(record? p)                                    ; => #t
(record? 3)                                    ; => #f

;; A mutable field names both an accessor and a setter. The setter replaces
;; the value stored in that field and returns an unspecified value. Fields
;; without a setter retain their construction-time values.

(define-record-type (account make-account account?)
  (fields (immutable owner account-owner)
          (mutable balance account-balance set-account-balance!)))

(define demo-account (make-account 'ada 100))

(account-owner demo-account)                   ; => ada
(account-balance demo-account)                 ; => 100

(set-account-balance! demo-account
                      (+ (account-balance demo-account) 25))

(account-balance demo-account)                 ; => 125

;; record-rtd returns the record-type descriptor for a record. Descriptors
;; support introspection, including retrieving the type name and a vector
;; containing the field names in declaration order.

(record-type-name (record-rtd p))              ; => point
(record-type-field-names (record-rtd p))       ; => #(x y)


;;; 16. Exceptions and conditions
;;; =============================

;; An exception interrupts normal evaluation and transfers control to an
;; exception handler. Exceptions may be raised by primitive operations or
;; explicitly by a program. A condition is an object that describes an
;; exceptional situation, although raise permits any Scheme object to be
;; raised.
;;
;; guard establishes an exception handler for its body:
;;
;;   (guard (exception-variable clause ...) body ...)
;;
;; If the body returns normally, guard returns its values. If an exception
;; is raised, the variable is bound to the raised object and the clauses
;; are tested in order, much like cond clauses. The values of the selected
;; clause become the values of the guard expression. If no clause matches,
;; the exception is re-raised to an enclosing handler.

(guard (ex
        [(eq? ex 'boom) 'caught]
        [else 'something-else])
  (raise 'boom))                               ; => caught

;; When no exception is raised, the handler clauses are not used.

(guard (ex
        [else 'not-raised])
  (+ 1 2))                                     ; => 3

;; The error procedure raises a non-continuable exception described by an
;; error condition. Its arguments identify the source of the error, supply
;; a message, and optionally provide irritants related to the failure.

(guard (ex
        [(error? ex)
         (list (condition-who ex)
               (condition-message ex)
               (condition-irritants ex))])
  (error 'example "invalid value" 42))
;; => (example "invalid value" (42))

;; error? is a condition predicate. condition-who, condition-message, and
;; condition-irritants retrieve the corresponding components. The irritants
;; are returned as a list.

;; assertion-violation is similar to error, but reports a violation of a
;; procedure's requirements. Many primitive operations raise assertion
;; violations for invalid arguments.

(guard (ex
        [(assertion-violation? ex) 'assertion])
  (assertion-violation 'example "expected a number" 'x))
;; => assertion

(guard (ex
        [(assertion-violation? ex) 'assertion])
  (car '()))                                   ; => assertion

;; Conditions can have several components, so more than one condition
;; predicate may be true of the same object. make-error constructs a simple
;; error condition; condition combines condition objects into a compound
;; condition.

(define demo-condition
  (condition
    (make-error)
    (make-message-condition "bad value")
    (make-irritants-condition '(42))))

(condition? demo-condition)                    ; => #t
(error? demo-condition)                        ; => #t
(message-condition? demo-condition)            ; => #t
(condition-message demo-condition)             ; => "bad value"
(condition-irritants demo-condition)           ; => (42)
(warning? demo-condition)                      ; => #f

;; A condition constructed in this way can be raised and handled like the
;; conditions created by error or by primitive operations.

(guard (ex
        [(error? ex) (condition-message ex)])
  (raise demo-condition))                      ; => "bad value"


;;; Further reading
;;; ===============
;;;
;;; R. Kent Dybvig, The Scheme Programming Language, Fourth Edition:
;;;   https://www.scheme.com/tspl4/
;;;
;;; Chez Scheme Version 10 User's Guide:
;;;   https://cisco.github.io/ChezScheme/csug/
;;;
;;; Revised^6 Report on the Algorithmic Language Scheme:
;;;   https://www.r6rs.org/
