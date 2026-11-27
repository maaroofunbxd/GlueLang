# Execline vs GlueLang: Detailed Comparison

## Executive Summary

Both **Execline** and **GlueLang** are non-interactive shell scripting languages with similar philosophies, but they take **fundamentally different approaches** to execution. Execline uses **chain loading** (execve), while GlueLang uses **fork/exec** with a resident interpreter.

---

## Core Philosophy Comparison

### Execline
> "An interpreter-less scripting language. It reads a script, turns it into a single command line, and executes into that command line."

**Key Points:**
- No resident interpreter
- Chain loading (Bernstein chaining)
- Minimal memory footprint
- Each command executes into the next

### GlueLang
> "Shell scripting languages exist for description of process handling. It is not for implementing program in a process."

**Key Points:**
- Resident interpreter (C++ program)
- Fork/exec model
- Better error messages
- More features (variables, procedures, etc.)

---

## Architecture Comparison

### Execution Model

#### Execline: Chain Loading
```
Script → Parse → Single argv[] → execve() → Command chain
```
- Script parsed once into argv
- Commands execute into each other via execve()
- No interpreter stays in memory
- Minimal RAM usage

#### GlueLang: Fork/Exec
```
Script → Parse → Fork → Exec → Wait → Next command
```
- Interpreter stays resident
- Each command forks a new process
- Parent waits for child
- More RAM usage

### Code Size

| Metric | Execline | GlueLang |
|--------|----------|----------|
| **Source Lines** | ~5,370 | ~4,384 |
| **Implementation** | C | C++17 |
| **Complexity** | Moderate | Moderate |
| **Binary Size** | Small | Larger |

---

## Feature Comparison

### 1. Syntax

#### Execline
```execline
#!/command/execlineb
foreground { echo 1 } echo 2
if { test -f file } { cat file } echo "not found"
```

**Characteristics:**
- Block-based syntax `{ }`
- Commands take blocks as arguments
- Functional composition
- No variables (uses environment)

#### GlueLang
```glue
import PATH
seq 1 5 >>= tac
str s = echo 'hello'
file f = seq 10
```

**Characteristics:**
- Pipeline operators `>>=`, `>>`, `?>`, `!>`
- Variables (`str`, `file`)
- Procedures (`proc`)
- More traditional shell-like

### 2. Variables

#### Execline
- ❌ **No variables** (uses environment variables)
- ✅ Environment variable access
- ✅ Command substitution

#### GlueLang
- ✅ **String variables** (`str`)
- ✅ **File variables** (`file`)
- ✅ **Automatic cleanup** of file variables
- ✅ **Scoped variables** (`where` clauses)

**Winner:** GlueLang (more powerful)

### 3. Error Handling

#### Execline
- Standard Unix exit codes
- Commands handle their own errors
- No special error reporting

#### GlueLang
- ✅ **Structured exit codes** (1-8, 128+)
- ✅ **Detailed error messages** with line/char
- ✅ **Process level tracking**
- ✅ **PID reporting**

**Winner:** GlueLang (much better)

### 4. Temporary Files

#### Execline
- Manual management
- Use `/tmp` or environment
- No automatic cleanup

#### GlueLang
- ✅ **Automatic temporary files** (`file` variables)
- ✅ **Automatic cleanup** on script exit
- ✅ **Scoped to procedures**

**Winner:** GlueLang (major advantage)

### 5. Process Orchestration

#### Execline
- Chain loading (sequential)
- Background processes via `&`
- Process groups supported

#### GlueLang
- ✅ **Pipelines** (`>>=`)
- ✅ **Conditional execution** (`>>`, `!>`, `?>`)
- ✅ **Background jobs** (`&`)
- ✅ **Job control** (`in.wait`)

**Winner:** GlueLang (more features)

### 6. Procedures/Functions

#### Execline
- ❌ No procedures
- Use external scripts
- Or use `execlineb` blocks

#### GlueLang
- ✅ **Procedures** (`proc`)
- ✅ **Arguments** (`argv[1]`, etc.)
- ✅ **Scoped execution**

