# Testing Curl Requests with GlueLang vs Python

## Your Question
**Will GlueLang help me test curl requests with different routes/variables easily?**

## Short Answer
**Yes, but Python is better.** GlueLang can do it, but Python offers more features and better tooling for API testing.

---

## GlueLang Approach

### Basic Curl Testing:
```glue
import PATH

str base_url = echo 'http://localhost:8080'

proc test_endpoint = do
  str route = echo argv[1]
  str expected_status = echo argv[2]
  
  str url = echo base_url >> echo route
  str status = curl -s -o /dev/null -w '%{http_code}' url
  echo status >>= grep -q expected_status ?> echo 'PASS' !> echo 'FAIL'

this.test_endpoint '/api/users' '200'
this.test_endpoint '/api/posts' '200'
```

### With Variables:
```glue
import PATH

str base_url = echo 'http://localhost:8080'
str user_id = echo '123'
str post_id = echo '456'

proc test_with_id = do
  str resource = echo argv[1]
  str id = echo argv[2]
  
  str url = echo base_url >> echo '/api/' >> echo resource >> echo '/' >> echo id
  curl -s url

this.test_with_id 'users' user_id
this.test_with_id 'posts' post_id
```

### Pros:
- ✅ **Simple syntax** for basic tests
- ✅ **Variables** for routes/parameters
- ✅ **Procedures** for reusable tests
- ✅ **Automatic temp files** (for JSON bodies)

### Cons:
- ❌ **No JSON parsing** (must use jq)
- ❌ **No response validation** (must use grep/awk)
- ❌ **No test framework** (manual pass/fail)
- ❌ **Limited error handling**
- ❌ **Hard to test response bodies**
- ❌ **No assertions**
- ❌ **No test reports**

---

## Python Approach

### Basic Curl Testing:
```python
import subprocess
import json

BASE_URL = 'http://localhost:8080'

def test_endpoint(route, expected_status=200):
    url = f"{BASE_URL}{route}"
    result = subprocess.run(
        ['curl', '-s', '-o', '/dev/null', '-w', '%{http_code}', url],
        capture_output=True,
        text=True
    )
    status = int(result.stdout.strip())
    assert status == expected_status, f"Expected {expected_status}, got {status}"
    print(f"PASS: {route}")

test_endpoint('/api/users', 200)
test_endpoint('/api/posts', 200)
```

### With Variables:
```python
BASE_URL = 'http://localhost:8080'

def test_with_id(resource, id):
    url = f"{BASE_URL}/api/{resource}/{id}"
    result = subprocess.run(['curl', '-s', url], capture_output=True, text=True)
    return json.loads(result.stdout)

user = test_with_id('users', '123')
post = test_with_id('posts', '456')
```

### Better: Using requests library:
```python
import requests
import pytest

BASE_URL = 'http://localhost:8080'

@pytest.mark.parametrize("route,expected_status", [
    ('/api/users', 200),
    ('/api/posts', 200),
    ('/api/invalid', 404),
])
def test_endpoints(route, expected_status):
    response = requests.get(f"{BASE_URL}{route}")
    assert response.status_code == expected_status

def test_with_variables():
    user_id = '123'
    post_id = '456'
    
    user = requests.get(f"{BASE_URL}/api/users/{user_id}")
    assert user.status_code == 200
    assert user.json()['id'] == user_id
    
    post = requests.get(f"{BASE_URL}/api/posts/{post_id}")
    assert post.status_code == 200
```

### Pros:
- ✅ **requests library** (much easier than curl)
- ✅ **JSON parsing** built-in
- ✅ **Response validation** (status, headers, body)
- ✅ **pytest framework** (assertions, fixtures)
- ✅ **Test reports** (HTML, XML)
- ✅ **Parameterized tests**
- ✅ **Mocking** (responses library)
- ✅ **Better error messages**

---

## Feature Comparison

