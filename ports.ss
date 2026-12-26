;;; Input and Output with Ports
;;;
;;; This tutorial introduces textual and binary ports in Chez Scheme. It
;;; covers in-memory ports, character and datum I/O, bytevector I/O,
;;; transcoders, port positions, closing, and file ports. The examples use
;;; in-memory data wherever possible; the file example removes its temporary
;;; file after use.
;;;
;;; A semicolon starts a comment that continues to the end of the line.
;;; This file uses the following conventions:
;;;
;;;   ; => value     the preceding expression evaluates to value
;;;   ; prints: ...  evaluation produces the indicated output
;;;
;;; No result is shown for output operations whose values are unspecified.


;;; 1. Ports and current ports
;;; ==========================

;; All input and output operations are performed through ports. A port is a
;; first-class object that identifies a position in a stream of data. It may
;; be an input port, an output port, or an input/output port.
;;
;; Textual ports read and write characters. Binary ports read and write
;; unsigned 8-bit bytes. The current input, output, and error ports are
;; textual ports initially connected to the corresponding standard streams.

(port? (current-output-port))                  ; => #t
(input-port? (current-input-port))             ; => #t
(output-port? (current-output-port))           ; => #t
(textual-port? (current-output-port))          ; => #t
(textual-port? (current-error-port))           ; => #t

;; input-port? and output-port? also recognize input/output ports.
;; Convenience operations such as read and display use the current input or
;; output port when no explicit port argument is supplied.


;;; 2. Reading characters and strings
;;; =================================

;; The Chez-specific open-input-string procedure creates a textual input
;; port that draws characters from a string. String ports do not hold
;; operating-system resources and need not be closed.

;; lookahead-char returns the next character without consuming it. get-char
;; returns and consumes the next character. At end of input, these operations
;; return the special eof object, which can be recognized with eof-object?.

