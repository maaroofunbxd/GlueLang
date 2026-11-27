# Can GlueLang Operators Be Replaced?

## Short Answer

**Yes, but it requires modifying the C++ source code and recompiling.** The operators are **hardcoded in the parser** and cannot be changed at runtime or via configuration.

---

## How Operators Are Implemented

### Current Implementation

The operators are **hardcoded string matches** in the parser:

**In `src/Job.cc` (lines 79-97):**
```cpp
if(m_feeder->str(">>")){          // AND operator
    back1->m_has_and = true;
    // ...
}else if(m_feeder->str("?>")){    // THEN operator
    back1->m_has_then = true;
}else if(m_feeder->str("!>")){    // OR operator
    // ...
}
```

**In `src/Pipeline.cc` (line 67):**
```cpp
if(! m_feeder->str(">>="))       // PIPELINE operator
    break;
```

The `Feeder::str(string s)` method checks if the string matches at the current parsing position.

---

## Can You Replace Them?

### ✅ **Yes - With Source Code Changes**

You **can** replace the operators by modifying the C++ source code:

1. **Change the string literals** in `Job.cc` and `Pipeline.cc`
2. **Recompile** the project
3. **Update all existing scripts** to use new operators

### ❌ **No - Without Recompiling**

- **No configuration file** to change operators
- **No command-line flags** to override operators
- **No runtime configuration** - operators are parsed at script load time
- **No aliasing mechanism** - can't define custom operators

---

## What Would Break If Changed?

### 1. **All Existing Scripts**
Every `.glue` file using these operators would break:
```glue
# This would break:
seq 1 5 >>= tac
true >> echo 'ok' !> echo 'fail'
```

### 2. **All Examples**
The 64 example files in `examples/` would all need updating.

### 3. **Documentation**
All documentation references would be wrong.

### 4. **Test Suite**
All tests would fail and need rewriting.

### 5. **Community Scripts**
Any scripts shared with others would be incompatible.

---

## Example: Changing `>>=` to `|`

If you wanted to use `|` instead of `>>=` for pipelines:

### Step 1: Modify `src/Pipeline.cc`
```cpp
// Change line 67 from:
if(! m_feeder->str(">>="))
    break;

// To:
if(! m_feeder->str("|"))
    break;
```

### Step 2: Modify `src/Job.cc`
You'd also need to handle `|` vs `>>` conflicts, since `|` might conflict with the AND operator `>>`.

### Step 3: Recompile
```bash
make clean
make
```

### Step 4: Update All Scripts
```glue
# Old:
seq 1 5 >>= tac

# New:
seq 1 5 | tac
```

---

## Why The Current Operators?

According to the documentation, the operators were chosen deliberately:

### `>>=` (Pipeline)
> "Though `|` which is used in conventional shells is easier to be typed than `>>=`, we think that it is inconspicuous. Moreover, the role of pipelines on shells is similar to a sequence of functions connected by `>>=` in Haskell."

**Rationale:** More visible than `|`, and matches Haskell's monadic bind operator.

### `?>` (Then)
> "Keywords like `if, then, else` are not used since they look like commands."

**Rationale:** Avoids confusion with command names.

### `!>` (Or)
Similar reasoning - avoids looking like commands.

---

## Alternatives Without Changing Operators

### 1. **Use Bash Instead**
If you don't like the operators, just use bash:
```bash
# GlueLang:
seq 1 5 >>= tac

# Bash equivalent:
seq 1 5 | tac
```

### 2. **Create a Preprocessor**
Write a tool that converts your preferred syntax to GlueLang:
```python
# Your syntax:
seq 1 5 | tac

# Preprocessor converts to:
seq 1 5 >>= tac
```

### 3. **Fork and Modify**
Fork the project and change operators to your preference. But:
- You'll maintain a fork
- Scripts won't be compatible with upstream
- You'll need to maintain compatibility

---

## Practical Considerations

### If You Change Operators:

**Pros:**
- ✅ Can use familiar syntax (e.g., `|` instead of `>>=`)
- ✅ Might be easier for team members to learn

**Cons:**
- ❌ **All existing scripts break**
- ❌ **Incompatible with upstream GlueLang**
- ❌ **Must maintain your own fork**
- ❌ **No community support**
- ❌ **Documentation becomes wrong**
- ❌ **Examples don't work**
- ❌ **Team members need to learn YOUR version**

### Recommendation

**Don't change the operators** unless:
1. You're creating a **completely new language** (fork)
2. You're willing to **maintain your own version**
3. You're okay with **incompatibility**
4. You have a **strong reason** (e.g., team already knows different syntax)

---

## Conclusion

**Technically possible:** Yes, modify C++ source and recompile.

**Practically advisable:** Probably not, unless you're forking the project.

**Better alternatives:**
- Use bash if you prefer `|` syntax
- Use Python if you need more features
- Accept GlueLang's operators if you want to use GlueLang
- Create a preprocessor if you really need different syntax

The operators are a **core part of GlueLang's design philosophy** - changing them fundamentally changes the language and breaks compatibility.