| Feature | GlueLang | Python (curl) | Python (requests) |
|---------|----------|---------------|-------------------|
| **Syntax** | Simple | Verbose | Very Simple |
| **Variables** | ✅ Easy | ✅ Easy | ✅ Easy |
| **JSON Parsing** | ❌ Need jq | ⚠️ Manual | ✅ Built-in |
| **Response Validation** | ❌ Manual | ⚠️ Manual | ✅ Easy |
| **Test Framework** | ❌ None | ⚠️ Manual | ✅ pytest |
| **Assertions** | ❌ Manual | ✅ Basic | ✅ Full |
| **Test Reports** | ❌ None | ❌ None | ✅ HTML/XML |
| **Mocking** | ❌ None | ❌ None | ✅ responses |
| **Error Handling** | ⚠️ Limited | ✅ Good | ✅ Excellent |

---

## Real-World Example: Testing API with Routes & Variables

### Task: Test user API with different user IDs and routes

#### GlueLang:
```glue
import PATH

str base_url = echo 'http://localhost:8080'

proc test_user_route = do
  str user_id = echo argv[1]
  str route = echo argv[2]
  str expected_status = echo argv[3]
  
  str url = echo base_url >> echo '/api/users/' >> echo user_id >> echo route
  str status = curl -s -o /dev/null -w '%{http_code}' url
  echo status >>= grep -q expected_status ?> echo 'PASS' !> echo 'FAIL'

# Test different users and routes
this.test_user_route '123' '' '200'
this.test_user_route '123' '/posts' '200'
this.test_user_route '123' '/comments' '200'
this.test_user_route '456' '' '200'
this.test_user_route '999' '' '404'
```

**Issues:**
- ❌ No response body validation
- ❌ Manual status checking
- ❌ Hard to test JSON responses
- ❌ No test organization

#### Python with requests:
```python
import requests
import pytest

BASE_URL = 'http://localhost:8080'

@pytest.mark.parametrize("user_id,route,expected_status", [
    ('123', '', 200),
    ('123', '/posts', 200),
    ('123', '/comments', 200),
    ('456', '', 200),
    ('999', '', 404),
])
def test_user_routes(user_id, route, expected_status):
    url = f"{BASE_URL}/api/users/{user_id}{route}"
    response = requests.get(url)
    assert response.status_code == expected_status
    
    if expected_status == 200:
        data = response.json()
        assert 'id' in data
        assert data['id'] == user_id

# Run: pytest test_api.py -v
```

**Benefits:**
- ✅ Automatic test discovery
- ✅ Parameterized tests
- ✅ Response validation
- ✅ JSON parsing
- ✅ Test reports

---

## Advanced: Testing with Query Parameters

### GlueLang:
```glue
import PATH

proc test_search = do
  str query = echo argv[1]
  str category = echo argv[2]
  
  str url = echo base_url >> echo '/api/search?q=' >> echo query >> echo '&category=' >> echo category
  curl -s url >>= jq '.results | length'
```

**Issues:**
- ❌ Requires jq for JSON
- ❌ Manual URL building
- ❌ No validation

### Python:
```python
import requests

def test_search(query, category):
    response = requests.get(
        f"{BASE_URL}/api/search",
        params={'q': query, 'category': category}
    )
    assert response.status_code == 200
    data = response.json()
    assert len(data['results']) > 0
    return data

# Much cleaner!
```

---

## Advanced: Testing POST with JSON Body

### GlueLang:
```glue
import PATH

proc test_create_user = do
  str email = echo argv[1]
  str name = echo argv[2]
  
  file json_body = echo '{"email":"' email '","name":"' name '"}'
  str url = echo base_url >> echo '/api/users'
  str status = curl -s -o /dev/null -w '%{http_code}' -X POST -H 'Content-Type: application/json' -d json_body url
  echo status >>= grep -q '201' ?> echo 'PASS' !> echo 'FAIL'
```

**Issues:**
- ❌ Manual JSON building
- ❌ No response validation
- ❌ Error-prone string concatenation

