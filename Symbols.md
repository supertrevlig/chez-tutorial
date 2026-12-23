# Symbols

**Symbol literals**

```scheme
;; a quoted identifier is a symbol value
'foo ; => foo
(quote foo) ; => foo

;; quote distinguishes a symbol from a variable reference
(define x 3)
x ; => 3
'x ; => x
```

**Symbol syntax**

```scheme
;; symbols can contain many identifier characters
'symbol ; => symbol
'hello-world ; => hello-world
'foo? ; => foo?

;; arbitrary characters can be written with vertical bars
(symbol->string '|hello world|) ; => "hello world"
```

**Predicates and conversions**

```scheme
;; symbol? recognizes symbols
(symbol? 'foo) ; => #t
(symbol? "foo") ; => #f

;; symbol->string returns the symbol's name
(symbol->string 'foo) ; => "foo"
(immutable-string? (symbol->string 'foo)) ; => #t

;; string->symbol creates or finds a symbol with that name
(string->symbol "foo") ; => foo
(eq? 'foo (string->symbol "foo")) ; => #t
```

**Interning and comparison**

```scheme
;; symbols with the same name are the same object
(eq? 'foo 'foo) ; => #t
(eq? 'foo (string->symbol "foo")) ; => #t
(eq? 'foo 'Foo) ; => #f

;; symbol=? compares symbol names
(symbol=? 'foo 'foo) ; => #t
(symbol=? 'foo 'Foo) ; => #f
```

**Uninterned symbols and gensym**

```scheme
;; #:name reads an uninterned symbol
(symbol? '#:foo) ; => #t
(symbol->string '#:foo) ; => "foo"
(eq? '#:foo '#:foo) ; => #f

;; gensym creates a fresh uninterned symbol
(symbol? (gensym)) ; => #t
(eq? (gensym) (gensym)) ; => #f
(symbol->string (gensym "tmp")) ; => "tmp"
```
