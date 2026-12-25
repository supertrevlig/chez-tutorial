;;; Formatted Output with format
;;;
;;; This tutorial introduces Chez Scheme's format procedure and the format
;;; directives most useful for constructing strings and producing output.
;;; It is a collection of executable examples rather than an exhaustive
;;; description of every supported directive.
;;;
;;; A semicolon starts a comment that continues to the end of the line.
;;; This file uses the following conventions:
;;;
;;;   ; => value     the preceding expression evaluates to value
;;;   ; prints: ...  evaluation produces the indicated output
;;;
;;; No result is shown when format sends output to a port, because its
;;; return value is then unspecified. Most examples use #f as the
;;; destination, causing format to return the constructed string.


;;; 1. Format strings and destinations
;;; ==================================

;; format has the following general forms:
;;
;;   (format format-string obj ...)
;;   (format #f format-string obj ...)
;;   (format #t format-string obj ...)
;;   (format textual-output-port format-string obj ...)
;;
;; Ordinary characters in the format string are copied to the output.
;; A tilde (~) introduces a format directive, which may consume one or
;; more of the remaining arguments and insert formatted text in their place.
;; Arguments are consumed from left to right.

(format "plain text")                          ; => "plain text"
(format #f "Hello, ~a!" "world")              ; => "Hello, world!"
(format #f "~a + ~a = ~a" 1 2 3)              ; => "1 + 2 = 3"

;; With no destination argument, or with #f as the destination, format
;; returns a string. With #t, it writes to the current output port and
;; returns an unspecified value.

(format #t "Hello, ~a!~%" "world")            ; prints: Hello, world!

;; A textual output port can also be used as the destination. Here, an
;; output string port captures the text so it can be retrieved as a string.

(let ([p (open-output-string)])
  (format p "~a=~a" 'answer 42)
  (get-output-string p))                       ; => "answer=42"


;;; 2. Display and write representations: ~a and ~s
;;; ===============================================

;; ~a inserts its argument as with display. This is normally suitable for
;; human-readable output. ~s inserts its argument as with write, preserving
;; reader syntax such as string quotes and character notation.

(format #f "~a" "hello")                       ; => "hello"
(format #f "~s" "hello")                       ; => "\"hello\""
(format #f "~a" #\!)                           ; => "!"
(format #f "~s" #\!)                           ; => "#\\!"

;; Either directive can format any Scheme object.

(format #f "~a" '(a b c))                      ; => "(a b c)"
(format #f "~s" '(a b c))                      ; => "(a b c)"
(format #f "~s" '#(1 2 3))                     ; => "#(1 2 3)"


;;; 3. Field widths and padding
;;; ===========================

;; Numeric parameters may precede a directive and are separated by commas.
;; For ~a and ~s, the first parameter is a minimum field width. Padding is
;; added on the right by default. The @ modifier places it on the left.

(format #f "~10a" 'hello)                      ; => "hello     "
(format #f "~10@a" 'hello)                     ; => "     hello"

;; The general form is ~mincol,colinc,minpad,padchar followed by a or s.
;; mincol is the minimum total width, colinc controls width increments,
;; minpad is the minimum amount of padding, and padchar selects the padding
;; character. Omitted parameters use defaults; a specified pad character is
;; preceded by a single quote.

(format #f "~10,,,'*@a" 'hello)                ; => "*****hello"
(format #f "~10s" "hello")                     ; => "\"hello\"   "
(format #f "~10@s" "hello")                    ; => "   \"hello\""


;;; 4. Newlines and literal characters
;;; ==================================

;; ~% inserts a newline. A newline can also be embedded directly in the
;; format string with the usual \n string escape.

(format #f "line one~%line two")               ; => "line one\nline two"
(format #f "line one\nline two")               ; => "line one\nline two"

;; ~& inserts a newline only when output is not already at the beginning
;; of a line. This is called a fresh-line directive.

(format #f "~&a")                              ; => "a"
(format #f "a~&b")                             ; => "a\nb"

;; ~~ inserts one literal tilde.

(format #f "100~~")                            ; => "100~"


;;; 5. Integers and radixes
;;; =======================

;; ~d prints an integer in decimal, ~b in binary, ~o in octal, and ~x in
;; hexadecimal. Directive letters are case-insensitive.

(format #f "~d" 42)                            ; => "42"
(format #f "~b" 10)                            ; => "1010"
(format #f "~o" 10)                            ; => "12"
(format #f "~x" 255)                           ; => "FF"

;; ~r with a numeric prefix prints in the specified radix. For example,
;; ~8r means octal and ~16r means hexadecimal.

(format #f "~8r" 255)                          ; => "377"
(format #f "~16r" 255)                         ; => "FF"

;; Integer directives pad on the left when a field width is given. The
;; second parameter selects the padding character.

(format #f "~8d" 42)                           ; => "      42"
(format #f "~8,'0d" 42)                        ; => "00000042"

;; The @ modifier prints a sign for nonnegative numbers as well as negative
;; numbers. The : modifier groups digits with commas. They can be combined.

(format #f "~@d" 42)                           ; => "+42"
(format #f "~:d" 1234567)                      ; => "1,234,567"
(format #f "~:@d" 1234567)                     ; => "+1,234,567"


;;; 6. Real numbers
;;; ===============

;; ~f prints a real number in fixed-point notation. Exact numbers are first
;; converted to inexact numbers as with exact->inexact.

(format #f "~f" 3.14159)                       ; => "3.14159"
(format #f "~f" 1/3)                           ; => "0.3333333333333333"

;; The first parameter is a field width and the second is the number of
;; digits after the decimal point. The @ modifier prints a leading plus sign
;; for nonnegative numbers.

(format #f "~,3f" 3.14159)                     ; => "3.142"
(format #f "~10,2f" 3.14159)                   ; => "      3.14"
(format #f "~,2@f" 3.14159)                    ; => "+3.14"

;; ~e uses scientific notation. ~g chooses between fixed-point and
;; scientific notation based on the magnitude of the number.

(format #f "~e" 1e23)                          ; => "1.0e+23"
(format #f "~g" 3.14159)                       ; => "3.14159"
(format #f "~g" 1e23)                          ; => "1.0e+23"

;; ~$ uses monetary notation, with two digits after the decimal point by
;; default. The dollar sign itself is ordinary text when needed.

(format #f "~$" 1/3)                           ; => "0.33"
(format #f "$~$" 42.347)                       ; => "$42.35"


;;; 7. Characters
;;; =============

;; ~c writes a character directly, as with display. The @ modifier requests
;; the reader notation used by write.

(format #f "~c" #\a)                           ; => "a"
(format #f "~@c" #\a)                          ; => "#\\a"


;;; 8. Plural suffixes
;;; ==================

;; ~p consumes a numeric argument and inserts s unless the argument is 1.
;; The : modifier makes it reuse the preceding argument instead, which is
;; convenient when that argument has already been printed.

(format #f "~d cat~p" 1 1)                     ; => "1 cat"
(format #f "~d cat~p" 2 2)                     ; => "2 cats"
(format #f "~d cat~:p" 1)                      ; => "1 cat"
(format #f "~d cat~:p" 2)                      ; => "2 cats"

;; The @ modifier changes the suffix to y for 1 and ies otherwise. The
;; modifiers can be combined to reuse the preceding argument.

(format #f "~d penn~:@p" 1)                    ; => "1 penny"
(format #f "~d penn~:@p" 3)                    ; => "3 pennies"


;;; 9. Numbers in words and Roman numerals
;;; ======================================

;; Without a radix parameter, ~r prints an integer in English words.
;; The : modifier produces an ordinal, and the @ modifier produces Roman
;; numerals.

(format #f "~r" 2599)
;; => "two thousand five hundred ninety-nine"

(format #f "~:r" 99)                           ; => "ninety-ninth"
(format #f "~@r" 2599)                         ; => "MMDXCIX"


;;; 10. Case conversion
;;; ===================

;; ~( starts a case-conversion section and ~) ends it. Without modifiers,
;; the enclosed output is converted to lowercase. The : modifier capitalizes
;; words, @ capitalizes the first word, and :@ converts to uppercase.

(format #f "~(~a~)" "HeLLo")                   ; => "hello"
(format #f "~:(~a~)" "hello world")            ; => "Hello World"
(format #f "~@(~a~)" "hello WORLD")            ; => "Hello world"
(format #f "~:@(~a~)" "Hello")                 ; => "HELLO"


;;; 11. Conditional output
;;; ======================

;; ~[...~] uses a numeric argument to select one of the clauses separated
;; by ~;. A clause introduced by ~:; is used when no numbered clause matches.

(format #f "~[zero~;one~;many~]" 1)            ; => "one"
(format #f "~[zero~;one~:;many~]" 9)           ; => "many"

;; ~:[...~;...~] selects the first clause for #f and the second for any
;; other value.

(format #f "~:[no~;yes~]" #f)                  ; => "no"
(format #f "~:[no~;yes~]" 0)                   ; => "yes"

;; ~@[...~] processes its clause only when the next argument is true. A true
;; argument remains available to directives inside the clause.

(format #f "~@[value: ~a~]" 42)                ; => "value: 42"
(format #f "~@[value: ~a~]" #f)                ; => ""


;;; 12. Iteration over arguments
;;; ============================

;; ~{...~} processes its body repeatedly using the elements of a list.
;; ~^ stops iteration when no arguments remain, which is useful for
;; separators that should appear only between elements.

(format #f "~{~a~^, ~}" '(a b c))              ; => "a, b, c"
(format #f "~{~a~^, ~}" '())                   ; => ""

;; ~@{...~} iterates over the remaining arguments instead of taking a
;; single list argument.

(format #f "~@{~a~^, ~}" 'a 'b 'c)             ; => "a, b, c"


;;; 13. Indirect format strings
;;; ===========================

;; ~? takes a format string and a list of arguments from the current
;; argument list. This allows a format string to be supplied at run time.

(format #f "~?" "<~a>" '(42))                  ; => "<42>"

;; ~@? is similar, but takes the arguments for the indirect format string
;; from the remaining arguments rather than from a list.

(format #f "~@?" "<~a>" 42)                    ; => "<42>"


;;; 14. printf and fprintf
;;; ======================

;; printf is a wrapper for format with #t as its destination. It writes to
;; the current output port and returns an unspecified value.

(printf "~a: ~s~%" 'answer 42)                 ; prints: answer: 42

;; fprintf is a wrapper for format with an explicit textual output port.
;; As with format, get-output-string can retrieve text written to a string
;; output port.

(let ([p (open-output-string)])
  (fprintf p "~a=~a" 'answer 42)
  (get-output-string p))                       ; => "answer=42"


;;; Further reading
;;; ===============
;;;
;;; Chez Scheme Version 10 User's Guide, Section 9.13, Formatted Output:
;;;   https://cisco.github.io/ChezScheme/csug/io.html#g91
;;;
;;; Chez Scheme supports the Common Lisp format directives except those
;;; specific to the Common Lisp pretty printer. For the complete directive
;;; language, see Common Lisp HyperSpec Section 22.3:
;;;   https://www.lispworks.com/documentation/HyperSpec/Body/22_c.htm
