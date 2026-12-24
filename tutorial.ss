;; --------------------------------------------------------------------+
;; LITERALS                                                     
;;                                                                     
;; Literals evaluate to themselves.                                   
;; --------------------------------------------------------------------+

#t                                             ;  #t
#f                                             ;  #f 
5                                              ;  5
5.0                                            ;  5.0
3/5                                            ;  3/5
3+5i                                           ;  3+5i
"abc"                                          ;  "abc"
'foo                                           ;  foo

; etc ...

;; --------------------------------------------------------------------+
;; QUOTE                                                        
;;                                                                     
;; Forms in a (quote ...) are not evaluated.                              
;; --------------------------------------------------------------------+

(quote (+ 1 2))                                ;  (+ 1 2)
'(+ 1 2)                                       ;  (+ 1 2)


;; --------------------------------------------------------------------+
;; EXPRESSIONS                                                  
;; --------------------------------------------------------------------+

(+ 1 2)                                        ;  3


;; --------------------------------------------------------------------+
;; DEFINE
;;                                                                     
;; Top-level definitions bind names visible to later expressions.     
;; --------------------------------------------------------------------+

(define x 1)
(define y 2)

(+ x y)                                        ;  3


;; --------------------------------------------------------------------+
;; LET
;;                                                                     
;; (let ...) introduces local bindings visible only in its body.            
;; --------------------------------------------------------------------+

(let ([a 1]
      [b 2])
  (+ a b))                                     ; => 3


;; --------------------------------------------------------------------+
;; LET*
;;                                                                     
;; (let* ...) binds sequentially; earlier bindings are visible later.       
;; --------------------------------------------------------------------+

(let* ([x 1]
       [y (+ x 1)])                            ; <- x is visible
  y)                                           ; => 2


;; --------------------------------------------------------------------+
;; INTERNAL DEFINITIONS                                         
;;                                                                     
;; (define ...) in a body creates local bindings.
;; --------------------------------------------------------------------+

(let ()
  (define x 1)                                 ; <- x is local to (let ...)
  x)                                           ; => 1


;; --------------------------------------------------------------------+
;; SET!
;;                                                                     
;; (set! ...) assigns a new value to an existing binding.
;; --------------------------------------------------------------------+

(define v 10)
(set! v 11)

v                                              ;  11


;; --------------------------------------------------------------------+
;; CONDITIONALS
;;                                                                     
;; Conditional forms choose expressions based on test results.
;; --------------------------------------------------------------------+

(if (> 2 1) "a" "b")                           ;  "a"

