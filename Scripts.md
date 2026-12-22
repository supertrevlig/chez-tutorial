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
