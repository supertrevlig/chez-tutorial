;;
;; Scheme
;;

;; Literals

#t					; => #t
#f					; => #f 

5					; => 5
5.0					; => 5.0
3/5					; => 3/5
3+5i					; => 3+5i

"abc"					; => "abc"

'foo					; => foo

'#:bar					; uninterned

;; Quote

'(+ 1 2)				; => (+ 1 2)

(quote (+ 1 2))				; => (+ 1 2)

;; Expressions

(+ 1 2)					; => 3

;; Top-level bind

(define x 1)
(define y 2)

(+ x y)					; => 3

;; Local bind

(let ([a 1]
      [b 2])
  (+ a b))				; => 3

;; Local bind, earlier binds are visible in later initializers (the -* part)

(let* ([x 1]
       [y (+ x 1)])			; <- x is visible
  y)					; => 2

;; Local bind using define

(let ()
  (define x 1)				; x is local
  x)					; => 1

;; Set!

(define v 10)
(set! v 11)

v					; => 11

;; Conditionals

(if (> 2 1) "a" "b")			; => "a"

(and #f 1)				; => #f
(and #t 2)				; => 2

(or 3 #t)				; => 3
(or #f 4)				; => 4

(case 2
  [(1) 'a]
  [(2 3) 'b]
  [else 'other])			; => b

(let ([x -1])
  (cond
    [(not (real? x)) ('not-a-real)]
    [(> x 0) 'positive]
    [(< x 0) 'negative]
    [else 'zero]))			; => negative

;; Define a function

(define (f x)
  (* x 2))

(f 7)					; => 14

;; Same as above

(define f (lambda (x) (* x 2)))

(f 7)					; => 14

;; Functions are first-class values

(define (g f x)
  (+ 1/2 (f x)))

(g f 7)					; => 4

;; Lambdas closes over the lexical environment

(define val 1)

(define (inc) 
  (set! val (+ val 1))
  val)

(inc)					; => 2
val					; => 2


(define make-inc
  (lambda ()
    (let ([v 0])
      (lambda ()
	(set! v (+ v 1))
	v))))

(define inc-2 (make-inc))

(inc-2)					; => 1
(inc-2)					; => 2


;; Loops & Recursion

;; Do 

(let ([s ""])
  (do ([i 0 (+ i 1)])
      ([= i 4])
    (set! s (string-append s "x")))
  s)					; => "xxxx"

;; Named let

(let ([s ""])
  (let loop ([i 0])
    (when (< i 4)
      (set! s (string-append s "x"))
      (loop (+ i 1))))
  s)					; => "xxxx"

;; Plain recursion

(define (count-down n)
  (unless (= n 0)
    (display n)
    (count-down (- n 1))))

(count-down 5)				; prints: 54321

;; (letrec* ...)
;;
;; Local bindings are in scope in every initializer and the body (-rec)
;;
;; Order of initialization is left-to-right (-*).
;;

(letrec* ([x 10]
          [f (lambda (n)
               (if (= n 0)
                   x			; <- x is visible
                   (f (- n 1))))])	; <- f is visible
  (f 3))				; => 10


;; (letrec ...)
;;
;; Local bindings are in scope in every initializer and in the body (-rec).
;;
;; Order of initialization is undefined (no -*).
;;

(letrec ([even? (lambda (n)
		  (if (= n 0)
		    #t
		    (odd? (- n 1))))]	; <- odd? is visible
         [odd?  (lambda (n)
		  (if (= n 0)
		    #f
		    (even? (- n 1))))])	; <- even? is visible
  (even? 10))				; => #t


;; Symbols

'foo 					; => foo
(quote foo) 				; => foo

(define x 3)
x 					; => 3
'x					; => x

'symbol
'hello-world
'foo?

(symbol? 'foo) 				; => #t
(symbol? "foo")				; => #f

(symbol->string 'foo) 			; => "foo"
(string->symbol "foo") 			; => foo

(eq? 'foo 'foo) 			; => #t
(eq? 'foo 'Foo) 			; => #f

(eq? 'foo (string->symbol "foo")) 	; => #t

;; Uninterned symbols

(symbol? '#:foo) 			; => #t
(eq? '#:foo '#:foo)			; => #f

(symbol->string '#:foo) 		; => "foo"

;; Gensym

(symbol? (gensym)) 			; => #t
(eq? (gensym) (gensym)) 		; => #f
(symbol->string (gensym "tmp")) 	; => "tmp"

;; Pairs

(cons 1 2) 				; => (1 . 2)
'(1 . 2)				; => (1 . 2)

(pair? '()) 				; => #f
(pair? '(1 . 2)) 			; => #t
(pair? '(1 2)) 				; => #t

(car '(1 . 2)) 				; => 1
(cdr '(1 . 2)) 				; => 2

;; Lists

'()					; => ()

(null? '()) 				; => #t
(null? '(1))				; => #f

(cons 1 '()) 				; => (1)
(cons 1 '(2 3)) 			; => (1 2 3)
(list 1 2 3)				; => (1 2 3)
'(1 2 3)				; => (1 2 3)

(list? '(1 . 2))			; => #f

(list? '()) 				; => #t
(list? '(1 2 3)) 			; => #t

(length '()) 				; => 0
(length '(1 2 3)) 			; => 3

(car '(1 2 3))				; => 1
(cdr '(1 2 3))				; => (2 3)

(cadr '(1 2 3))				; => 2

(list-ref '(1 2 3) 0)			; => 1

(list-tail '(1 2 3) 1) 			; => (2 3)

(append '(1 2) '(3 4)) 			; => (1 2 3 4)

(reverse '(1 2 3))			; => (3 2 1)


