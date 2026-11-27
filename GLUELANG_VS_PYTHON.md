# GlueLang vs Python: Testing & Modular Scripts Comparison

## Your Use Case
1. **Testing different Unix commands**
2. **Making modular scripts** for reuse

---

## At a Glance

| Aspect | GlueLang | Python |
|--------|----------|--------|
| **Language Type** | Shell scripting | General-purpose |
| **Status** | ⚠️ Inactive (2022) | ✅ Very Active |
| **Ecosystem** | ⚠️ Limited | ✅ Huge (PyPI) |
| **Learning Curve** | Moderate | Moderate |
| **Adoption** | ~100 stars | Millions of users |
| **Documentation** | Good | Excellent |

---

## Feature Comparison

### 1. Testing Unix Commands

#### GlueLang Approach:
```glue
import PATH

proc test_grep = do
  file test_data = echo 'hello world\nfoo bar'
  grep 'hello' test_data
  # Automatic cleanup!

this.test_grep
```

**Pros:**
- ✅ Automatic temp file cleanup
- ✅ Better error messages (line/char)
- ✅ Shell-like syntax

**Cons:**
- ❌ Limited testing frameworks
- ❌ No assertions/expectations
- ❌ Must write custom test runners

#### Python Approach:
```python
import subprocess
import tempfile
import os

def test_grep():
    with tempfile.NamedTemporaryFile(mode='w', delete=False) as f:
        f.write('hello world\nfoo bar')
        temp_file = f.name
    
    try:
        result = subprocess.run(
            ['grep', 'hello', temp_file],
            capture_output=True,
            text=True
        )
        assert result.stdout == 'hello world\n'
        print("PASS")
    finally:
        os.unlink(temp_file)

test_grep()
```

**Or with pytest:**
```python
import subprocess
import pytest

def test_grep():
    result = subprocess.run(
        ['grep', 'hello', 'test_data.txt'],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert 'hello' in result.stdout

# Run: pytest test_grep.py
```

**Pros:**
- ✅ **pytest** framework (industry standard)
- ✅ **Assertions** built-in
- ✅ **Fixtures** for test data
- ✅ **Test discovery** automatic
- ✅ **Coverage** tools available
- ✅ **Mocking** support

**Cons:**
- ⚠️ Manual temp file cleanup (but `with` statements help)
- ⚠️ More verbose for simple commands

**Winner:** ✅ **Python** (pytest is huge advantage)

---

### 2. Modular Scripts

#### GlueLang Approach:
```glue
# utils.glue
import PATH

proc count_lines = do
  file f = cat argv[1]
  wc -l f

proc find_pattern = do
  str pattern = echo argv[1]
  file f = cat argv[2]
  grep pattern f

# main.glue
import ./utils.glue as utils
utils.count_lines '/etc/passwd'
utils.find_pattern 'root' '/etc/passwd'
```

**Pros:**
- ✅ Simple import system
- ✅ Procedures are easy to define
- ✅ Shell-like syntax

**Cons:**
- ❌ Limited module system
- ❌ No packages/namespaces
- ❌ No versioning
- ❌ No dependency management

#### Python Approach:
```python
# utils.py
import subprocess

def count_lines(filename):
    result = subprocess.run(
        ['wc', '-l', filename],
        capture_output=True,
        text=True
    )
    return result.stdout.strip()

def find_pattern(pattern, filename):
    result = subprocess.run(
        ['grep', pattern, filename],
        capture_output=True,
        text=True
    )
    return result.stdout

# main.py
from utils import count_lines, find_pattern

print(count_lines('/etc/passwd'))
print(find_pattern('root', '/etc/passwd'))
```

**Or with packages:**
```python
# mypackage/utils.py
def count_lines(filename): ...

# mypackage/text.py  
def find_pattern(pattern, filename): ...

# main.py
from mypackage.utils import count_lines
from mypackage.text import find_pattern
```

**Pros:**
- ✅ **Full module system** (imports, packages)
- ✅ **Namespace management**
- ✅ **Versioning** (semver)
- ✅ **Dependency management** (pip, poetry)
- ✅ **Package distribution** (PyPI)
- ✅ **Type hints** (mypy)
- ✅ **Documentation** (docstrings, Sphinx)

