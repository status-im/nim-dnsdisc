# Package

packageName   = "dnsdisc"
version       = "0.1.2"
author        = "Status Research & Development GmbH"
description   = "Nim discovery library supporting EIP-1459"
license       = "MIT or Apache License 2.0"

# Dependencies

requires "nim >= 2.2.0",
  "bearssl >= 0.2.0",
  "chronicles >= 0.12.0",
  "chronos >= 4.0.0",
  "eth >= 0.9.0",
  "nimcrypto >= 0.7.0",
  "results >= 0.5.0",
  "secp256k1 >= 0.6.0",
  "stew >= 0.5.0",
  "testutils >= 0.8.0",
  "unittest2 >= 0.2.0"

when withDir(thisDir(), system.fileExists("nimbus-build-system.paths")):
  if getEnv("NIMBUS_BUILD_SYSTEM") == "yes":
    include "nimbus-build-system.paths"

# Helper functions
proc buildBinary(name: string, srcDir = "./", params = "", lang = "c") =
  if not dirExists "build":
    mkDir "build"
  # allow something like "nim nimbus --verbosity:0 --hints:off nimbus.nims"
  var extra_params = params
  for i in 2..<paramCount():
    extra_params &= " " & paramStr(i)
  exec "nim " & lang & " --mm:refc --out:build/" & name & " " & extra_params & " " & srcDir & name & ".nim"
  exec "nim " & lang & " --mm:orc --out:build/"  & name & " " & extra_params & " " & srcDir & name & ".nim"

proc test(name: string, params = "-d:chronicles_log_level=DEBUG", lang = "c") =
  # XXX: When running `> NIM_PARAMS="-d:chronicles_log_level=INFO" make test2`
  # I expect compiler flag to be overridden, however it stays with whatever is
  # specified here.
  exec "nim " & lang & " --mm:refc -r " & params & " tests/" & name & ".nim"
  exec "nim " & lang & " --mm:orc -r "  & params & " tests/" & name & ".nim"

task creator, "Build DNS discovery tree creator":
  buildBinary "tree_creator", "dnsdisc/creator/", "-d:chronicles_log_level=DEBUG -d:chronosStrictException"

task test, "Build & run all DNS discovery tests":
  test "all_tests"
