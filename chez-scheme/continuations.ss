;;; Continuations and Control
;;;
;;; This tutorial introduces continuations as first-class representations of
;;; control. It covers call/cc, nonlocal exits, repeated continuation
;;; invocation, dynamic-wind, dynamic handlers, and continuation-passing
;;; style. These are advanced control mechanisms; the examples are small,
;;; self-contained, and designed to terminate.
;;;
;;; A semicolon starts a comment that continues to the end of the line.
;;; This file uses the following conventions:
;;;
;;;   ; => value     the preceding expression evaluates to value
;;;   ; prints: ...  evaluation produces the indicated output
;;;
;;; No result is shown for operations whose values are unspecified.


;;; 1. The continuation of an expression
;;; ====================================

;; A continuation represents the rest of a computation. It answers the
;; question, "What should happen with the values produced here?"
;;
;; In the expression below, the continuation of (* 2 3) is the computation
;; that receives 6 and adds 1 to it. The continuation also includes whatever
;; the caller will do with the final 7, such as printing it in the REPL.

(+ 1 (* 2 3))                                ; => 7

;; Every expression has a continuation, although it normally remains
;; implicit. A tail call passes its continuation directly to the called
;; procedure because no further computation is waiting in the caller.
;;
;; Scheme can also make a continuation into a first-class procedure. Such a
;; procedure can be passed as a value, stored, and invoked to transfer
;; control to the captured computation.


;;; 2. Capturing and invoking a continuation
;;; ========================================

;; call-with-current-continuation, usually abbreviated call/cc, captures its
;; current continuation and passes it to a procedure of one argument. The
;; continuation appears as an escape procedure.
;;
;; Invoking the escape procedure abandons the current continuation and
;; reinstates the captured one with the supplied value.

(+ 1
   (call-with-current-continuation
     (lambda (escape)
       (+ 2 (escape 3)))))                    ; => 4

;; The inner addition is abandoned when escape is invoked. The captured
;; continuation is "add 1 to the value", so the final result is 4.
;;
;; call/cc is the common short name and is used in the remaining examples.
;; If no continuation is invoked, call/cc returns the values produced by its
;; procedure argument normally.

(call/cc
  (lambda (escape)
    (+ 20 22)))                                ; => 42


;;; 3. Early exit and nonlocal control
;;; ==================================

;; An escape procedure is useful when a deeply nested computation must
;; return directly to an enclosing operation without finishing the remaining
;; calls. Here, find-first returns immediately when pred succeeds, escaping
;; from both the lambda passed to for-each and the rest of the traversal.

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

;; If no element satisfies pred, no escape occurs and the body returns #f
;; normally. Unlike an ordinary return, invoking return can cross several
;; active procedure calls at once.


;;; 4. Unlimited extent and repeated invocation
;;; ===========================================

;; Continuations have unlimited extent. A captured continuation remains
;; usable after the call/cc expression that created it has returned, and the
;; same continuation may be invoked more than once.
;;
;; In this example, the captured continuation binds value and executes the
;; body of the inner let. The body first runs with value set to initial, then
;; resume invokes the continuation twice more with value set to again.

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

;; Each invocation re-enters the captured computation rather than calling
;; the lambda that created it. The binding of count is shared, so the third
;; execution reaches the base case and returns normally.
;;
;; This power requires care: reinstating a continuation can repeat arbitrary
;; later computation, including input, output, definitions, and assignments.


;;; 5. dynamic-wind
;;; ===============

;; dynamic-wind manages entry and exit around a computation:
;;
;;   (dynamic-wind before-thunk body-thunk after-thunk)
;;
;; The before thunk runs when control enters the body, and the after thunk
;; runs when control leaves it. This includes normal returns and nonlocal
;; transfers. dynamic-wind returns the values of the body thunk.

(with-output-to-string
  (lambda ()
    (dynamic-wind
      (lambda () (display "before "))
      (lambda () (display "body "))
      (lambda () (display "after")))))         ; => "before body after"

