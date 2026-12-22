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