**Cons:**
- ⚠️ More verbose syntax

**Winner:** ✅ **Python** (much better modularity)

---

### 3. Command Execution

#### GlueLang:
```glue
import PATH
grep 'pattern' file.txt
cut -d: -f1 file.txt
sort file.txt
```

**Pros:**
- ✅ Very concise
- ✅ Natural shell syntax
- ✅ Direct command execution

**Cons:**
- ❌ Limited control over execution
- ❌ Hard to handle errors programmatically
- ❌ No async support

#### Python:
```python
import subprocess

# Simple
subprocess.run(['grep', 'pattern', 'file.txt'])

# With control
result = subprocess.run(
    ['grep', 'pattern', 'file.txt'],
    capture_output=True,
    text=True,
    check=True  # Raise on error
)

# Async
import asyncio
async def run_command():
    proc = await asyncio.create_subprocess_exec(
        'grep', 'pattern', 'file.txt',
        stdout=asyncio.subprocess.PIPE
    )
    stdout, _ = await proc.communicate()
```

**Pros:**
- ✅ **Full control** (stdin, stdout, stderr)
- ✅ **Error handling** (exceptions)
- ✅ **Async support** (asyncio)
- ✅ **Process management** (Popen)
- ✅ **Timeout support**
- ✅ **Environment control**

**Cons:**
- ⚠️ More verbose

**Winner:** ✅ **Python** (more control, async support)

---

### 4. Error Handling

#### GlueLang:
```glue
import PATH

grep 'pattern' file.txt
# Error output:
# Execution error at line 3, char 1
#     line3: grep pattern file.txt
#            ^
#     Command error
#     process_level 0
#     exit_status 2
#     pid 95348
# ERROR: 1
```

**Pros:**
- ✅ Excellent error messages
- ✅ Line/character location
- ✅ Process tracking

**Cons:**
- ❌ Script stops on error (fail-fast)
- ❌ Hard to handle errors programmatically
- ❌ No exception handling

#### Python:
```python
import subprocess

try:
    result = subprocess.run(
        ['grep', 'pattern', 'file.txt'],
        capture_output=True,
        text=True,
        check=True
    )
    print(result.stdout)
except subprocess.CalledProcessError as e:
    print(f"Command failed: {e}")
    print(f"Return code: {e.returncode}")
    print(f"Output: {e.stdout}")
    print(f"Error: {e.stderr}")
except FileNotFoundError:
    print("Command not found")
except Exception as e:
    print(f"Unexpected error: {e}")
```

**Pros:**
- ✅ **Exception handling** (try/except)
- ✅ **Error recovery** possible
- ✅ **Custom error types**
- ✅ **Error logging** (logging module)
- ✅ **Continue on error** if needed

**Cons:**
- ⚠️ Less detailed by default (but can add)

**Winner:** ✅ **Python** (more flexible error handling)

---

### 5. Temporary Files

#### GlueLang:
```glue
import PATH

file test_data = seq 1 100
grep 50 test_data
wc -l test_data
# Automatic cleanup!
```

**Pros:**
- ✅ Automatic cleanup
- ✅ Very simple syntax
- ✅ Scoped to procedures

**Cons:**
- ❌ Limited control
- ❌ No custom cleanup logic

#### Python:
```python
import tempfile
import os

# Simple
with tempfile.NamedTemporaryFile(mode='w', delete=True) as f:
    f.write('test data')
    f.flush()
    subprocess.run(['grep', 'test', f.name])
# Automatic cleanup

# With directory
with tempfile.TemporaryDirectory() as tmpdir:
    filepath = os.path.join(tmpdir, 'test.txt')
    with open(filepath, 'w') as f:
        f.write('test data')
    subprocess.run(['grep', 'test', filepath])
# Automatic cleanup
```

**Pros:**
- ✅ **Automatic cleanup** (with statements)
- ✅ **Flexible** (files, directories)
- ✅ **Custom cleanup** possible
- ✅ **Context managers** (clean code)

**Cons:**
- ⚠️ More verbose than GlueLang

**Winner:** ⚠️ **Tie** (both handle it well, GlueLang simpler)

---

### 6. Ecosystem & Libraries