**Winner:** GlueLang

### 7. PATH Management

#### Execline
- Uses system PATH
- No explicit path management

#### GlueLang
- ✅ **Explicit imports** (`import PATH`, `import /bin/ as b`)
- ✅ **Prevents surprises**
- ✅ **More portable**

**Winner:** GlueLang

---

## Use Case Comparison

### Execline Best For:
1. ✅ **Very small scripts** (init scripts, run scripts)
2. ✅ **Low memory environments** (embedded systems)
3. ✅ **Process supervisor scripts** (s6, runit)
4. ✅ **Simple sequential commands**
5. ✅ **When minimal footprint matters**

### GlueLang Best For:
1. ✅ **Complex pipelines** with many commands
2. ✅ **Scripts needing temporary files**
3. ✅ **When error messages matter** (debugging)
4. ✅ **Educational purposes** (teaching Unix)
5. ✅ **Scripts with variables and procedures**

---

## Performance Comparison

### Memory Usage

| Aspect | Execline | GlueLang |
|--------|----------|----------|
| **Interpreter** | None (chain loading) | Resident (~few MB) |
| **Per Command** | Minimal (execve overhead) | Fork overhead |
| **Variables** | Environment (shared) | Heap allocated |
| **Total** | **Very Low** | **Moderate** |

**Winner:** Execline (much lower memory)

### Execution Speed

| Aspect | Execline | GlueLang |
|--------|----------|----------|
| **Parse Time** | Once (into argv) | Every run |
| **Startup** | Fast (no interpreter) | Slower (load binary) |
| **Command Execution** | Direct execve | Fork + exec |
| **Overall** | **Faster** | **Slower** |

**Winner:** Execline (faster execution)

---

## Code Examples Comparison

### Simple Pipeline

#### Execline
```execline
#!/command/execlineb
pipeline { cat /etc/passwd } { grep root } { cut -d: -f1 }
```
- Uses `pipeline` command with blocks
- Block-based syntax
- Or can use standard Unix pipes in some contexts

#### GlueLang
```glue
import PATH
cat /etc/passwd >>= grep root >>= cut -d: -f1
```
- Uses `>>=` operator
- More shell-like syntax
- More intuitive for bash users

### Conditional Execution

#### Execline
```execline
#!/command/execlineb
if { test -f file.txt } { cat file.txt } echo "not found"
```
- Block-based conditionals
- Functional style

#### GlueLang
```glue
import PATH
test -f 'file.txt' >> cat 'file.txt' !> echo 'not found'
```
- Operator-based (`>>`, `!>`)
- More shell-like

### Temporary Files

#### Execline
```execline
#!/command/execlineb
redirfd -w 1 /tmp/out.txt seq 1 10
cat /tmp/out.txt
# Manual cleanup needed
rm /tmp/out.txt
```

#### GlueLang
```glue
import PATH
file f = seq 1 10
cat f
# Automatic cleanup!
```

**Winner:** GlueLang (automatic cleanup)

### Real-World Example: Shell Wrapper

#### Execline (from examples)
```execline
#!/bin/execlineb -S0
backtick -n defaulthome
{
  if -nt
  {
    backtick -n defaultuser { id -un }
    importas -u defaultuser defaultuser
    importas -D $defaultuser USER USER
    redirfd -w 2 /dev/null
    homeof ${USER}
  }
  s6-echo /
}
importas -u defaulthome defaulthome
importas -D $defaulthome HOME HOME
tryexec { ${HOME}/.execline-shell $@ }
/bin/sh $@
```

**Characteristics:**
- Block-based composition
- Uses `backtick` for command substitution
- Uses `importas` for environment variables
- Functional style

#### GlueLang Equivalent
```glue
import PATH
str defaultuser = id -un
str USER = echo defaultuser
str defaulthome = test -n USER ?> homeof USER !> echo '/'
str HOME = echo defaulthome
test -f '${HOME}/.execline-shell' >> exec '${HOME}/.execline-shell' argv[1] argv[2] !> exec '/bin/sh' argv[1] argv[2]
```

