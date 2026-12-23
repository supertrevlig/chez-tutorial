# Strings

**String literals**

```scheme
;; a string literal is a sequence of characters
"hello" ; => "hello"

;; strings can be empty
"" ; => ""

;; escapes represent special characters
"line 1\nline 2" ; => "line 1\nline 2"
"a\tb" ; => "a\tb"

;; quotes and backslashes are escaped
"say \"hi\"" ; => "say \"hi\""
"a\\b" ; => "a\\b"

;; Chez also supports \' and three-digit octal escapes
"it\'s" ; => "it's"
"\141" ; => "a"
```

**Strings are mutable sequences of characters**

```scheme
;; a string is a sequence of Unicode characters, not bytes
(string-length "😀") ; => 1
(string-ref "😀" 0) ; => #\😀
(char->integer (string-ref "😀" 0)) ; => #x1F600

;; strings are mutable and can be changed in place
(let ([s (string-copy "😀!")])
  (string-set! s 1 #\?)
  s) ; => "😀?"
```

**String predicates and length**

```scheme
;; string? recognizes strings
(string? "cat") ; => #t
(string? 'cat) ; => #f

;; string-length counts characters
(string-length "hey") ; => 3
(string-length "") ; => 0
```

**Constructing strings**

```scheme
;; make-string creates a string filled with one character
(make-string 3 #\x) ; => "xxx"

;; string builds a string from characters
(string #\h #\i) ; => "hi"
(string) ; => ""

;; string-copy returns a separate mutable copy
(define original "cat")
(define copy (string-copy original))
(string-set! copy 0 #\C)
copy ; => "Cat"
original ; => "cat"
```

**Indexing and updating**

```scheme
;; string-ref returns the character at a zero-based index
(string-ref "cat" 0) ; => #\c
(string-ref "cat" 2) ; => #\t

;; string-set! mutates a string
(let ([s (string-copy "cat")])
  (string-set! s 1 #\u)
  s) ; => "cut"

;; substring returns characters from start up to end
(substring "hello" 1 4) ; => "ell"
```

**Concatenation and filling**

```scheme
;; string-append joins strings
(string-append "foo" "bar") ; => "foobar"
(string-append "a" "" "b") ; => "ab"

;; string-fill! replaces every character in a mutable string
(let ([s (string-copy "cat")])
  (string-fill! s #\x)
  s) ; => "xxx"
```

**Comparisons**

```scheme
;; case-sensitive comparisons
(string=? "cat" "cat") ; => #t
(string<? "cat" "dog") ; => #t
(string>? "dog" "cat") ; => #t

;; comparisons can chain over multiple strings
(string<? "ant" "bee" "cat") ; => #t
(string<=? "cat" "cat") ; => #t

;; case-insensitive comparisons ignore case
(string-ci=? "Cat" "cat") ; => #t
(string-ci<? "Cat" "dog") ; => #t

;; Chez accepts a single argument, which returns #t
(string<? "cat") ; => #t
```

**Conversions**

```scheme
;; string->list converts a string to a list of characters
(string->list "cat") ; => (#\c #\a #\t)

;; list->string converts a list of characters back to a string
(list->string '(#\c #\a #\t)) ; => "cat"

;; string->symbol and symbol->string convert between strings and symbols
(string->symbol "cat") ; => cat
(symbol->string 'cat) ; => "cat"

;; string->number parses a numeric string; number->string formats a number
(string->number "3") ; => 3
(string->number "cat") ; => #f
(number->string 3) ; => "3"

;; case conversions produce new strings
(string-upcase "cat") ; => "CAT"
(string-downcase "CAT") ; => "cat"
(string-foldcase "CAT") ; => "cat"
(string-titlecase "hello world") ; => "Hello World"
```

**Iteration**

```scheme
;; string-for-each calls a procedure on each character in order
(string-for-each
  (lambda (ch)
    (format #t "~a " ch))
  "cat") ; prints: c a t

;; multiple strings are traversed in parallel up to the shortest
(string-for-each
  (lambda (a b)
    (format #t "~a~a " a b))
  "cat"
  "dog") ; prints: cd ao tg
```

**Chez-specific string operations**

```scheme
;; strings are mutable by default, including literals
(mutable-string? "cat") ; => #t

;; string->immutable-string creates an immutable string
(immutable-string? (string->immutable-string "cat")) ; => #t
(string-append-immutable "ca" "t") ; => "cat"

;; string-copy! copies characters into another string
(let ([src "cat"]
      [dst (make-string 4 #\-)])
  (string-copy! src 0 dst 1 3)
  dst) ; => "-cat"

;; substring-fill! fills a range with one character
(let ([s (string-copy "cat")])
  (substring-fill! s 1 3 #\x)
  s) ; => "cxx"

;; string-truncate! shortens a mutable string
(let ([s (string-copy "hello")])
  (string-truncate! s 3)
  s) ; => "hel"

;; string-grapheme-count counts Unicode grapheme clusters
(string-grapheme-count (string #\a #\x300)) ; => 1
(string-length (string #\a #\x300)) ; => 2
```