(and #f 1)                                     ;  #f
(and #t 2)                                     ;  2

(or 3 #t)                                      ;  3
(or #f 4)                                      ;  4

(case 2
  [(1) 'a]
  [(2 3) 'b]
  [else 'other])                               ;  b

(let ([x -1])
  (cond
    [(not (real? x)) ('not-a-real)]
    [(> x 0) 'positive]
    [(< x 0) 'negative]
    [else 'zero]))                             ; => negative


;; --------------------------------------------------------------------+
;; FUNCTION DEFINITIONS
;;                                                                     
;; (define (f args ...) body ...) defines a procedure (lambda shorthand).
;; --------------------------------------------------------------------+

(define (f x)
  (* x 2))

(f 7)                                          ;  14

;; Same as above

(define f (lambda (x) (* x 2)))

(f 7)                                          ;  14

;; --------------------------------------------------------------------+
;; FIRST-CLASS PROCEDURES
;;                                                                     
;; Procedures are values; they can be passed as arguments and returned.
;; --------------------------------------------------------------------+

(define (g f x)
  (+ 1/2 (f x)))

(g f 7)                                        ;  4

;; --------------------------------------------------------------------+
;; CLOSURES
;;                                                                     
;; Lambdas close over their lexical environment, capturing bindings.
;; --------------------------------------------------------------------+

(define val 1)

(define (inc) 
  (set! val (+ val 1))
  val)

(inc)                                          ;  2
val                                            ;  2


(define make-inc
  (lambda ()
    (let ([v 0])
      (lambda ()
        (set! v (+ v 1))
        v))))

(define inc-2 (make-inc))

(inc-2)                                        ;  1
(inc-2)                                        ;  2


;; --------------------------------------------------------------------+
;; LOOPS AND RECURSION
;;                                                                     
;; Iteration uses do, named let, recursion, and iteration procedures.
;; --------------------------------------------------------------------+

;; Do 

(let ([s ""])
  (do ([i 0 (+ i 1)])
      ([= i 4])
    (set! s (string-append s "x")))
  s)                                           ; => "xxxx"

;; Named let

(let ([s ""])
  (let loop ([i 0])
    (when (< i 4)
      (set! s (string-append s "x"))
      (loop (+ i 1))))
  s)                                           ; => "xxxx"

;; Plain recursion

(define (count-down n)
  (unless (= n 0)
    (display n)
    (count-down (- n 1))))

(count-down 5)                                 ;  Prints: 54321

;; (letrec* ...)
;;
;; Local bindings are in scope in every initializer and the body (-rec)
;;
;; Order of initialization is left-to-right (-*).
;;

(letrec* ([x 10]
          [f (lambda (n)
               (if (= n 0)
                   x                           ; <- x is visible
                   (f (- n 1))))])             ; <- f is visible
  (f 3))                                       ; => 10


;; (letrec ...)
;;
;; Local bindings are in scope in every initializer and in the body (-rec).
;;
;; Order of initialization is undefined (no -*).
;;

(letrec ([even? (lambda (n)
                  (if (= n 0)
                    #t
                    (odd? (- n 1))))]          ; <- odd? is visible
         [odd?  (lambda (n)
                  (if (= n 0)
                    #f
                    (even? (- n 1))))])        ; <- even? is visible
  (even? 10))                                  ; => #t


;; --------------------------------------------------------------------+
;; SYMBOLS
;;                                                                     
;; Symbols are interned names, usually written with quote.
;; --------------------------------------------------------------------+

'foo                                           ;  foo
(quote foo)                                    ;  foo

(define x 3)
x                                              ;  3
'x                                             ;  x

'symbol
'hello-world
'foo?

(symbol? 'foo)                                 ;  #t
(symbol? "foo")                                ;  #f

(symbol->string 'foo)                          ;  "foo"
(string->symbol "foo")                         ;  foo

(eq? 'foo 'foo)                                ;  #t
(eq? 'foo 'Foo)                                ;  #f

(eq? 'foo (string->symbol "foo"))              ;  #t

;; Uninterned symbols

(symbol? '#:foo)                               ;  #t
(eq? '#:foo '#:foo)                            ;  #f

(symbol->string '#:foo)                        ;  "foo"

;; Gensym

(symbol? (gensym))                             ;  #t
(eq? (gensym) (gensym))                        ;  #f
(symbol->string (gensym "tmp"))                ;  "tmp"

;; --------------------------------------------------------------------+
;; PAIRS
;;                                                                     
;; Pairs combine two values; cons builds them, car/cdr select.
;; --------------------------------------------------------------------+

(cons 1 2)                                     ;  (1 . 2)
'(1 . 2)                                       ;  (1 . 2)

(pair? '())                                    ;  #f
(pair? '(1 . 2))                               ;  #t
(pair? '(1 2))                                 ;  #t

(car '(1 . 2))                                 ;  1
(cdr '(1 . 2))                                 ;  2

;; --------------------------------------------------------------------+
;; LISTS
;;                                                                     
;; Lists are chains of pairs ending in the empty list '().
;; --------------------------------------------------------------------+

'()                                            ;  ()

(null? '())                                    ;  #t
(null? '(1))                                   ;  #f

(cons 1 '())                                   ;  (1)
(cons 1 '(2))                                  ;  (1 2)
(list 1 2 3)                                   ;  (1 2 3)
'(1 2 3 4)                                     ;  (1 2 3 4)

(make-list 3 'x)                               ;  (x x x)
(iota 4)                                       ;  (0 1 2 3)
(list-copy '(1 2 3))                           ;  (1 2 3)

(list? '(1 . 2))                               ;  #f

(list? '())                                    ;  #t
(list? '(1 2 3))                               ;  #t

(length '())                                   ;  0
(length '(1 2 3))                              ;  3

(let ([p (list 1 2)])
  (set-car! p 3)
  p)                                           ; => (3 2)

(let ([p (list 1 2)])
  (set-cdr! p '(3 4))
  p)                                           ; => (1 3 4)

(car '(1 2 3))                                 ;  1
(cdr '(1 2 3))                                 ;  (2 3)

(cadr '(1 2 3))                                ;  2

(list-ref '(1 2 3) 0)                          ;  1

(list-head '(1 2 3) 2)                         ;  (1 2)
(list-tail '(1 2 3) 1)                         ;  (2 3)

(last-pair '(1 2 3))                           ;  (3)

(append '(1 2) '(3 4))                         ;  (1 2 3 4)

; eq? ,symbols and identity
(memq 'b '(a b c))                             ;  (b c) 
(memq 'z '(a b c))                             ;  #f

; eqv?, numbers and characters
(memv 2 '(1 2 3))                              ;  (2 3)

; equal?, the rest
(member '(2) '((1) (2) (3)))                   ;  ((2) (3))

;; Association lists

(assq 'b '((a 1) (b 2)))                       ;  (b 2)

(assv 2 '((1 a) (2 b)))                        ;  (2 b)

(assoc "foo" '(("xyz" 1) ("foo" 2)))           ;  ("foo" 2)

;; 

(map (lambda (n) (* n 2)) '(1 2 3))            ;  (2 4 6)

(map + '(1 2) '(3 4))                          ;  (4 6)

(filter odd? '(1 2 3 4))                       ;  (1 3)

(reverse '(1 2 3))                             ;  (3 2 1)

(for-each 
  (lambda (x) (format #t "~a " x)) 
  '(1 2 3))                                    ;  Prints: 1 2 3

(fold-left + 0 '(1 2 3 4))                     ;  10

(fold-right cons '() '(1 2 3))                 ;  (1 2 3)


;; --------------------------------------------------------------------+
;; CHARACTERS
;;                                                                     
;; Characters are Unicode scalar values, written with #\ notation.
;; --------------------------------------------------------------------+

#\a
#\λ 
#\😀
#\space
#\tab
#\esc
#\044                                          ;  #\$

(char? #\a)                                    ;  #t

(char=? #\a #\a)                               ;  #t
(char-ci=? #\a #\A)                            ;  #t

(char->integer #\A)                            ;  65
(char->integer #\😀)                           ;  128512

(integer->char 65)                             ;  #\A
(integer->char 128512)                         ;  #\😀

;; --------------------------------------------------------------------+
;; STRINGS
;;                                                                     
;; Strings are mutable sequences of characters.
;; --------------------------------------------------------------------+

"abc"
"A😀B"

(string #\A #\😀 #\C)                          ;  "A😀C"

(make-string 3 #\😀)                           ;  "😀😀😀"

(string-copy "A😀C")                           ;  "A😀C"

(let ([s "ABC"])
  (string-set! s 1 #\😀)
  s)                                           ;  => "A😀C"

(string? "A😀B")                               ;  #t

(string-ref "A😀C" 1)                          ;  #\😀

(substring "A😀C" 0 2)                         ;  "A😀"

(string-length "A😀C")                         ;  3

(string-append "A😀C" "C😀A")                  ;  "A😀CC😀A"

(string->list "A😀C")                          ;  (#\A #\😀 #\C)

(string->number "99")                          ;  99

(string->number "aa")                          ;  #f

(number->string 99)                            ;  "99"

(string->symbol "abc")                         ;  abc

(symbol->string 'abc)                          ;  "abc"

(string-for-each
  (lambda (ch)
    (format #t "~a " ch))
  "cat")                                       ;  Prints: c a t

;; --------------------------------------------------------------------+
;; VECTORS
;;                                                                     
;; Vectors are fixed-length mutable arrays of heterogeneous values.
;; --------------------------------------------------------------------+

'#()                                           ;  #()
'#(1 2 3)                                      ;  #(1 2 3)
 
(make-vector 3 'x)                             ;  #(x x x)

(vector 1 2 3)                                 ;  #(1 2 3)

(vector-copy '#(1 2 3))                        ;  #(1 2 3)

(vector? '#(1))                                ;  #t

(vector-ref '#(a b c) 1)                       ;  b

(let ([v (vector 1 1 1)])
  (vector-set! v 0 9)           
  v)                                           ;  => #(9 1 1)

(let ([v (vector 1 1 1)])
  (vector-fill! v 9)            
  v)                                           ;  => #(9 9 9)

(vector->list '#(1 2 3))                       ;  (1 2 3)

(list->vector '(1 2 3))                        ;  #(1 2 3)

(vector-map 
  (lambda (n) (* n 2)) 
  '#(1 2 3))                                   ;  => #(2 4 6)

(vector-for-each
  (lambda (x) (format #t "~a " x))
  '#(1 2 3))                                   ;  Prints: 1 2 3


;; --------------------------------------------------------------------+
;; BYTEVECTORS
;;                                                                     
;; Bytevectors are mutable arrays of 8-bit bytes.
;; --------------------------------------------------------------------+


#vu8()                                         ;  #vu8()

#vu8(1 2 3)                                    ;  #vu8(1 2 3)

(bytevector 1 2 3)                             ;  #vu8(1 2 3)

(bytevector -1)                                ;  #vu8(255)

(make-bytevector 3 255)                        ;  #vu8(255 255 255)

(bytevector-copy #vu8(1 2 3))                  ;  #vu8(1 2 3)

(bytevector-length #vu8(1 2 3))                ;  3

(bytevector-u8-ref #vu8(0 255) 1)              ;  255

(bytevector-s8-ref #vu8(0 255) 1)              ;  -1

(bytevector -1)                                ;  #vu8(255)

(let ([bv (bytevector 0 0 0)])
  (bytevector-u8-set! bv 1 255)
  bv)                                          ; => #vu8(0 255 0)

(let ([bv (bytevector 0 0 0)])
  (bytevector-s8-set! bv 1 -1)
  bv)                                          ; => #vu8(0 255 0)


(bytevector->u8-list #vu8(0 255 0))            ;  (0 255 0)

(bytevector->s8-list #vu8(0 255 0))            ;  (0 -1 0)

;; Multi-byte

(bytevector-u16-ref #vu8(0 1) 0 'big)          ; 1

(bytevector-u16-ref #vu8(0 1) 0 'little)       ; 256

(let ([bv (bytevector 0 0)])
  (bytevector-u16-set! bv 0 256 'little)
  bv)                                          ; => #vu8(0 1)

(let ([bv (bytevector 0 0)])
  (bytevector-u16-set! bv 0 256 'big)
  bv)                                          ; => #vu8(1 0)


;; --------------------------------------------------------------------+
;; HASHTABLES
;;                                                                     
;; Hashtables map keys to values using hashing and an equality check.
;; --------------------------------------------------------------------+

(define ht-eq (make-eq-hashtable))

(define ht-eqv (make-eqv-hashtable))

(define ht (make-hashtable equal-hash equal?))

(hashtable-set! ht '(1 1) 99)

(hashtable-ref ht '(1 1) -1)                   ;  99

(hashtable-update! ht '(1 1) (lambda (n) (+ n 1)) 0)

(hashtable-ref ht '(1 1) -1)                   ;  100

(hashtable-delete! ht '(1 1))

(hashtable-ref ht '(1 1) -1)                   ;  -1

(hashtable-update! ht '(1 1) (lambda (n) (+ n 1)) 0)

(hashtable-ref ht '(1 1) -1)                   ;  1

(hashtable-size ht)                            ;  1

(hashtable-keys ht)                            ; #((1 1))

(hashtable-values ht)                          ; #(1)

(let-values ([(ks vs) (hashtable-entries ht)]) ; #((1 1))
  ks)

(let-values ([(ks vs) (hashtable-entries ht)]) ; #(1)
  vs)