#### GlueLang:
- ⚠️ **No package manager**
- ⚠️ **No libraries** (must use external commands)
- ⚠️ **Limited tooling**
- ⚠️ **No IDE support**

#### Python:
- ✅ **PyPI** (400,000+ packages)
- ✅ **Testing:** pytest, unittest, nose
- ✅ **Command execution:** subprocess, sh, plumbum
- ✅ **Shell-like:** xonsh, plumbum
- ✅ **Process management:** psutil
- ✅ **IDE support:** VS Code, PyCharm, etc.
- ✅ **Linting:** pylint, flake8, mypy
- ✅ **Formatting:** black, autopep8

**Winner:** ✅ **Python** (massive advantage)

---

## Real-World Example Comparison

### Task: Test grep command with multiple test cases

#### GlueLang:
```glue
import PATH

proc test_grep_basic = do
  file test_data = echo 'hello world\nfoo bar\nhello again'
  grep 'hello' test_data
  echo 'PASS'

proc test_grep_count = do
  file test_data = echo 'hello world\nfoo bar\nhello again'
  str count = grep -c 'hello' test_data
  echo count >>= grep -q '2' ?> echo 'PASS' !> echo 'FAIL'

proc test_grep_invert = do
  file test_data = echo 'hello world\nfoo bar\nhello again'
  grep -v 'hello' test_data
  echo 'PASS'

this.test_grep_basic
this.test_grep_count
this.test_grep_invert
```

**Issues:**
- ❌ No assertions
- ❌ Manual pass/fail checking
- ❌ No test discovery
- ❌ No test reports

#### Python with pytest:
```python
import subprocess
import pytest
import tempfile

@pytest.fixture
def test_data():
    with tempfile.NamedTemporaryFile(mode='w', delete=False) as f:
        f.write('hello world\nfoo bar\nhello again')
        yield f.name
    os.unlink(f.name)

def test_grep_basic(test_data):
    result = subprocess.run(
        ['grep', 'hello', test_data],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert 'hello world' in result.stdout
    assert 'hello again' in result.stdout

def test_grep_count(test_data):
    result = subprocess.run(
        ['grep', '-c', 'hello', test_data],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert result.stdout.strip() == '2'

def test_grep_invert(test_data):
    result = subprocess.run(
        ['grep', '-v', 'hello', test_data],
        capture_output=True,
        text=True
    )
    assert result.returncode == 0
    assert 'foo bar' in result.stdout
    assert 'hello' not in result.stdout

# Run: pytest test_grep.py -v
```

**Benefits:**
- ✅ Automatic test discovery
- ✅ Assertions built-in
- ✅ Fixtures for test data
- ✅ Test reports
- ✅ Coverage reports
- ✅ Parallel execution
- ✅ Parameterized tests

**Winner:** ✅ **Python** (much better testing)

---

## Modular Script Example

### Task: Create reusable command utilities

#### GlueLang:
```glue
# file_utils.glue
import PATH

proc count_lines = do
  file f = cat argv[1]
  wc -l f

proc find_pattern = do
  str pattern = echo argv[1]
  file f = cat argv[2]
  grep pattern f

# main.glue
import ./file_utils.glue as file
file.count_lines '/etc/passwd'
file.find_pattern 'root' '/etc/passwd'
```

**Limitations:**
- ❌ No versioning
- ❌ No dependency management
- ❌ No package distribution
- ❌ Limited namespace control

#### Python:
```python
# file_utils.py
import subprocess

def count_lines(filename):
    result = subprocess.run(
        ['wc', '-l', filename],
        capture_output=True,
        text=True
    )
    return int(result.stdout.split()[0])

def find_pattern(pattern, filename):
    result = subprocess.run(
        ['grep', pattern, filename],
        capture_output=True,
        text=True
    )
    return result.stdout

# Or as a package:
# myutils/
#   __init__.py
#   file_utils.py
#   text_utils.py

# main.py
from myutils.file_utils import count_lines, find_pattern

print(count_lines('/etc/passwd'))
print(find_pattern('root', '/etc/passwd'))

# Or install from PyPI:
# pip install myutils
# from myutils import count_lines
```

**Benefits:**
- ✅ Package system
- ✅ Versioning (semver)
- ✅ Distribution (PyPI)
- ✅ Dependency management
- ✅ Type hints
- ✅ Documentation (Sphinx)

