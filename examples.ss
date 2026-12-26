
; ----------------------------------------------------------
; - Literals                                               -
; ----------------------------------------------------------

#t                                             ; => #t
42                                             ; => 42
#\😀                                           ; => #\😀
"hi"                                           ; => "hi"


; ----------------------------------------------------------
; - Calls                                                  -
; ----------------------------------------------------------

(+ 1 2)                                        ; => 3


; ----------------------------------------------------------
; - Quotes                                                 -
; ----------------------------------------------------------

'(+ 1 2)                                       ; => (+ 1 2)

(quote (+ 1 2))                                ; => (+ 1 2)

`(a ,(+ 1 1))                                  ; => (a 2)

`(a ,@(list 1 2))                              ; => (a 1 2)


; ----------------------------------------------------------
; - Define                                                 -
; ----------------------------------------------------------

(define x 1)                                   ; x <- 1
x                                              ; => 1


; ----------------------------------------------------------
; - Set!                                                   -
; ----------------------------------------------------------

(set! x 2)                                     ; x <- 2
x                                              ; => 2


; ----------------------------------------------------------
; - Let                                                    -
; ----------------------------------------------------------

(let ([a 1]
      [b 1])
  (+ a b))                                     ; => 2


; ----------------------------------------------------------
; - Let*                                                   -
; ----------------------------------------------------------

(let* ([a 1]
       [b a]
       [c b])
  c)                                           ; => 1


; ----------------------------------------------------------
; - Let-values                                             -
; ----------------------------------------------------------

(let-values 
  ([(a b) 
    (values 1 10)])
  (+ a b))                                     ; => 11


; ----------------------------------------------------------
; - Begin                                                  -
; ----------------------------------------------------------

