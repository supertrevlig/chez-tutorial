# Characters

**Character literals**

```scheme
;; a character literal starts with #\
#\a ; => #\a
#\Z ; => #\Z
#\0 ; => #\0
#\! ; => #\!

;; characters can be any Unicode scalar value
#\λ ; => #\λ
#\😀 ; => #\😀
```

**Named characters**

```scheme
;; standard named characters
#\space ; => #\space
#\newline ; => #\newline
#\tab ; => #\tab
#\return ; => #\return
#\alarm ; => #\alarm
#\backspace ; => #\backspace
#\delete ; => #\delete
#\esc ; => #\esc

;; Chez adds extra named characters
#\bel ; => #\alarm
#\ls ; => #\x2028
#\nel ; => #\x85
#\nul ; => #\nul
#\rubout ; => #\delete
#\vtab ; => #\vtab

;; exactly three octal digits name a character
#\044 ; => #\$
```

**Character predicates and conversions**

```scheme
;; char? recognizes characters
(char? #\a) ; => #t
(char? "a") ; => #f

;; char->integer returns the character's numeric value
(char->integer #\A) ; => 65
(char->integer #\a) ; => 97

;; integer->char converts a valid scalar value back to a character
(integer->char 65) ; => #\A
(integer->char 97) ; => #\a
```

**Comparisons**

```scheme
;; case-sensitive comparisons
(char=? #\a #\a) ; => #t
(char<? #\a #\b) ; => #t
(char>? #\b #\a) ; => #t

;; comparisons can chain over multiple characters
(char<? #\a #\b #\c) ; => #t
(char<=? #\a #\a) ; => #t

;; case-insensitive comparisons ignore case
(char-ci=? #\a #\A) ; => #t
(char-ci<? #\A #\b) ; => #t

;; Chez accepts a single argument, which returns #t
(char<? #\a) ; => #t
```

**Case conversion**

```scheme
;; character case conversion always returns a character
(char-upcase #\a) ; => #\A
(char-downcase #\A) ; => #\a
(char-foldcase #\A) ; => #\a
(char-titlecase #\a) ; => #\A
```

**Character classes**

```scheme
;; predicates test Unicode character categories
(char-alphabetic? #\a) ; => #t
(char-numeric? #\7) ; => #t
(char-whitespace? #\space) ; => #t
(char-upper-case? #\A) ; => #t
(char-lower-case? #\a) ; => #t
(char-title-case? #\A) ; => #f

;; char-general-category returns a Unicode category symbol
(char-general-category #\a) ; => Ll
(char-general-category #\space) ; => Zs
(char-general-category #\😀) ; => So
```

**Unicode characters**

```scheme
;; astral-plane characters such as emoji are single characters
(char->integer #\😀) ; => 128512
(integer->char #x1F600) ; => #\😀

;; combining marks are separate characters
(char->integer #\x300) ; => 768
```

**Chez-specific character operations**

```scheme
;; char- returns the integer difference between two characters
(char- #\d #\a) ; => 3

;; Chez exposes Unicode grapheme properties
(char-grapheme-break-property #\a) ; => Other
(char-grapheme-break-property #\x300) ; => Extend
(char-extended-pictographic? #\😀) ; => #t
(char-extended-pictographic? #\a) ; => #f
```
