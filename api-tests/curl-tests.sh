#!/usr/bin/env bash
# =====================================================================
# Manual API test script (Experiments 3-9) for macOS / Linux / Git Bash.
# Start the application first (port 8081), then run:
#     bash api-tests/curl-tests.sh
# =====================================================================
BASE=http://localhost:8081
AUTH="admin:admin123"

step() { echo; echo "==================== $1 ===================="; }

step "Exp 9 - Public endpoint (expect 200)"
curl -i "$BASE/hello"; echo

step "Exp 9 - Protected endpoint without credentials (expect 401)"
curl -i "$BASE/students"; echo

step "Exp 9 - Protected endpoint with WRONG credentials (expect 401)"
curl -i -u admin:wrong123 "$BASE/students"; echo

step "Exp 2 - Sample student"
curl -i -u $AUTH "$BASE/student"; echo

step "Exp 3/4/8 - CREATE students (POST)"
RAHUL=$(curl -s -u $AUTH -X POST "$BASE/students" -H "Content-Type: application/json" \
       -d "{\"name\":\"Rahul\",\"email\":\"rahul@example.com\"}")
echo "$RAHUL"
RAHUL_ID=$(echo "$RAHUL" | grep -oE '"id":[0-9]+' | head -1 | cut -d: -f2)
for s in "Priya:priya" "Amit:amit" "Neha:neha" "Ravi:ravi"; do
  name=${s%%:*}; mail=${s##*:}
  curl -s -u $AUTH -X POST "$BASE/students" -H "Content-Type: application/json" \
       -d "{\"name\":\"$name\",\"email\":\"$mail@example.com\"}"; echo
done

step "Exp 3/4/8 - READ all students (GET)"
curl -i -u $AUTH "$BASE/students"; echo

step "Exp 8 - CREATE Karan Verma and capture the generated ID"
RESPONSE=$(curl -s -u $AUTH -X POST "$BASE/students" -H "Content-Type: application/json" \
       -d "{\"name\":\"Karan Verma\",\"email\":\"karan@example.com\"}")
echo "$RESPONSE"
ID=$(echo "$RESPONSE" | grep -oE '"id":[0-9]+' | head -1 | cut -d: -f2)
echo "Generated ID = $ID"

step "Exp 8 - READ by ID (expect 200)"
curl -i -u $AUTH "$BASE/students/$ID"; echo

step "Exp 8 - UPDATE (PUT)"
curl -i -u $AUTH -X PUT "$BASE/students/$ID" -H "Content-Type: application/json" \
     -d "{\"name\":\"Karan Sharma\",\"email\":\"karan.sharma@example.com\"}"; echo

step "Exp 7 - Invalid POST (expect 400 + validation messages)"
curl -i -u $AUTH -X POST "$BASE/students" -H "Content-Type: application/json" \
     -d "{\"name\":\"\",\"email\":\"not-an-email\"}"; echo

step "Exp 7 - Invalid PUT (expect 400; record must stay unchanged)"
curl -i -u $AUTH -X PUT "$BASE/students/$ID" -H "Content-Type: application/json" \
     -d "{\"name\":\"\",\"email\":\"invalid-email\"}"; echo
curl -s -u $AUTH "$BASE/students/$ID"; echo

step "Exp 5 - Derived queries"
curl -s -u $AUTH "$BASE/students/search/name/Rahul"; echo
curl -s -u $AUTH "$BASE/students/search/name/contains/Ra"; echo
curl -s -u $AUTH "$BASE/students/search/email/priya@example.com"; echo

step "Exp 5 - Pagination (page 0 and 1, size 2)"
curl -s -u $AUTH "$BASE/students/page?page=0&size=2"; echo
curl -s -u $AUTH "$BASE/students/page?page=1&size=2"; echo

step "Exp 5 - Sorting by name"
curl -s -u $AUTH "$BASE/students/sort/name"; echo

step "Exp 6 - Add two courses to Rahul (one-to-many)"
curl -s -u $AUTH -X POST "$BASE/students/$RAHUL_ID/courses" -H "Content-Type: application/json" \
     -d "{\"courseName\":\"Enterprise Java\",\"credits\":4}"; echo
curl -s -u $AUTH -X POST "$BASE/students/$RAHUL_ID/courses" -H "Content-Type: application/json" \
     -d "{\"courseName\":\"Database Management Systems\",\"credits\":3}"; echo
curl -s -u $AUTH "$BASE/students/$RAHUL_ID"; echo
curl -s -u $AUTH "$BASE/courses"; echo

step "Exp 3/8 - DELETE (expect 'Student deleted successfully')"
curl -i -u $AUTH -X DELETE "$BASE/students/$ID"; echo

step "Exp 8 - Verify deletion (expect 404)"
curl -i -u $AUTH "$BASE/students/$ID"; echo
