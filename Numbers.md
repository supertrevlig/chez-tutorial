# Numbers

**Number literals**

```scheme
;; integers
3 ; => 3

;; rationals
3/4 ; => 3/4

;; complex numbers
3+4i ; => 3+4i

;; inexact reals
3.0 ; => 3.0

;; exactness prefixes
#e1.5 ; => 3/2
#i1/2 ; => 0.5

;; radix prefixes
#b101 ; => 5
#o17 ; => 15
#x1f ; => 31
```

**The numeric tower**

```scheme
;; every number is a number
(number? 3) ; => #t
(number? "3") ; => #f

;; the tower narrows from complex to real to rational to integer
(complex? 3) ; => #t
(complex? 3+4i) ; => #t
(real? 3/4) ; => #t
(real? 3+4i) ; => #f
(rational? 3/4) ; => #t
(integer? 3) ; => #t
(integer? 3/4) ; => #f

;; exactness is a separate property
(exact? 3/4) ; => #t
(inexact? 3.0) ; => #t
```

**Exact and inexact numbers**

```scheme
;; exact and inexact are separate predicates
(exact? 3) ; => #t
(inexact? 3) ; => #f
(exact? 3.0) ; => #f
(inexact? 3.0) ; => #t

;; exact and inexact convert between representations
(exact 3.0) ; => 3
(inexact 3) ; => 3.0
(inexact 1/2) ; => 0.5

;; mixed arithmetic generally produces an inexact result
(+ 1 2) ; => 3
(+ 1 2.0) ; => 3.0
```

**Basic arithmetic**

```scheme
;; addition and subtraction
(+ 1 2) ; => 3
(+ 1 2 3) ; => 6
(- 5 2) ; => 3
(- 3) ; => -3

;; multiplication and division
(* 2 3) ; => 6
(/ 4 2) ; => 2
(/ 1 2) ; => 1/2
(* 1/2 4) ; => 2

;; absolute value, maximum, and minimum
(abs -3) ; => 3
(max 1 5 3) ; => 5
(min 1 5 3) ; => 1
```

**Integer division and rounding**

```scheme
;; quotient and remainder truncate toward zero
(quotient 5 2) ; => 2
(remainder 5 2) ; => 1
(remainder -5 2) ; => -1

;; modulo uses the sign of the divisor
(modulo 5 2) ; => 1
(modulo -5 2) ; => 1

;; gcd and lcm operate on integers
(gcd 4 2) ; => 2
(lcm 2 3) ; => 6

;; rounding operations
(floor 3/2) ; => 1
(ceiling 3/2) ; => 2
(truncate -3/2) ; => -1
(round 3/2) ; => 2
(round 5/2) ; => 2
```

**Comparisons and predicates**

```scheme
;; numeric comparisons
(= 2 2) ; => #t
(< 1 2 3) ; => #t
(> 3 2 1) ; => #t
(<= 2 2) ; => #t
(>= 2 2) ; => #t

;; sign predicates
(zero? 0) ; => #t
(positive? 3) ; => #t
(negative? -3) ; => #t

;; parity predicates require integers
(even? 2) ; => #t
(odd? 3) ; => #t
```

**Rationals and complex numbers**

```scheme
;; rational number accessors
(numerator 3/4) ; => 3
(denominator 3/4) ; => 4

;; complex number accessors
(real-part 3+4i) ; => 3
(imag-part 3+4i) ; => 4
(magnitude 3+4i) ; => 5
(make-rectangular 3 4) ; => 3+4i
```

**Powers and roots**

```scheme
;; expt raises a number to a power
(expt 2 3) ; => 8
(expt 2 -1) ; => 1/2

;; sqrt returns the principal square root
(sqrt 4) ; => 2
(sqrt 2) ; => 1.4142135623730951
```

**Special values**

```scheme
;; inexact infinities and NaN
+inf.0 ; => +inf.0
-inf.0 ; => -inf.0
+nan.0 ; => +nan.0

;; predicates identify special values
(finite? 1.0) ; => #t
(infinite? +inf.0) ; => #t
(nan? +nan.0) ; => #t
```

**Conversions**

```scheme
;; number->string converts a number to a string
(number->string 3) ; => "3"
(number->string 5 2) ; => "101"
(number->string 10 16) ; => "A"

;; string->number parses a string, or returns #f
(string->number "3") ; => 3
(string->number "101" 2) ; => 5
(string->number "not-a-number") ; => #f
```

**Chez-specific numeric operations**

```scheme
;; fixnums are exact integers in a fast, limited range
(fixnum? 3) ; => #t
(fixnum? (expt 2 100)) ; => #f
(fx+ 2 3) ; => 5
(fx* 2 3) ; => 6

;; flonums are inexact IEEE double-precision reals
(flonum? 3.0) ; => #t
(flonum? 3) ; => #f
(fl+ 1.5 2.5) ; => 4.0
(fl/ 1.0 2.0) ; => 0.5
```
