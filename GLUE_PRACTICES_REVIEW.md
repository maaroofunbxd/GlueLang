# GlueLang Script Review - Best Practices Analysis

## Issues Found in Original Scripts

### 1. **Variable Usage in Command Arguments** ⚠️
**Issue**: Using variables directly in Python command arguments may not work as expected.

**Original (potentially problematic)**:
```glue
str log_file = echo argv[1]
python3 script.py -i log_file
```

**Standard Practice**: Variables CAN be used directly in commands (like `grep re f`), but for external commands, you may need to ensure proper expansion.

**Better approach**: Use variables directly - GlueLang should handle this, but test to verify.

### 2. **Conditional Default Values** ✅
**Status**: The conditional syntax `?>` and `!>` is standard GlueLang.

**Your code**:
```glue
str log_file = echo argv[1] >>= grep -q . ?> echo argv[1] !> echo 'reranker_logs.txt'
```

This follows standard practices and is correct.

### 3. **Using `sh` to Execute Commands** ❌
**Issue**: Piping to `sh` is NOT idiomatic GlueLang.

**Problematic**:
```glue
echo 'python3 script.py -i' log_file >>= sh
```

**Standard Practice**: Use commands directly. GlueLang is designed to execute commands natively.

### 4. **Where Clauses** ✅
**Status**: Using `where` clauses is idiomatic for local variable scoping.

**Example**:
```glue
grep re f
  where
    str re = echo 'pattern'
    file f = seq 10
```

However, `where` clauses are scoped to a single command, so you can't reuse variables across multiple commands this way.

## Recommended Approach

### Best Practice Script Structure:

```glue
import PATH

proc replay_reranker = do
  # Define variables at procedure scope
  str log_file = echo argv[1] >>= grep -q . ?> echo argv[1] !> echo 'reranker_logs.txt'
  str base_url = echo argv[2] >>= grep -q . ?> echo argv[2] !> echo 'http://localhost:8080'
  
  # Use variables directly in commands
  python3 extract_reranker_sites.py -i log_file --extract-requests --api rerank -o 'rerank_requests.jsonl'
  python3 replay_request.py -i 'rerank_requests.jsonl' -n 1 --curl-only --base-url base_url
  python3 replay_request.py -i 'rerank_requests.jsonl' -n 1 --base-url base_url

this.replay_reranker argv[1] argv[2]
```

## What Follows Standards ✅

1. ✅ `import PATH` at the top
2. ✅ Using `proc` for procedures
3. ✅ Using `do` blocks for procedure bodies
4. ✅ Conditional operators `?>` and `!>`
5. ✅ Using `argv[1]`, `argv[2]` for command-line arguments
6. ✅ String variables with `str`
7. ✅ Calling procedures with `this.proc_name`

## What Needs Verification ⚠️

1. ⚠️ **Variable expansion in external command arguments**: Need to test if `python3 script.py -i log_file` properly expands `log_file` variable
2. ⚠️ **Mixing variables and quoted strings**: `-i log_file` vs `-o 'rerank_requests.jsonl'` - should work but verify

## Testing Recommendation

Test the script to verify variable expansion works:
```bash
glue replay_reranker_standard.glue test_log.txt http://localhost:8080
```

If variables don't expand properly, you may need to use a different approach (like building command strings with `echo` and piping to `sh`, though that's less idiomatic).
