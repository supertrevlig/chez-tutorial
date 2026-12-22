# Programs

**A basic Chez top-level program**

```scheme
;; hello.ss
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
;; #!chezscheme enables Chez syntax such as square brackets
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

**Compiling a library and program in batch**

```bash
echo '(compile-library "my/helpers.ss")
      (compile-program "main.ss")' | scheme -q
```

**Running a compiled program with a library**

```bash
scheme --libdirs . --program main.so
```

**Compiling imported libraries automatically**

```scheme
;; compiles missing or stale imported libraries before compiling the program
(compile-imported-libraries #t)
(compile-program "main.ss")
```

**Compiling imported libraries automatically in batch**

```bash
echo '(compile-imported-libraries #t)
      (compile-program "main.ss")' | scheme -q
```

**Enabling automatic library compilation from the command line**

```bash
echo '(compile-program "main.ss")' | scheme -q --compile-imported-libraries
```
