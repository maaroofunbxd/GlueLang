# GlueLang vs Execline: Quick Comparison

## At a Glance

| Aspect | GlueLang | Execline |
|--------|----------|----------|
| **Stars** | ~100 | 173 |
| **Status** | ⚠️ Inactive (2022) | ✅ Active |
| **Language** | C++17 | C |
| **Code Size** | ~4,384 lines | ~5,370 lines |
| **Execution** | Fork/exec (resident interpreter) | Chain loading (no interpreter) |
| **Memory** | Moderate | Ultra-low |
| **Speed** | Slower | Faster |

---

## Execution Model

### GlueLang: Fork/Exec
```
Script → Parse → Fork → Exec → Wait → Next command
```
- ✅ Interpreter stays in memory
- ✅ Better error tracking
- ❌ Higher memory usage
- ❌ Slower startup

### Execline: Chain Loading
```
Script → Parse → Single argv[] → execve() → Commands chain
```
- ✅ No interpreter in memory
- ✅ Minimal memory footprint
- ✅ Faster execution
- ❌ Less error context

---

## Syntax Comparison

### Simple Pipeline

**GlueLang:**
```glue
import PATH
seq 1 5 >>= tac
```

**Execline:**
```execline
#!/command/execlineb
pipeline { seq 1 5 } { tac }
```

### Conditional Execution

**GlueLang:**
```glue
import PATH
test -f 'file.txt' >> cat 'file.txt' !> echo 'not found'
```

**Execline:**
```execline
#!/command/execlineb
if { test -f file.txt } { cat file.txt } echo "not found"
```

### Variables

**GlueLang:**
```glue
import PATH
str name = echo 'hello'
file data = seq 1 10
grep name data
```

**Execline:**
```execline
#!/command/execlineb
importas name name
export name
# Must use environment variables
```

---

## Feature Comparison

### Core Features

| Feature | GlueLang | Execline |
|---------|----------|----------|
| **Variables** | ✅ String & File | ❌ Environment only |
| **Procedures** | ✅ Yes (`proc`) | ❌ No |
| **Temp Files** | ✅ Automatic cleanup | ❌ Manual |
| **Error Messages** | ✅ Excellent (line/char) | ⚠️ Standard Unix |
| **Modules** | ✅ Import system | ⚠️ Limited |
| **Pipelines** | ✅ `>>=` operator | ✅ `pipeline` command |
| **Conditionals** | ✅ `>>`, `!>`, `?>` | ✅ `if`, `ifelse` |
| **Loops** | ✅ `while`, `foreach` | ✅ `forx`, `loopwhilex` |

### Advanced Features

| Feature | GlueLang | Execline |
|---------|----------|----------|
| **Background Jobs** | ✅ `&` with names | ✅ `&` |
| **Job Control** | ✅ `in.wait` | ⚠️ Limited |
| **Where Clauses** | ✅ Local scoping | ❌ No |
| **PATH Management** | ✅ Explicit imports | ⚠️ System PATH |
| **Structured Errors** | ✅ Exit codes 1-8 | ⚠️ Standard |

---

## Use Case Comparison

### Testing Unix Commands

**GlueLang:**
```glue
import PATH

proc test_grep = do
  file test_data = echo 'hello world\nfoo bar'
  grep 'hello' test_data
  # Automatic cleanup!

this.test_grep
```

**Execline:**
```execline
#!/command/execlineb
redirfd -w 1 /tmp/test echo "hello world"
redirfd -a 1 /tmp/test echo "foo bar"
grep hello /tmp/test
rm /tmp/test  # Manual cleanup
```

**Winner:** ✅ GlueLang (automatic cleanup, procedures)

### Modular Scripts

**GlueLang:**
```glue
# utils.glue
import PATH
proc count_lines = do
  file f = cat argv[1]
  wc -l f

# main.glue
import ./utils.glue as utils
utils.count_lines '/etc/passwd'
```

**Execline:**
```execline
# Must create separate executable files
# utils.execline
#!/command/execlineb
cat $1 | wc -l

# main.execline
#!/command/execlineb
utils.execline /etc/passwd
```

**Winner:** ✅ GlueLang (better modularity)

### Init Scripts / Process Supervisors

**GlueLang:**
```glue
import PATH
# More features than needed
# Higher memory overhead
```

**Execline:**
```execline
#!/command/execlineb
# Minimal, efficient
# Industry standard for s6/runit
```

**Winner:** ✅ Execline (purpose-built for this)

---

## Performance Comparison

### Memory Usage

| Component | GlueLang | Execline |
|-----------|----------|----------|
| **Interpreter** | ~few MB (resident) | 0 (chain loading) |
| **Per Command** | Fork overhead | Minimal (execve) |
| **Variables** | Heap allocated | Environment (shared) |
| **Total** | **Moderate** | **Ultra-low** |

**Winner:** ✅ Execline (much lower memory)

### Execution Speed

| Phase | GlueLang | Execline |
|-------|----------|----------|
| **Startup** | Slower (load binary) | Fast (no interpreter) |
| **Parse** | Every run | Once (into argv) |
| **Execution** | Fork + exec | Direct execve |
| **Overall** | **Slower** | **Faster** |

**Winner:** ✅ Execline (faster execution)

---

## Error Handling

