# Exceptions

**Raising and catching exceptions**

```scheme
;; raise raises any Scheme object
(guard (e [(eq? e 'boom) 'caught])
  (raise 'boom)) ; => caught

;; the guard variable receives the raised object
(guard (e [(symbol? e) (list 'caught e)])
  (raise 'oops)) ; => (caught oops)

;; when no exception is raised, guard returns the body value
(guard (e [else 'caught])
  3) ; => 3
```

**Raising errors**

```scheme
;; error creates an error condition with who, message, and irritants
(guard (e [(error? e) (condition-message e)])
  (error 'demo "something went wrong" 3)) ; => "something went wrong"

;; assertion-violation signals an assertion error
(guard (e [(assertion-violation? e) (condition-message e)])
  (assertion-violation 'demo "bad argument" 3)) ; => "bad argument"
```

**Inspecting conditions**

```scheme
;; error conditions are compound conditions with several components
(guard (e [(condition? e)
           (list (error? e)
                 (serious-condition? e)
                 (warning? e)
                 (message-condition? e)
                 (condition-message e)
                 (irritants-condition? e)
                 (condition-irritants e)
                 (who-condition? e)
                 (condition-who e))])
  (error 'demo "bad value" 3))
; => (#t #t #f #t "bad value" #t (3) #t demo)
```

**Constructing conditions**

```scheme
;; condition combines multiple condition objects
(define c (condition (make-message-condition "bad")
                     (make-irritants-condition '(3))))

(message-condition? c) ; => #t
(condition-message c) ; => "bad"
(irritants-condition? c) ; => #t
(condition-irritants c) ; => (3)
(error? c) ; => #f

;; make-who-condition records the source of the condition
(define w (make-who-condition 'demo))
(who-condition? w) ; => #t
(condition-who w) ; => demo
```

**Warnings**

```scheme
;; warning raises a continuable warning condition
(guard (e [(warning? e)
            (list (condition-message e)
                  (condition-who e)
                  (condition-irritants e))])
  (warning 'demo "careful" 3))
; => ("careful" demo (3))
```

**Continuable exceptions**

```scheme
;; with-exception-handler installs a handler for the dynamic extent of a thunk
(with-exception-handler
  (lambda (e) (list 'handled e))
  (lambda ()
    (raise-continuable 'oops))) ; => (handled oops)

;; guard catches a continuable exception by escaping to the guard
(guard (e [(eq? e 'oops) 'caught])
  (raise-continuable 'oops)) ; => caught
```