**Winner:** ✅ **Python** (much better modularity)

---

## Performance Comparison

### Execution Speed

| Task | GlueLang | Python | Winner |
|------|----------|--------|--------|
| **Simple command** | Fast | Moderate | GlueLang |
| **Complex logic** | Slow | Fast | Python |
| **Many commands** | Moderate | Fast | Python |
| **Startup** | Moderate | Fast | Python |

### Memory Usage

| Aspect | GlueLang | Python | Winner |
|--------|----------|--------|--------|
| **Interpreter** | ~few MB | ~20-50 MB | GlueLang |
| **Per script** | Low | Moderate | GlueLang |
| **Libraries** | N/A | Variable | GlueLang |

**Winner:** ✅ **GlueLang** (lower memory)

---

## Learning Curve

### GlueLang
- **If you know bash:** Easy (similar syntax)
- **If you don't:** Moderate (new operators)
- **Documentation:** Good
- **Examples:** 64 files
- **Community:** Small

### Python
- **If you know programming:** Easy
- **If you don't:** Moderate (general programming)
- **Documentation:** Excellent
- **Examples:** Millions
- **Community:** Huge

**Winner:** ⚠️ **Tie** (depends on background)

---

## Use Case Scorecard

| Feature | GlueLang | Python | Winner |
|---------|----------|--------|--------|
| **Testing Framework** | ⭐⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Modularity** | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Error Handling** | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Temp Files** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | GlueLang |
| **Command Execution** | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Ecosystem** | ⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Documentation** | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Community** | ⭐⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Activity** | ⭐ | ⭐⭐⭐⭐⭐ | Python |
| **Syntax Simplicity** | ⭐⭐⭐⭐ | ⭐⭐⭐ | GlueLang |
| **Memory Usage** | ⭐⭐⭐⭐ | ⭐⭐⭐ | GlueLang |

**Overall:** Python wins 8-3

---

## When to Choose Which?

### Choose GlueLang If:
- ✅ You want **shell-like syntax**
- ✅ You need **minimal memory** footprint
- ✅ Scripts are **simple** (few commands)
- ✅ You like **automatic temp file** cleanup
- ✅ You want to **learn something new**
- ✅ You prefer **Unix philosophy**

### Choose Python If:
- ✅ You need **testing frameworks** (pytest)
- ✅ You want **better modularity** (packages)
- ✅ You need **active ecosystem**
- ✅ Scripts are **complex** (logic, loops)
- ✅ You want **long-term maintainability**
- ✅ You need **professional tooling** (IDE, linters)
- ✅ You want **career-relevant** skills

### For Your Use Case (Testing + Modular Scripts):
**Recommendation:** ✅ **Python**

**Why:**
- pytest is industry standard for testing
- Better modularity (packages, imports)
- Active ecosystem (400k+ packages)
- Better long-term maintainability
- Professional tooling available

---

## Hybrid Approach

You can also **combine both**:

```python
# Use Python for orchestration, GlueLang for simple scripts
import subprocess

def run_glue_script(script_path):
    result = subprocess.run(['glue', script_path])
    return result.returncode == 0

# Test GlueLang scripts with Python
def test_glue_script():
    assert run_glue_script('test_commands.glue')
```

---

## Final Recommendation

### For Testing Unix Commands:
**Use Python with pytest** ✅

**Example:**
```python
import subprocess
import pytest

@pytest.mark.parametrize("pattern,expected", [
    ('hello', 2),
    ('foo', 1),
    ('bar', 1),
])
def test_grep_count(pattern, expected):
    result = subprocess.run(
        ['grep', '-c', pattern, 'test_data.txt'],
        capture_output=True,
        text=True
    )
    assert int(result.stdout.strip()) == expected
```

### For Modular Scripts:
**Use Python packages** ✅

**Example:**
```python
# myutils/commands.py
import subprocess

def grep(pattern, file):
    result = subprocess.run(['grep', pattern, file], ...)
    return result.stdout

# Install: pip install -e .
# Use: from myutils.commands import grep
```

### Verdict:
**Python is better for your use case** - more professional, better tooling, active ecosystem.

**But GlueLang is fun to learn** if you're curious! 🎯
