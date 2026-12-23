# Bytevectors

**Bytevector literals**

```scheme
;; bytevector literals are written with #vu8(
#vu8(1 2 3) ; => #vu8(1 2 3)
#vu8(255 0 128) ; => #vu8(255 0 128)
#vu8() ; => #vu8()
```

**Bytevector predicates and length**

```scheme
;; bytevector? recognizes bytevectors
(bytevector? #vu8(1 2 3)) ; => #t
(bytevector? '#(1 2 3)) ; => #f

;; bytevector-length returns the number of bytes
(bytevector-length #vu8(1 2 3)) ; => 3
(bytevector-length #vu8()) ; => 0
```

**Constructing bytevectors**

```scheme
;; make-bytevector creates a bytevector filled with a byte
(make-bytevector 3 0) ; => #vu8(0 0 0)
(make-bytevector 3 5) ; => #vu8(5 5 5)

;; bytevector builds a bytevector from byte values
(bytevector 1 2 3) ; => #vu8(1 2 3)
(bytevector) ; => #vu8()
(bytevector -1) ; => #vu8(255)

;; bytevector-copy returns a new bytevector
(bytevector-copy #vu8(1 2 3)) ; => #vu8(1 2 3)
```

**Indexing and updating**

```scheme
;; bytevector-u8-ref reads an unsigned byte from a zero-based index
(bytevector-u8-ref #vu8(1 2 3) 0) ; => 1
(bytevector-u8-ref #vu8(1 2 255) 2) ; => 255

;; bytevector-s8-ref reads a signed byte
(bytevector-s8-ref #vu8(255) 0) ; => -1
(bytevector-s8-ref #vu8(128) 0) ; => -128

;; bytevector-u8-set! and bytevector-s8-set! mutate
(let ([bv (bytevector 1 2 3)])
  (bytevector-u8-set! bv 1 4)
  bv) ; => #vu8(1 4 3)

(let ([bv (bytevector 1 2 3)])
  (bytevector-s8-set! bv 1 -1)
  bv) ; => #vu8(1 255 3)
```

**Filling, copying, and comparing**

```scheme
;; bytevector-fill! replaces every byte
(let ([bv (make-bytevector 3 0)])
  (bytevector-fill! bv 5)
  bv) ; => #vu8(5 5 5)

;; bytevector-copy! copies bytes into another bytevector
(let ([src #vu8(1 2 3)]
      [dst (make-bytevector 3 0)])
  (bytevector-copy! src 1 dst 0 2)
  dst) ; => #vu8(2 3 0)

;; bytevector=? compares contents
(bytevector=? #vu8(1 2) #vu8(1 2)) ; => #t
(bytevector=? #vu8(1 2) #vu8(1 3)) ; => #f
```

**Conversions**

```scheme
;; unsigned list conversions
(bytevector->u8-list #vu8(1 2 3)) ; => (1 2 3)
(u8-list->bytevector '(1 2 3)) ; => #vu8(1 2 3)

;; signed conversions are Chez extensions
(bytevector->s8-list #vu8(1 127 128 255)) ; => (1 127 -128 -1)
(s8-list->bytevector '(1 127 -128 -1)) ; => #vu8(1 127 128 255)

;; UTF-8 conversion between strings and bytevectors
(string->utf8 "λ") ; => #vu8(206 187)
(utf8->string #vu8(206 187)) ; => "λ"
```

**Multi-byte integers**

```scheme
;; endianness controls byte order for multi-byte values
(bytevector-u16-ref #vu8(1 2) 0 'big) ; => 258
(bytevector-u16-ref #vu8(1 2) 0 'little) ; => 513

;; bytevector-u16-set! stores a multi-byte value
(let ([bv (make-bytevector 2 0)])
  (bytevector-u16-set! bv 0 258 'big)
  bv) ; => #vu8(1 2)
```

**Chez-specific bytevector operations**

```scheme
;; mutable and immutable bytevectors
(mutable-bytevector? (bytevector 1 2 3)) ; => #t
(mutable-bytevector? (bytevector->immutable-bytevector (bytevector 1 2 3))) ; => #f
(immutable-bytevector? (bytevector->immutable-bytevector (bytevector 1 2 3))) ; => #t

;; bytevector-truncate! shortens a mutable bytevector
(let ([bv (make-bytevector 5 19)])
  (bytevector-truncate! bv 3)
  bv) ; => #vu8(19 19 19)
```
