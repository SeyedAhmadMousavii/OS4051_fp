# Stage 3 — Evaluation Report

## 1. Mutex Race Test

Command:
- mutexrace

Result:
- PASS

Both processes successfully entered and returned from mutexlab.
The final output was mutexrace: PASS.

Evidence:
- report_stage_3/01_mutexrace_pass.png

## 2. Usertests

Command:
- usertests

Result:
- ALL TESTS PASSED

All usertests completed successfully, including disk-full and inode-exhaustion tests.

Evidence:
- report_stage_3/02_usertests_pass.png

## 3. Crash Tests

Command:
- python3 test-xv6.py crash

Result:
- PASS

The crash recovery tests completed successfully.
The log recovery test and both orphaned-file recovery tests returned OK.

Evidence:
- report_stage_3/03_crash_tests.log

## 4. Conclusion

All three evaluation categories completed successfully:
- Mutex race test
- Standard usertests
- Crash recovery tests

No test failure was observed in the recorded results.