### GlueLang Error Output
```
Execution error at line 3, char 1
    line3: grep pattern file.txt
           ^
    Command error
    process_level 0
    exit_status 2
    pid 95348
ERROR: 1
```

**Features:**
- ✅ Exact line/character location
- ✅ Process level tracking
- ✅ PID reporting
- ✅ Structured exit codes

### Execline Error Output
```
grep: file.txt: No such file or directory
```

**Features:**
- ⚠️ Standard Unix error
- ⚠️ Less context
- ⚠️ Standard exit codes

**Winner:** ✅ GlueLang (much better debugging)

---

## Ecosystem & Adoption

### GlueLang
- ❌ **Inactive** (last update 2022)
- ⚠️ **Limited adoption** (~100 stars)
- ✅ **Good documentation** (English + Japanese)
- ✅ **64 example files**
- ⚠️ **Small community**

### Execline
- ✅ **Active development**
- ✅ **Production use** (s6, runit init systems)
- ⚠️ **Less documentation**
- ✅ **Part of skarnet.org** ecosystem
- ⚠️ **Smaller community** (but active)

**Winner:** ✅ Execline (active, production-proven)

---

## Learning Curve

### GlueLang
- **Syntax:** Shell-like with operators (`>>=`, `>>`, `!>`, `?>`)
- **Learning:** Moderate (if you know bash)
- **Examples:** Many (64 files)
- **Documentation:** Good

### Execline
- **Syntax:** Block-based (`{ }` commands)
- **Learning:** Steeper (functional style)
- **Examples:** Fewer
- **Documentation:** Limited

**Winner:** ✅ GlueLang (more intuitive for bash users)

---

## When to Choose Which?

### Choose GlueLang If:
- ✅ You need **better error messages** (debugging)
- ✅ You use **many temporary files** (automatic cleanup)
- ✅ You need **variables and procedures** (modularity)
- ✅ You're **testing Unix commands** (your use case!)
- ✅ Scripts are **moderately complex**
- ✅ You prefer **shell-like syntax**

### Choose Execline If:
- ✅ You need **minimal memory** footprint
- ✅ You're writing **init/run scripts**
- ✅ You're using **s6/runit** (process supervisors)
- ✅ Scripts are **very simple**
- ✅ **Speed matters** more than features
- ✅ You need **production-proven** solution

### Choose Neither If:
- ❌ You need **interactive shell**
- ❌ You need **large ecosystem** (use Python/bash)
- ❌ You need **cross-platform** (Windows support)
- ❌ You need **active community** (use Nushell/Elvish)

---

## For Your Specific Use Case

### Testing Unix Commands + Modular Scripts

**GlueLang Advantages:**
- ✅ **Automatic temp files** (perfect for test data)
- ✅ **Better error messages** (easier debugging)
- ✅ **Procedures** (reusable test functions)
- ✅ **Variables** (define test data once)
- ✅ **Modularity** (import system)

**Execline Disadvantages:**
- ❌ **No procedures** (harder to modularize)
- ❌ **No variables** (must use environment)
- ❌ **Manual temp files** (more work)
- ❌ **Standard errors** (less helpful)

**Verdict:** ✅ **GlueLang is better for your use case**

---

## Summary Scorecard

| Category | GlueLang | Execline | Winner |
|----------|----------|----------|--------|
| **Memory Efficiency** | ⭐⭐ | ⭐⭐⭐⭐⭐ | Execline |
| **Execution Speed** | ⭐⭐ | ⭐⭐⭐⭐⭐ | Execline |
| **Error Messages** | ⭐⭐⭐⭐⭐ | ⭐⭐ | GlueLang |
| **Variables** | ⭐⭐⭐⭐⭐ | ⭐ | GlueLang |
| **Procedures** | ⭐⭐⭐⭐⭐ | ⭐ | GlueLang |
| **Temp Files** | ⭐⭐⭐⭐⭐ | ⭐⭐ | GlueLang |
| **Modularity** | ⭐⭐⭐⭐ | ⭐⭐ | GlueLang |
| **Syntax** | ⭐⭐⭐⭐ | ⭐⭐⭐ | GlueLang |
| **Documentation** | ⭐⭐⭐⭐ | ⭐⭐⭐ | GlueLang |
| **Adoption** | ⭐⭐ | ⭐⭐⭐ | Execline |
| **Activity** | ⭐ | ⭐⭐⭐⭐ | Execline |
| **Testing Use Case** | ⭐⭐⭐⭐⭐ | ⭐⭐ | **GlueLang** |

**Overall:** 
- **GlueLang:** Better for **features, testing, modularity**
- **Execline:** Better for **efficiency, production, init scripts**

**For Your Use Case:** ✅ **GlueLang wins 7-5**

---

## Final Recommendation

### For Testing & Modular Scripts:
**Use GlueLang** ✅

**Why:**
- Automatic temp files = perfect for testing
- Better error messages = easier debugging
- Procedures = easy modularity
- Variables = reusable test data

**Caveats:**
- Project is inactive (but stable)
- Higher memory usage (usually fine)
- Slower execution (usually fine)

### Alternative Consideration:
**Python** might be even better:
- Active ecosystem
- Testing frameworks (pytest)
- Better modularity (imports, packages)
- More maintainable long-term

**But if you want to use GlueLang:** It's a good fit for your needs! 🎯