(dynamic-wind
  (lambda () #f)
  (lambda () 42)
  (lambda () #f))                              ; => 42

;; The after thunk also runs when an exception escapes from the body. In the
;; next example, guard catches the exception outside the dynamic-wind, but
;; the after thunk still displays its text before control reaches guard.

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

;; When control leaves a dynamic-wind body and later re-enters it through a
;; captured continuation, the after thunk runs on exit and the before thunk
;; runs on re-entry. The first pass below displays in, body, and out;
;; re-entering the captured continuation repeats that sequence.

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
        (resume #f)))))                        ; => "in body out in body out "

;; These guarantees make dynamic-wind useful for restoring temporary state
;; and releasing resources. It coordinates entry and exit; it does not
;; capture a continuation itself.


;;; 6. Dynamic handlers and the dynamic environment
;;; ===============================================

;; The current exception handler is part of the dynamic environment. A
;; handler installed with with-exception-handler is active throughout the
;; dynamic extent of its thunk, including procedures called by that thunk.

(define (signal-later)
  (raise-continuable 'problem))

(with-exception-handler
  (lambda (ex)
    (list 'handled ex))
  (lambda ()
    (signal-later)))                           ; => (handled problem)

;; The dynamic environment is captured by call/cc and restored when the
;; captured continuation is invoked. This includes current exception
;; handlers and other dynamic state.
;;
;; Below, the first pass captures a continuation inside
;; with-exception-handler and then leaves that handler's dynamic extent.
;; Invoking the continuation restores the handler, which handles the
;; continuable exception on the second pass and displays handled.

(with-output-to-string
  (lambda ()
    (let ([resume #f]
          [count 0])
      (with-exception-handler
        (lambda (ex)
          (display "handled ")
          'handled)
        (lambda ()
          (call/cc
            (lambda (k)
              (set! resume k)))
          (set! count (+ count 1))
          (when (= count 2)
            (raise-continuable 'test))))
      (when (< count 2)
        (resume #f)))))                        ; => "handled "

;; Consequently, continuation invocation can restore more than a location in
;; the code: it can also restore the dynamic context in which that code was
;; captured. dynamic-wind provides the corresponding entry and exit hooks.


;;; 7. Continuation-passing style
;;; =============================

;; Continuation-passing style, or CPS, makes continuations explicit in
;; program structure. Instead of relying on an implicit continuation for a
;; result, a procedure receives an additional procedure k and passes its
;; result to k.

(define (add-cps x y k)
  (k (+ x y)))

(add-cps 2 3 (lambda (v) (* v 10)))            ; => 50

;; The supplied continuation receives 5 and multiplies it by 10. In CPS,
;; subsequent computation is represented explicitly by procedures such as
;; the lambda passed to add-cps.

;; Recursive procedures can also be written in CPS. Each recursive call
;; supplies a continuation that describes what remains to be computed.

(define (factorial-cps n k)
  (if (= n 0)
      (k 1)
      (factorial-cps (- n 1)
                     (lambda (v)
                       (k (* n v))))))

(factorial-cps 5 (lambda (x) x))               ; => 120

;; The final continuation is the identity procedure, so the accumulated
;; result is returned unchanged. The recursive call is in tail position;
;; each nested continuation represents one pending multiplication.
;;
;; CPS and call/cc are related but distinct. CPS is a programming style that
;; passes continuations explicitly. call/cc captures the implicit current
;; continuation of an expression and allows nonlocal transfer to it.


;;; Further reading
;;; ===============
;;;
;;; The Scheme Programming Language, Chapter 5, Control Operations:
;;;   https://www.scheme.com/tspl4/control.html
;;;
;;; The Scheme Programming Language, Sections 3.3 and 3.4, Continuations and
;;; Continuation Passing Style:
;;;   https://www.scheme.com/tspl4/further.html
;;;
;;; Chez Scheme Version 10 User's Guide, Chapter 6, Control Structures:
;;;   https://cisco.github.io/ChezScheme/csug/control.html
;;;
;;; Revised^6 Report, Section 5.12, Dynamic extent and the dynamic
;;; environment:
;;;   https://www.r6rs.org/final/html/r6rs/r6rs-Z-H-8.html