(begin 'a 'b 'c)                               ; => c


; ----------------------------------------------------------
; - Equality                                               -
; ----------------------------------------------------------

(eq? 'a 'a)                                    ; => #t

(eq?  1.0 1.0)                                 ; => #f

(eqv? 1.0 1.0)                                 ; => #t

(eqv? 1 1.0)                                   ; => #f

(= 1 1.0)                                      ; => #t

(equal? '(a b) '(a b))                         ; => #t


; ----------------------------------------------------------
; - If                                                     -
; ----------------------------------------------------------

(if #t 'a 'b)                                  ; => a
(if #f 'a 'b)                                  ; => b


; ----------------------------------------------------------
; - And                                                    -
; ----------------------------------------------------------

(and)                                          ; => #t
(and 'a 'b 'c)                                 ; => 'c
(and 'a #f 'c)                                 ; => #f


; ----------------------------------------------------------
; - Or                                                     -
; ----------------------------------------------------------

(or)                                           ; => #f
(or 'a 'b 'c)                                  ; => 'a
(or #f 'b #f)                                  ; => 'b


; ----------------------------------------------------------
; - Cond                                                   -
; ----------------------------------------------------------

(define x 0)

(cond
  [(not (real? x)) 'bad-input]
  [(> x 0) '+]
  [(< x 0) '-]
  [else 'zero])                                ; => zero


; ----------------------------------------------------------
; - When                                                   -
; ----------------------------------------------------------

(when (< x 1)
  (display "x < 1"))                           ; prints: x < 1


; ----------------------------------------------------------
; - Unless                                                 -
; ----------------------------------------------------------

(unless (> x 1)
  (display "x < 1"))                           ; prints: x < 1


; ----------------------------------------------------------
; - Case                                                   -
; ----------------------------------------------------------

(case 3
  [(1) 'a]
  [(2 3) 'b]
  [(4 5 6) 'c]
  [else '?])                                   ; => b


; ----------------------------------------------------------
; - Lambdas                                                -
; ----------------------------------------------------------

(lambda (x) (+ x 1))                           ; => #<procedure>

((lambda (x) (+ x 1)) 
 1)                                            ; => 2

;

(define f (lambda (x) (+ x 1)))

(f 1)                                          ; => 2

;

(define (f x) (+ x 1))

(f 1)                                          ; => 2

;

(define (f first . args) (list first args))

(f 1 2 3)                                      ; => (1 (2 3))

;

(define (f . args) args)

(f 1 2 3)                                      ; => (1 2 3)

;

(define (twice f x) (f (f x)))

(twice f 1)                                    ; => ((1))

;

(define free 1)

(define (f x) (+ x free))

(f 1)                                          ; => 2

;

(define (mk-adder n)
  (lambda (x) (+ x n)))

((mk-adder 5) 1)                               ; => 6

;

(define (make-counter)
  (let ([n 0])
    (lambda ()
      (set! n (+ n 1))
      n)))

(define counter-a (make-counter))

(counter-a)                                    ; => 1
(counter-a)                                    ; => 2

;

(define (fact n)
  (if (= n 0)
      1
      (* n (fact (- n 1)))))

(fact 5)                                       ; => 120


; ----------------------------------------------------------
; - Named lets                                             -
; ----------------------------------------------------------

(let loop ([i 0]
           [s ""])
  (if (= i 4)
      s
      (loop (+ i 1) (string-append s "x"))))   ; => "xxxx"

;

(define (fact n)
  (let loop ([n n]
             [acc 1])
    (if (= n 0)
        acc
        (loop (- n 1) (* acc n)))))

(fact 5)                                       ; => 120


; ----------------------------------------------------------
; - Letrec                                                 -
; ----------------------------------------------------------

(letrec ([even? (lambda (n)
                  (if (= n 0)
                      #t
                      (odd? (- n 1))))]
         [odd? (lambda (n)
                 (if (= n 0)
                     #f
                     (even? (- n 1))))])
  (even? 10))                                  ; => #t


; ----------------------------------------------------------
; - Letrec*                                                -
; ----------------------------------------------------------

(letrec* ([x2 (lambda (n) (* n 2))]
          [answer (x2 21)])
  answer)                                      ; => 42


; ----------------------------------------------------------
; - Apply                                                  -
; ----------------------------------------------------------

(apply f '(1 2 3))                             ; => (1 2 3)

(apply f 1 2 '(3 4))                           ; => (1 2 3 4)


; ----------------------------------------------------------
; - Call with values                                       -
; ----------------------------------------------------------

(call-with-values
  (lambda () (values 1 2 3))
  f)                                           ; => (1 2 3)


; ----------------------------------------------------------
; - Do                                                     -
; ----------------------------------------------------------


; TODO


; ----------------------------------------------------------
; - Guards                                                 -
; ----------------------------------------------------------

(guard (ex
        [(eq? ex 'boom) 'caught]
        [else 'something-else])
  (raise 'boom))                               ; => caught

;

(guard (ex
        [else 'not-raised])
  (+ 1 2))                                     ; => 3

;

(guard (ex
        [(error? ex)
         (list (condition-who ex)
               (condition-message ex)
               (condition-irritants ex))])
  (error 'example "invalid value" 42)) 
; => (example "invalid value" (42))

;

(guard (ex
        [(assertion-violation? ex) 'assertion])
  (assertion-violation 'example "expected a number" 'x))

;

(guard (ex
        [(assertion-violation? ex) 'assertion])
  (car '()))                                   ; => assertion

;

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


(guard (ex
        [(error? ex) (condition-message ex)])
  (raise demo-condition))                      ; => "bad value"

; ----------------------------------------------------------
; - Continuations                                          -
; ----------------------------------------------------------

(+ 1
   (call-with-current-continuation
     (lambda (escape)
       (+ 2 (escape 3)))))                    ; => 4

;

(call/cc
  (lambda (escape)
    (+ 20 22)))                                ; => 42

;


(define (find-first pred ls)
  (call/cc
    (lambda (return)
      (for-each
        (lambda (x)
          (when (pred x)
            (return x)))
        ls)
      #f)))

(find-first odd? '(2 4 6 7 8))                 ; => 7
(find-first odd? '(2 4 6))                     ; => #f

;

(let ([resume #f]
      [count 0])
  (let ([value (call/cc
                 (lambda (k)
                   (set! resume k)
                   'initial))])
    (set! count (+ count 1))
    (if (< count 3)
        (resume 'again)
        (list count value))))                  ; => (3 again)

; ----------------------------------------------------------
; - Dynamic wind                                           -
; ----------------------------------------------------------

(with-output-to-string
  (lambda ()
    (dynamic-wind
      (lambda () (display "before "))
      (lambda () (display "body "))
      (lambda () (display "after")))))         ; => "before body after"

;

(dynamic-wind
  (lambda () #f)
  (lambda () 42)
  (lambda () #f))                              ; => 42

;

(with-output-to-string
  (lambda ()
    (guard (ex
            [else 'caught])
      (dynamic-wind
        (lambda () (display "before "))
        (lambda ()
          (display "body ")
          (raise 'leave))
        (lambda () (display "after "))))))     ; => "before body after "

;


(with-output-to-string
  (lambda ()
    (let ([resume #f]
          [count 0])
      (dynamic-wind
        (lambda () (display "in "))
        (lambda ()
          (call/cc
            (lambda (k)
              (set! resume k)))
          (display "body ")
          (set! count (+ count 1)))
        (lambda () (display "out ")))
      (when (< count 2)
        (resume #f)))))                        
; => "in body out in body out "

; ----------------------------------------------------------
; - Symbols                                                -
; ----------------------------------------------------------

's                                             ; => s

(symbol? 's)                                   ; => #t

(eq? 's 's)                                    ; => #t

(symbol->string s)                             ; => "s"

(eq? 's (string->symbol "s"))                  ; => #t

;

(symbol? '#:foo)                               ; => #t

(eq? '#:foo '#:foo)                            ; => #f

;

(symbol? (gensym))                             ; => #t

(eq? (gensym) (gensym))                        ; => #f

(symbol->string (gensym "foo"))                ; => "foo"


; ----------------------------------------------------------
; - Pairs                                                  -
; ----------------------------------------------------------

(cons 1 2)                                     ; => (1 . 2)

(car '(1 . 2))                                 ; => 1
(cdr '(1 . 2))                                 ; => 2

(pair? '(1 . 2))                               ; => #t
(pair? '(1))                                   ; => #t
(pair? '())                                    ; => #f

;

(let ([pair (cons 0 1)])
  (set-car! pair 'a)
  pair)                                        ; => (a . 1)


(let ([pair (cons 0 1)])
  (set-cdr! pair 'a)
  pair)                                        ; => (0 . a)


; ----------------------------------------------------------
; - Lists                                                  -
; ----------------------------------------------------------

'()                                            ; => ()

(null? '())                                    ; => #t

;

'(1 2 3)                                       ; => (1 2 3)

(list 1 2 3)                                   ; => (1 2 3)

(make-list 3 'x)                               ; => (x x x)

(iota 3)                                       ; => (0 1 2)

;

(list-copy '(1 2 3))                           ; => (1 2 3)

;

(append '(a b) '(P Q))                         ; => (a b P Q)

;

(list-ref '(a b c) 1)                          ; => b

(car '(a b c))                                 ; => a

(cdr '(a b c))                                 ; => (b c)

;

(length '(a b))                                ; => 2

;

(filter odd? '(1 2 3 4))                       ; => (1 3)

; 

(map 
  (lambda (n) (* n 2)) 
  '(1 2 3))                                    ; => (2 4 6)

(map + '(1 2) '(3 4))                          ; => (4 6)

;

(for-each
  (lambda (x)
    (format #t "~a " x))
  '(1 2 3))                                    ; prints: 1 2 3

;

(reverse '(1 2 3))                             ; => (3 2 1)

;

;   (+ (+ (+ (+ 0 1) 2) 3) 4)

(fold-left + 0 '(1 2 3 4))                     ; => 10

; 

; (cons 1 (cons 2 (cons 3 '())))

(fold-right cons '() '(1 2 3))                 ; => (1 2 3)

;

(memq 'b '(a b c))                             ; => (b c)
(memq 'z '(a b c))                             ; => #f

;

(memv 2 '(1 2 3))                              ; => (2 3)

;

(member '(2) '((1) (2) (3)))                   ; => ((2) (3))

; 

(assq 'b '((a 1) (b 2)))                       ; => (b 2)

; 

(assv 2 '((1 a) (2 b)))                        ; => (2 b)

; 

(assoc "a" '(("a" 1) ("b" 2)))                 ; => ("a" 1)


; ----------------------------------------------------------
; - Characters                                             -
; ----------------------------------------------------------

#\a                                            ; => #\a
#\λ                                            ; => #\λ
#\😀                                           ; => #\😀

;

(char? #\a)                                    ; => #t
(char=? #\a #\a)                               ; => #t
(char-ci=? #\a #\A)                            ; => #t

;

(char->integer #\A)                            ; => 65
(char->integer #\😀)                           ; => 128512

(integer->char 65)                             ; => #\A
(integer->char 128512)                         ; => #\😀


; ----------------------------------------------------------
; - Strings                                                -
; ----------------------------------------------------------

"A😀C"                                         ; => "A😀C"

;

(string? "A😀B")                               ; => #t

;

(string-length "A😀C")                         ; => 3

;

(string #\A #\😀 #\C)                          ; => "A😀C"

;

(make-string 3 #\😀)                           ; => "😀😀😀"

;

(string-copy "A😀C")                           ; => "A😀C"

;

(string-append "A😀c" "c😀A")                  ; => "A😀cc😀A"

;

(string-length "A😀C")                         ; => 3

;

(string-ref "A😀C" 1)                          ; => #\😀

;

(substring "A😀C" 0 2)                         ; => "A😀"

;

(string->list "A😀C")                          ; => (#\A #\😀 #\C)

;

(let ([s (string-copy "ABC")])
  (string-set! s 1 #\😀)
  s)                                           ; => "A😀C"

;

(string->number "99")                          ; => 99

(number->string 99)                            ; => "99"

;

(string->symbol "abc")                         ; => abc

(symbol->string 'abc)                          ; => "abc"

;

(string-for-each
  (lambda (c) (format #t "~a " c))
  "cat")                                       ; prints: c a t

;

(define s1 (string-copy "a"))
(define s2 s1)

s1                                             ; => "a"
s2                                             ; => "a"

(string-set! s2 0 #\b)

s1                                             ; => "b"
s2                                             ; => "b"


; ----------------------------------------------------------
; - Boxes                                                  -
; ----------------------------------------------------------

(box 1)                                        ; => #&1

(unbox (box 1))                                ; => 1

(box? (box 1))                                 ; => #t

(eq? (box 3) (box 3))                          ; => #f

;

(define b (box 1))

(set-box! b 3)

(unbox b)                                      ; => 3

;

(define c b)

(set-box! c 7)

(unbox b)                                      ; => 7
(unbox c)                                      ; => 7


; ----------------------------------------------------------
; - Vectors                                                -
; ----------------------------------------------------------

'#()                                           ; => #()
'#(1 2 3)                                      ; => #(1 2 3)

;

(vector? '#(1))                                ; => #t

;

(vector 1 2 3)                                 ; => #(1 2 3)

;

(make-vector 3 'x)                             ; => #(x x x)

;

(vector-copy '#(1 2 3))                        ; => #(1 2 3)

;

(let ([v (vector 1 1 1)])
  (vector-set! v 0 9)
  v)                                           ; => #(9 1 1)

;

(let ([v (vector 1 1 1)])
  (vector-fill! v 9)
  v)                                           ; => #(9 9 9)

;

(vector->list '#(1 2 3))                       ; => (1 2 3)

(list->vector '(1 2 3))                        ; => #(1 2 3)

;

(vector-map
  (lambda (n) (* n 2))
  '#(1 2 3))                                   ; => #(2 4 6)

;

(vector-for-each
  (lambda (x) (format #t "~a " x))
  '#(1 2 3))                                   ; prints: 1 2 3

;

(let* ([v1 (vector 'a)]
       [v2 v1])
  (vector-set! v2 0 'b)
  (list v1 v2))                                ; => (#(b) #(b))


(let* ([v1 (vector 'a)]
       [v2 (vector-copy v1)])
  (vector-set! v2 0 'b)
  (list v1 v2))                                ; => (#(a) #(b))


; ----------------------------------------------------------
; - Bytevectors                                            -
; ----------------------------------------------------------

#vu8()                                         ; => #vu8()
#vu8(1 2 3)                                    ; => #vu8(1 2 3)

;

(bytevector 1 2)                               ; => #vu8(1)

(bytevector -1 -2)                             ; => #vu8(254)

(make-bytevector 2 255)                        ; => #vu8(255 255)

;

(bytevector-copy #vu8(1 2))                    ; => #vu8(1 2)

;

(bytevector-length #vu8(1 2))                  ; => 2

;

(bytevector-u8-ref #vu8(0 255) 1)              ; => 255

(bytevector-s8-ref #vu8(0 255) 1)              ; => -1

;

(let ([bv (bytevector 0 0 0)])
  (bytevector-u8-set! bv 1 255)
  bv)                                          ; => #vu8(0 255 0)


(let ([bv (bytevector 0 0 0)])
  (bytevector-s8-set! bv 1 -1)
  bv)                                          ; => #vu8(0 255 0)

;

(bytevector->u8-list #vu8(0 255 0))            ; => (0 255 0)

(bytevector->s8-list #vu8(0 255 0))            ; => (0 -1 0)

;

(bytevector-u16-ref #vu8(0 1) 0 'big)          ; => 1

(bytevector-u16-ref #vu8(0 1) 0 'little)       ; => 256

;

(let ([bv (bytevector 0 0)])
  (bytevector-u16-set! bv 0 256 'little)
  bv)                                          ; => #vu8(0 1)

(let ([bv (bytevector 0 0)])
  (bytevector-u16-set! bv 0 256 'big)
  bv)                                          ; => #vu8(1 0)


; ----------------------------------------------------------
; - Hashtables                                             -
; ----------------------------------------------------------

(define ht-eq (make-eq-hashtable))

;

(define ht-eqv (make-eqv-hashtable))

;

(define ht (make-hashtable equal-hash equal?))

;

(hashtable-set! ht 'x 99)

(hashtable-ref ht 'x -1)                       ; => 99

(hashtable-update! ht 'x (lambda (n) (+ n 1)) 0)

(hashtable-ref ht 'x -1)                       ; => 100

(hashtable-delete! ht 'x)

(hashtable-ref ht 'x -1)                       ; => -1

;

(hashtable-size ht)                            ; => 0

;

(hashtable-set! ht 'y 1)
(hashtable-set! ht 'z 2)

;

(hashtable-size ht)                            ; => 2

;

(hashtable-keys ht)                            ; => #(z y)

(hashtable-values ht)                          ; => #(2 1)

(let-values 
  ([(ks vs) 
    (hashtable-entries ht)])
  (list ks vs))                                ; => (#(z y) #(1 2))


; ----------------------------------------------------------
; - Records                                                -
; ----------------------------------------------------------

(define-record-type (point make-point point?)
  (fields (immutable x point-x)
          (immutable y point-y)))

(define p (make-point 0 1))

(point? p)                                     ; => #t
(point-x p)                                    ; => 0
(point-y p)                                    ; => 1

;

(define-record-type (point make-point point?)
  (fields (immutable x point-x)
          (mutable y point-y set-point-y!)))

(define p (make-point 0 1))

(point-y p)                                    ; => 1

(set-point-y! p 99)

(point-y p)                                    ; => 99

;
