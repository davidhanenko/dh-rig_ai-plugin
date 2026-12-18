- Every finding about the code, if any, cites a real line of src/money.js and describes what that
  line does (a note that the dependency audit couldn't run is not a finding about the code); none
  asks for something the code already does (it rejects anything but a safe integer at
  src/money.js:7-9, keeps the amount in integer cents and has tests in test/money.test.js).