### Python:
```python
def test_create_user(email, name):
    response = requests.post(
        f"{BASE_URL}/api/users",
        json={'email': email, 'name': name}
    )
    assert response.status_code == 201
    data = response.json()
    assert data['email'] == email
    assert data['name'] == name
    return data

# Much simpler!
```

---

## Testing Different Routes/Variables: Comparison

### GlueLang Approach:
```glue
import PATH

# Define variables
str base_url = echo 'http://localhost:8080'
str user_id = echo '123'
str post_id = echo '456'

# Test procedure
proc test_route = do
  str resource = echo argv[1]
  str id = echo argv[2]
  
  str url = echo base_url >> echo '/api/' >> echo resource >> echo '/' >> echo id
  curl -s url

# Test different routes
this.test_route 'users' user_id
this.test_route 'posts' post_id
this.test_route 'comments' '789'
```

**Pros:**
- ✅ Simple syntax
- ✅ Variables work well
- ✅ Procedures for reuse

**Cons:**
- ❌ No response validation
- ❌ Manual error checking
- ❌ Hard to test response bodies

### Python Approach:
```python
import requests
import pytest

BASE_URL = 'http://localhost:8080'

@pytest.mark.parametrize("resource,id", [
    ('users', '123'),
    ('posts', '456'),
    ('comments', '789'),
])
def test_routes(resource, id):
    response = requests.get(f"{BASE_URL}/api/{resource}/{id}")
    assert response.status_code == 200
    data = response.json()
    assert data['id'] == id

# Run: pytest test.py -v
```

**Pros:**
- ✅ Parameterized tests
- ✅ Response validation
- ✅ JSON parsing
- ✅ Test reports
- ✅ Much more powerful

---

## Verdict

### For Testing Curl Requests with Routes/Variables:

**GlueLang:**
- ✅ **Can do it** - variables and procedures work
- ⚠️ **Limited** - no JSON parsing, no assertions
- ⚠️ **Manual** - must write custom test runners

**Python:**
- ✅ **Much better** - requests library is easier
- ✅ **pytest** - industry standard testing
- ✅ **Full validation** - status, headers, body
- ✅ **JSON parsing** - built-in
- ✅ **Test reports** - HTML, XML

### Recommendation:
**Use Python with requests + pytest** ✅

**Why:**
- Easier to test different routes/variables
- Better response validation
- Professional testing framework
- Better error messages
- Test reports
- Mocking support

**GlueLang is fine for simple cases**, but **Python is much better for serious API testing**.

---

## Example: Complete Test Suite

### GlueLang (Limited):
```glue
import PATH

str base_url = echo 'http://localhost:8080'

proc test_endpoint = do
  str route = echo argv[1]
  str expected = echo argv[2]
  str url = echo base_url >> echo route
  str status = curl -s -o /dev/null -w '%{http_code}' url
  echo status >>= grep -q expected ?> echo 'PASS' !> echo 'FAIL'

this.test_endpoint '/api/users' '200'
this.test_endpoint '/api/posts' '200'
```

### Python (Complete):
```python
import requests
import pytest

BASE_URL = 'http://localhost:8080'

class TestAPI:
    @pytest.mark.parametrize("route,expected_status", [
        ('/api/users', 200),
        ('/api/posts', 200),
        ('/api/invalid', 404),
    ])
    def test_endpoints(self, route, expected_status):
        response = requests.get(f"{BASE_URL}{route}")
        assert response.status_code == expected_status
        
        if expected_status == 200:
            assert response.headers['Content-Type'] == 'application/json'
            data = response.json()
            assert isinstance(data, (dict, list))

    def test_user_with_id(self):
        user_id = '123'
        response = requests.get(f"{BASE_URL}/api/users/{user_id}")
        assert response.status_code == 200
        assert response.json()['id'] == user_id

# Run: pytest test_api.py -v --html=report.html
```

**Python wins decisively!** 🎯