**Characteristics:**
- Variable-based
- More readable (for bash users)
- Automatic cleanup
- Better error messages

---

## Ecosystem & Adoption

### Execline
- ✅ **Active development**
- ✅ **Used in production** (s6, runit)
- ✅ **Part of skarnet.org** ecosystem
- ⚠️ **Smaller community**
- ⚠️ **Less documentation**

### GlueLang
- ❌ **Inactive** (last update 2022)
- ⚠️ **Limited adoption**
- ⚠️ **Small community**
- ✅ **Better documentation** (English + Japanese)
- ✅ **More examples** (64 example files)

---

## Strengths & Weaknesses

### Execline Strengths
1. ✅ **Ultra-low memory** footprint
2. ✅ **Fast execution** (no interpreter)
3. ✅ **Simple design** (easy to understand)
4. ✅ **Production-proven** (used in init systems)
5. ✅ **Active development**

### Execline Weaknesses
1. ❌ **No variables** (must use environment)
2. ❌ **No procedures** (must use external scripts)
3. ❌ **Less intuitive** syntax (block-based)
4. ❌ **No error messages** (standard Unix)
5. ❌ **Manual temp file** management

### GlueLang Strengths
1. ✅ **Better error messages** (detailed diagnostics)
2. ✅ **Automatic temp files** (cleanup)
3. ✅ **Variables and procedures** (more features)
4. ✅ **More intuitive** (shell-like syntax)
5. ✅ **Better for complex** scripts

### GlueLang Weaknesses
1. ❌ **Higher memory** usage (resident interpreter)
2. ❌ **Slower startup** (must load binary)
3. ❌ **Inactive project** (no updates)
4. ❌ **Larger codebase** (more complex)
5. ❌ **Less adoption** (smaller community)

---

## When to Choose Which?

### Choose Execline If:
- ✅ You need **minimal memory** footprint
- ✅ You're writing **init/run scripts**
- ✅ You're using **s6/runit** (process supervisors)
- ✅ Scripts are **very simple**
- ✅ **Speed matters** more than features

### Choose GlueLang If:
- ✅ You need **better error messages** (debugging)
- ✅ You use **many temporary files**
- ✅ You need **variables and procedures**
- ✅ Scripts are **moderately complex**
- ✅ **Features matter** more than speed

### Choose Neither If:
- ❌ You need **interactive shell**
- ❌ You need **large ecosystem** (use Python/bash)
- ❌ You need **cross-platform** (Windows support)
- ❌ You need **active community** (use Nushell/Elvish)

---

## Verdict

### Most Similar Projects
Both share:
- ✅ Non-interactive scripting focus
- ✅ Process orchestration emphasis
- ✅ Simpler than bash
- ✅ Unix philosophy

### Key Difference
**Execline:** Minimalist, chain-loading, ultra-efficient
**GlueLang:** Feature-rich, fork/exec, better error handling

### Recommendation

**For your use case** (Python script orchestration):
- **Neither** is ideal - bash or Python would be better
- If forced to choose: **GlueLang** (better error messages help debugging)

**For init scripts:**
- **Execline** (industry standard for process supervisors)

**For complex scripting:**
- **GlueLang** (if you can accept inactive project)
- Or consider **Nushell/Elvish** (more active alternatives)

---

## Summary Table

| Feature | Execline | GlueLang | Winner |
|---------|----------|----------|--------|
| **Memory Usage** | Ultra-low | Moderate | Execline |
| **Execution Speed** | Fast | Slower | Execline |
| **Error Messages** | Standard | Excellent | GlueLang |
| **Variables** | None | Yes | GlueLang |
| **Temp Files** | Manual | Automatic | GlueLang |
| **Procedures** | No | Yes | GlueLang |
| **Syntax** | Block-based | Operator-based | Tie |
| **Documentation** | Limited | Good | GlueLang |
| **Adoption** | Production | Limited | Execline |
| **Activity** | Active | Inactive | Execline |
| **Complexity** | Simple | Moderate | Execline |

**Overall:** Execline wins on **efficiency**, GlueLang wins on **features**.
