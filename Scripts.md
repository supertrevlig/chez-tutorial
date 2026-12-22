# Chez Scheme Scripts

**A basic Chez script**

```scheme
;; hello.ss
(format #t "Hello, world!~%")
```

**Running a script**

```bash
scheme --script hello.ss
```

**Shebang lines**

```scheme
#!/usr/bin/env -S scheme --script
(format #t "Hello, world!~%")
```

**Executable scripts**

```bash
chmod +x hello.ss
./hello.ss
```

**Command-line arguments**

```scheme
;; args.ss
(format #t "script: ~a~%" (car (command-line)))
(for-each (lambda (arg)
            (format #t "arg: ~a~%" arg))
          (cdr (command-line)))
```

**Running with arguments**

```bash
scheme --script args.ss one two
```

**Environment variables**

```scheme
;; env.ss
(format #t "missing: ~a~%" (getenv "CHEZ_MISSING"))
(format #t "before: ~a~%" (getenv "CHEZ_TUTORIAL"))
(putenv "CHEZ_TUTORIAL" "hello")
(format #t "after: ~a~%" (getenv "CHEZ_TUTORIAL"))
```

**Running with an environment variable**

```bash
CHEZ_TUTORIAL=from-shell scheme --script env.ss
```

**The interaction environment**

```scheme
;; --script starts with all (chezscheme) bindings, so no import is needed
(define b (box 2))
(format #t "~a~%" (unbox b)) ; prints: 2
```

**Redefining top-level bindings**

```scheme
;; top-level definitions live in the interaction environment and can be redefined
(define x 2)
(define x 3)
(format #t "~a~%" x) ; prints: 3
```

**Compiling a script**

```scheme
;; compiles hello.ss to hello.so
(compile-script "hello.ss")
```

**Compiling in batch**

```bash
echo '(compile-script "hello.ss")' | scheme -q
```

**Running a compiled script**

```bash
scheme --script hello.so
```

**Running a compiled executable script**

```bash
./hello.so
```

**Using libraries in a script**

```scheme
;; script.ss
(import (chezscheme) (my helpers))

(format #t "~a~%" (helper 2))
```

**A library imported by the script**

```scheme
;; my/helpers.ss
(library (my helpers)
  (export helper)
  (import (chezscheme))
  (define (helper x)
    (+ x 3)))
```

**Running a script with a library**

```bash
scheme --libdirs . --script script.ss
```

**A script uses the interaction environment**

```scheme
;; script.ss
(format #t "Hello, world!~%")
```

**A top-level program declares its imports**

```scheme
;; program.ss
#!chezscheme
(import (chezscheme))
(format #t "Hello, world!~%")
```

**Running a script versus a program**

```bash
scheme --script script.ss
scheme --program program.ss
```
