@echo off
REM =====================================================================
REM Manual API test script (Experiments 3-9) for Windows Command Prompt.
REM Start the application first (port 8081), then run:
REM     api-tests\curl-tests.bat
REM Change ID below to the ID returned by the "Karan Verma" POST request.
REM =====================================================================
set BASE=http://localhost:8081
set AUTH=admin:admin123
set ID=11

echo ===== Exp 9: public endpoint (expect 200) =====
curl -i %BASE%/hello
echo.
echo ===== Exp 9: no credentials (expect 401) =====
curl -i %BASE%/students
echo.
echo ===== Exp 9: wrong credentials (expect 401) =====
curl -i -u admin:wrong123 %BASE%/students
echo.
echo ===== Exp 3/4/8: create students =====
curl -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"Rahul\",\"email\":\"rahul@example.com\"}"
echo.
curl -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"Priya\",\"email\":\"priya@example.com\"}"
echo.
curl -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"Amit\",\"email\":\"amit@example.com\"}"
echo.
curl -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"Neha\",\"email\":\"neha@example.com\"}"
echo.
curl -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"Ravi\",\"email\":\"ravi@example.com\"}"
echo.
curl -i -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"Karan Verma\",\"email\":\"karan@example.com\"}"
echo.
echo ===== Exp 3/4/8: read =====
curl -i -u %AUTH% %BASE%/students
echo.
curl -i -u %AUTH% %BASE%/students/%ID%
echo.
echo ===== Exp 8: update =====
curl -i -u %AUTH% -X PUT %BASE%/students/%ID% -H "Content-Type: application/json" -d "{\"name\":\"Karan Sharma\",\"email\":\"karan.sharma@example.com\"}"
echo.
echo ===== Exp 7: invalid data (expect 400) =====
curl -i -u %AUTH% -X POST %BASE%/students -H "Content-Type: application/json" -d "{\"name\":\"\",\"email\":\"not-an-email\"}"
echo.
curl -i -u %AUTH% -X PUT %BASE%/students/%ID% -H "Content-Type: application/json" -d "{\"name\":\"\",\"email\":\"invalid-email\"}"
echo.
echo ===== Exp 5: search, pagination, sorting =====
curl -u %AUTH% %BASE%/students/search/name/Rahul
echo.
curl -u %AUTH% %BASE%/students/search/name/contains/Ra
echo.
curl -u %AUTH% %BASE%/students/search/email/priya@example.com
echo.
curl -u %AUTH% "%BASE%/students/page?page=0&size=2"
echo.
curl -u %AUTH% "%BASE%/students/page?page=1&size=2"
echo.
curl -u %AUTH% %BASE%/students/sort/name
echo.
echo ===== Exp 6: courses for student 1 =====
curl -u %AUTH% -X POST %BASE%/students/1/courses -H "Content-Type: application/json" -d "{\"courseName\":\"Enterprise Java\",\"credits\":4}"
echo.
curl -u %AUTH% -X POST %BASE%/students/1/courses -H "Content-Type: application/json" -d "{\"courseName\":\"Database Management Systems\",\"credits\":3}"
echo.
curl -u %AUTH% %BASE%/students/1
echo.
curl -u %AUTH% %BASE%/courses
echo.
echo ===== Exp 3/8: delete, then verify 404 =====
curl -i -u %AUTH% -X DELETE %BASE%/students/%ID%
echo.
curl -i -u %AUTH% %BASE%/students/%ID%
echo.