(let ([p (open-input-string "ab")])
  (let* ([a (lookahead-char p)]
         [b (get-char p)]
         [c (get-char p)]
         [end (get-char p)])
    (list a b c (eof-object? end))))           ; => (#\a #\a #\b #t)

;; get-string-n reads up to n characters. get-string-all reads all remaining
;; characters. Both return the eof object when already at end of input.

(let ([p (open-input-string "abcdef")])
  (list (get-string-n p 2)
        (get-string-all p)
        (eof-object? (get-string-all p))))     ; => ("ab" "cdef" #t)

;; get-line reads through the next line-feed character and returns the line
;; without that line feed.

(let ([p (open-input-string "one\ntwo\n")])
  (let* ([a (get-line p)]
         [b (get-line p)]
         [end (get-line p)])
    (list a b (eof-object? end))))             ; => ("one" "two" #t)

;; port-eof? reports whether an input port is at end of input without
;; consuming another character or byte.

(let ([p (open-input-string "x")])
  (get-char p)
  (port-eof? p))                               ; => #t


;;; 3. Reading Scheme data
;;; ======================

;; get-datum reads one external representation of a Scheme datum. It skips
;; whitespace and comments, constructs the corresponding object, and returns
;; the eof object if no datum remains.

(let ([p (open-input-string "42 (a b) \"text\"")])
  (list (get-datum p)
        (get-datum p)
        (get-datum p)
        (eof-object? (get-datum p))))          ; => (42 (a b) "text" #t)

;; read is the convenience equivalent of get-datum. Its port argument is
;; optional and defaults to the current input port.

(let ([p (open-input-string "(a b) 42")])
  (list (read p) (read p)))                     ; => ((a b) 42)


;;; 4. Writing characters, strings, and data
;;; ========================================

;; The Chez-specific open-output-string procedure creates a textual output
;; port that accumulates characters in a string. put-string writes a string,
;; and put-char writes one character.

(let ([p (open-output-string)])
  (put-string p "abc")
  (put-char p #\!)
  (get-output-string p))                       ; => "abc!"

;; get-output-string returns the accumulated string and resets the port.
;; Subsequent output is accumulated in a fresh string.

(let ([p (open-output-string)])
  (put-string p "first")
  (let ([first (get-output-string p)])
    (put-string p "second")
    (list first (get-output-string p))))       ; => ("first" "second")

;; put-datum writes the external representation of a Scheme datum. write is
;; its convenience counterpart with the arguments reversed. display instead
;; writes strings and characters directly, without their reader syntax.

(let ([p (open-output-string)])
  (put-datum p '(a "b"))
  (get-output-string p))                       ; => "(a \"b\")"

(let ([p (open-output-string)])
  (write "hello" p)
  (display #\space p)
  (display "hello" p)
  (newline p)
  (get-output-string p))                       ; => "\"hello\" hello\n"

;; R6RS also provides open-string-input-port and open-string-output-port.
;; The latter returns two values: the port and a procedure that extracts and
;; resets the accumulated string.

(let-values ([(p extract) (open-string-output-port)])
  (put-string p "standard")
  (extract))                                   ; => "standard"


;;; 5. Capturing current-port I/O
;;; =============================

;; with-input-from-string and with-output-to-string are Chez conveniences.
;; They temporarily replace the current input or output port while calling
;; a zero-argument procedure.

(with-input-from-string "(a b) 3"
  (lambda ()
    (list (read) (read))))                     ; => ((a b) 3)

;; with-output-to-string returns the captured text rather than the values
;; returned by its procedure.

(with-output-to-string
  (lambda ()
    (display "Hello")
    (write '(1 2))))                           ; => "Hello(1 2)"


;;; 6. Binary ports
;;; ===============

;; open-bytevector-input-port creates a binary input port without a
;; transcoder. get-u8 reads one byte, lookahead-u8 examines one without
;; consuming it, and get-bytevector-all reads all remaining bytes.

(let ([p (open-bytevector-input-port #vu8(1 2 3))])
  (list (lookahead-u8 p)
        (get-u8 p)
        (get-bytevector-all p)
        (eof-object? (get-u8 p))))             ; => (1 1 #vu8(2 3) #t)

(binary-port? (open-bytevector-input-port #vu8())) ; => #t

;; get-bytevector-n reads up to a requested number of bytes.

(let ([p (open-bytevector-input-port #vu8(1 2 3 4))])
  (list (get-bytevector-n p 3)
        (get-bytevector-all p)))               ; => (#vu8(1 2 3) #vu8(4))

;; open-bytevector-output-port returns a binary output port and an extraction
;; procedure. put-u8 writes one byte, and put-bytevector writes a sequence.

(let-values ([(p extract) (open-bytevector-output-port)])
  (put-u8 p 65)
  (put-bytevector p #vu8(66 67))
  (extract))                                   ; => #vu8(65 66 67)

;; call-with-bytevector-output-port packages the same pattern: it calls a
;; procedure with a port and returns the accumulated bytes.

(call-with-bytevector-output-port
  (lambda (p)
    (put-bytevector p #vu8(0 1 255))))         ; => #vu8(0 1 255)


;;; 7. Transcoders
;;; ==============

;; A transcoder describes how a textual port converts between characters and
;; bytes. It encapsulates a codec, an end-of-line style, and an error-handling
;; mode. Standard codecs include UTF-8, UTF-16, and Latin-1.
;;
;; Supplying a transcoder to open-bytevector-input-port or
;; open-bytevector-output-port produces a textual port instead of a binary
;; port. The bytes below are the UTF-8 encoding of "AλB".

(let ([p (open-bytevector-input-port
           #vu8(65 206 187 66)
           (make-transcoder (utf-8-codec)))])
  (list (textual-port? p)
        (get-string-all p)))                   ; => (#t "AλB")

;; In the output direction, characters are encoded into the corresponding
;; bytes before being accumulated.

(let-values ([(p extract)
              (open-bytevector-output-port
                (make-transcoder (utf-8-codec)))])
  (put-string p "AλB")
  (extract))                                   ; => #vu8(65 206 187 66)

;; transcoded-port can also wrap an existing binary port. Creating the
;; textual port closes the original binary port, while the underlying byte
;; stream remains open until the textual port is closed.


;;; 8. Port positions
;;; =================

;; A port may support queries and changes to its current position. For a
;; binary port, a position is an exact byte displacement from the start of
;; the stream. For a textual port, its representation is unspecified; use a
;; saved position only with the port from which it was obtained.

(let ([p (open-bytevector-input-port #vu8(10 20 30))])
  (get-u8 p)
  (let ([pos (port-position p)])
    (get-u8 p)
    (set-port-position! p pos)
    (list pos
          (get-u8 p)
          (port-has-port-position? p)
          (port-has-set-port-position!? p))))  ; => (1 20 #t #t)


;;; 9. Closing and flushing ports
;;; =============================

;; close-port flushes buffered output and closes the port. Once closed, a
;; port cannot be used for further input or output. Closing an already closed
;; port has no effect.

(let ([p (open-output-string)])
  (close-port p)
  (port-closed? p))                            ; => #t

;; String and bytevector ports require no operating-system cleanup, but file
;; ports should be closed explicitly. call-with-port closes its port after
;; the supplied procedure returns normally.

(let ([p (open-input-string "x")])
  (list (call-with-port p get-char)
        (port-closed? p)))                     ; => (#\x #t)

;; flush-output-port immediately sends buffered output to the underlying
;; stream. Buffer modes include block, line, and none; closing an output port
;; also flushes it.

(let ([p (open-output-string)])
  (put-string p "buffered")
  (flush-output-port p)
  (get-output-string p))                       ; => "buffered"


;;; 10. File ports
;;; ==============

;; open-input-file and open-output-file create textual file ports.
;; call-with-input-file and call-with-output-file open a file, pass its port
;; to a procedure, and close it after that procedure returns normally.
;; with-input-from-file and with-output-to-file additionally redirect the
;; corresponding current port during a thunk.
;;
;; The example below writes two datums and reads them back. It refuses to
;; overwrite an existing file and uses dynamic-wind to remove its temporary
;; file even if evaluation exits abnormally.

(let ([path "chez-scheme-ports-tutorial.tmp"])
  (when (file-exists? path)
    (error 'ports-tutorial "refusing to overwrite an existing file" path))
  (dynamic-wind
    (lambda () #t)
    (lambda ()
      (call-with-output-file path
        (lambda (p)
          (display "(a b) 42" p)
          (newline p)))
      (call-with-input-file path
        (lambda (p)
          (list (read p) (read p)))))
    (lambda ()
      (when (file-exists? path)
        (delete-file path)))))                 ; => ((a b) 42)

;; open-file-input-port and open-file-output-port provide the lower-level
;; R6RS interface. Without a transcoder they create binary ports; with one
;; they create textual ports. File options control creation and truncation,
;; and buffer-mode selects the buffering policy.
;;
;; With default file options, opening an existing file for output raises an
;; exception. no-fail permits an existing file to be opened and truncated,
;; no-create prevents file creation, and no-truncate preserves existing
;; contents when combined with no-fail.
;;
;; Typical forms are:
;;
;;   (open-file-input-port path
;;     (file-options) (buffer-mode block) (native-transcoder))
;;
;;   (open-file-output-port path
;;     (file-options no-fail) (buffer-mode block) (native-transcoder))


;;; Further reading
;;; ===============
;;;
;;; The Scheme Programming Language, Chapter 7, Input and Output:
;;;   https://www.scheme.com/tspl4/io.html
;;;
;;; Chez Scheme Version 10 User's Guide, Chapter 9, Input/Output Operations:
;;;   https://cisco.github.io/ChezScheme/csug/io.html
;;;
;;; Chez generic ports and R6RS custom ports allow programs to define their
;;; own character and byte streams through read, write, position, and close
;;; callbacks. Their construction is described in the references above.
