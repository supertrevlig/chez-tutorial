# Programs

**A basic Chez top-level program**

```scheme
;; hello.ss
;; #!chezscheme enables Chez syntax such as square brackets
#!chezscheme
(import (chezscheme))
(format #t "Hello, world!~%")
```

**Running a program**

```bash
scheme --program hello.ss
```

**Shebang lines**

```scheme
#!/usr/bin/env -S scheme --program
#!chezscheme
(import (chezscheme))
(format #t "Hello, world!~%")
```

**Executable programs**

```bash
chmod +x hello.ss
./hello.ss
```

**The program environment**

```scheme
;; env.ss
;; the program sees only its own definitions and explicit imports
#!chezscheme
(import (chezscheme))

(define x 2)
(format #t "~a~%" (+ x 3)) ; prints: 5
```

**Chez imports and syntax**

```scheme
;; chez-syntax.ss
#!chezscheme
(import (chezscheme))

(define b [box 2])
(format #t "~a~%" (unbox b)) ; prints: 2
```

**R6RS imports**

```scheme
;; r6rs.ss
#!r6rs
(import (rnrs))
(display "Hello, world!")
(newline)
```

**Program-scoped definitions**

```scheme
;; scope.ss
;; definitions belong to the program, not an interaction environment
#!chezscheme
(import (chezscheme))

(define x 2)
(define (add-x y)
  (+ x y))

(format #t "~a~%" (add-x 3)) ; prints: 5
```

**Compiling a program**

```scheme
;; compiles hello.ss to hello.so and preserves the shebang line
(compile-program "hello.ss")
```

**Compiling in batch**

```bash
echo '(compile-program "hello.ss")' | scheme -q
```

**Running a compiled program**

```bash
scheme --program hello.so
```

**Running a compiled executable program**

```bash
./hello.so
```

**Using libraries in a program**

```scheme
;; main.ss
#!chezscheme
(import (chezscheme) (my helpers))

(format #t "~a~%" (helper 2))
```

**A library imported by the program**

```scheme
;; my/helpers.ss
(library (my helpers)
  (export helper)
  (import (chezscheme))
  (define (helper x)
    (+ x 3)))
```

**Running a program with a library**

```bash
scheme --libdirs . --program main.ss
```

**Compiling a library and program**

```scheme
;; compiles my/helpers.ss to my/helpers.so
(compile-library "my/helpers.ss")

;; compiles main.ss to main.so; the imported library must be compiled first
(compile-program "main.ss")
```

```bash
echo '(compile-library "my/helpers.ss")
      (compile-program "main.ss")' | scheme -q
```

**Compiling imported libraries automatically**

```scheme
;; compiles missing or stale imported libraries before compiling the program
(compile-imported-libraries #t)
(compile-program "main.ss")
```

```bash
echo '(compile-imported-libraries #t)
      (compile-program "main.ss")' | scheme -q

echo '(compile-program "main.ss")' | scheme -q --compile-imported-libraries
```

**Running a compiled program with a library**

```bash
scheme --libdirs . --program main.so
```

**Compiling a whole program**

```scheme
;; generate wpo files alongside the object files
(generate-wpo-files #t)
(compile-library "my/helpers.ss")
(compile-program "main.ss")

;; incorporate the program and library wpo files into one optimized object file
(compile-whole-program "main.wpo" "main-whole.so")
```

```bash
echo '(generate-wpo-files #t)
      (compile-library "my/helpers.ss")
      (compile-program "main.ss")
      (compile-whole-program "main.wpo" "main-whole.so")' | scheme -q
```

**Combining whole-program optimization with automatic library compilation**

```scheme
;; generate wpo files for automatically compiled libraries too
(generate-wpo-files #t)
(compile-imported-libraries #t)
(compile-program "main.ss")

;; my/helpers.wpo is now available for incorporation
(compile-whole-program "main.wpo" "main-whole.so")
```

```bash
echo '(generate-wpo-files #t)
      (compile-imported-libraries #t)
      (compile-program "main.ss")
      (compile-whole-program "main.wpo" "main-whole.so")' | scheme -q
```

**Running a compiled whole program**

```bash
scheme --program main-whole.so
```

**Packaging a program with a boot file**

```scheme
;; boot.ss
#!chezscheme
(import (chezscheme))

(suppress-greeting #t)

(scheme-start
  (lambda args
    (format #t "Hello, world!~%")))
```

```scheme
;; compile boot.ss to boot.so and package it as hello.boot
(compile-program "boot.ss")
(make-boot-file "hello.boot" '("petite") "boot.so")
```

```bash
echo '(compile-program "boot.ss")
      (make-boot-file "hello.boot" (quote ("petite")) "boot.so")' | scheme -q
```

**Running a boot file**

```bash
scheme -b ./hello.boot
```

**Running a boot file as an executable**

```bash
cp -f "$(command -v petite)" ./hello
chmod +x ./hello
SCHEMEHEAPDIRS=".:$(dirname "$(readlink -f "$(command -v petite)")")" ./hello
```

**Packaging a program with a library and a boot file**

```scheme
;; my/app.ss
(library (my app)
  (export main)
  (import (chezscheme))

  (define (main args)
    (format #t "Hello, world!~%")))
```

```scheme
;; boot.ss
#!chezscheme
(import (chezscheme) (my app))

(suppress-greeting #t)

(scheme-start
  (lambda args
    (main args)))
```

```scheme
;; generate wpo files, compile the application, and package it as hello.boot
(generate-wpo-files #t)
(compile-imported-libraries #t)
(compile-program "boot.ss")
(compile-whole-program "boot.wpo" "boot-whole.so")
(make-boot-file "hello.boot" '("petite") "boot-whole.so")
```

```bash
echo '(generate-wpo-files #t)
      (compile-imported-libraries #t)
      (compile-program "boot.ss")
      (compile-whole-program "boot.wpo" "boot-whole.so")
      (make-boot-file "hello.boot" (quote ("petite")) "boot-whole.so")' | scheme -q
```

**Running a library-backed boot file**

```bash
scheme -b ./hello.boot
```
