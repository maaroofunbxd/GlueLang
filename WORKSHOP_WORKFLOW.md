# Command Workshop Workflow

## Your Requirement
- Test multiple Unix commands one by one
- See which ones work
- Select successful commands
- Build scripts from what worked

## Solution: Command Workshop Tool

I've created `command_workshop.py` - an interactive tool for exactly this workflow!

---

## How to Use

### 1. Start the Workshop
```bash
python3 command_workshop.py
```

### 2. Test Commands One by One
```
test[1]> ls -la
test[2]> grep pattern file.txt
test[3]> curl http://localhost:8080/api/users
test[4]> cut -d: -f1 /etc/passwd
```

### 3. See Results
- ✓ Success - Command worked (saved automatically)
- ✗ Failed - Command failed (not saved)

### 4. List Successful Commands
```
test[5]> .list
Successful Commands (3):
   1. ls -la
   2. curl http://localhost:8080/api/users
   3. cut -d: -f1 /etc/passwd
```

### 5. Save to Script
```
test[6]> .save my_script.sh
Saved 3 commands to: my_script.sh
```

### 6. Or Save as GlueLang Script
```
test[6]> .glue my_script.glue
Saved 3 commands to: my_script.glue
```

---

## Example Session

```
╔════════════════════════════════════════════════╗
║     Command Workshop - Test & Build Scripts    ║
╚════════════════════════════════════════════════╝

test[1]> curl http://localhost:8080/api/users
{"users": [...]}
✓ Success

test[2]> curl http://localhost:8080/api/posts
{"posts": [...]}
✓ Success

test[3]> curl http://localhost:8080/api/invalid
404 Not Found
✗ Failed (exit code: 1)

test[4]> .list
Successful Commands (2):
   1. curl http://localhost:8080/api/users
   2. curl http://localhost:8080/api/posts

test[5]> .save api_test.sh
Saved 2 commands to: api_test.sh
```

---

## Available Commands

| Command | Description |
|---------|-------------|
| `.help` | Show help |
| `.list` | List successful commands |
| `.save [file]` | Save to bash script |
| `.glue [file]` | Save to GlueLang script |
| `.clear` | Clear successful commands |
| `.history` | Show all commands (success + failed) |
| `.exit` | Exit (prompts to save) |

---

## Alternative: Use GlueLang REPL

You can also use the existing GlueLang REPL:

```bash
python3 glue-repl.py
```

**Pros:**
- Tests GlueLang syntax directly
- Can build GlueLang scripts incrementally

**Cons:**
- Must use GlueLang syntax (not raw Unix commands)
- Less flexible for testing

---

## Workflow Comparison

### Command Workshop (New Tool)
```
1. Test raw Unix commands
2. See which work
3. Save successful ones
4. Build script from saved commands
```

**Best for:** Testing commands before writing scripts

### GlueLang REPL
```
1. Test GlueLang commands
2. Build script incrementally
3. Save when done
```

**Best for:** Building GlueLang scripts directly

---

## Recommended Workflow

### Step 1: Test Commands
```bash
python3 command_workshop.py

test[1]> curl http://localhost:8080/api/users
test[2]> curl http://localhost:8080/api/posts  
test[3]> curl http://localhost:8080/api/comments
```

### Step 2: Review What Worked
```
test[4]> .list
```

### Step 3: Save to Script
```
test[5]> .save api_commands.sh
```

### Step 4: Refine Script
Edit the saved script, add variables, loops, etc.

### Step 5: Convert to GlueLang (Optional)
If you want GlueLang syntax:
```
test[6]> .glue api_commands.glue
```

---

## Example: Testing API Endpoints

```bash
$ python3 command_workshop.py

test[1]> curl -s http://localhost:8080/api/users | jq '.[0].id'
123
✓ Success

test[2]> curl -s http://localhost:8080/api/users/123 | jq '.name'
John Doe
✓ Success

test[3]> curl -s http://localhost:8080/api/users/999
404
✗ Failed (exit code: 0)  # Actually succeeded, but got 404

test[4]> .list
Successful Commands (2):
   1. curl -s http://localhost:8080/api/users | jq '.[0].id'
   2. curl -s http://localhost:8080/api/users/123 | jq '.name'

test[5]> .save test_api.sh
Saved 2 commands to: test_api.sh
```

**Generated script:**
```bash
#!/bin/bash
# Generated from Command Workshop
# 2026-02-18 19:30:00
# 2 successful commands

curl -s http://localhost:8080/api/users | jq '.[0].id'
curl -s http://localhost:8080/api/users/123 | jq '.name'
```

---

## Tips

1. **Test incrementally** - One command at a time
2. **Use `.history`** - See all attempts (success + failed)
3. **Save frequently** - Use `.save` to preserve work
4. **Refine later** - Edit saved scripts to add variables/loops
5. **Convert to GlueLang** - Use `.glue` if you want GlueLang syntax

---

## This Solves Your Need!

✅ Test commands one by one
✅ See which ones work  
✅ Select successful commands
✅ Build scripts from what worked

**Try it:** `python3 command_workshop.py`
