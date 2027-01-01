#!/usr/bin/env bash
# usage: ./check.sh <ios|maccatalyst> <case>   (iOS also needs DEVICE=<simulator id>)
# Exit 0 only when the case ends the way README.md says.
set -u
platform=$1
case_name=$2
root=$(cd "$(dirname "$0")" && pwd)
out="$root/artifacts/$case_name-$platform"
rm -rf "$out"
mkdir -p "$out"

project() { # copies a project so that one thing can be changed in it
  rsync -a --exclude bin --exclude obj "$root/$1/" "$out/$1/"
  echo "$out/$1"
}

edit() { # edit <sed script> <file>; fails when the script changes nothing
  sed "$1" "$2" > "$2.new"
  if cmp -s "$2" "$2.new"; then echo "Nothing to change in $2"; exit 1; fi
  mv "$2.new" "$2"
}

properties=()
case $case_name in
  mstest) dir="$root/MSTestSample" ;;
  xunit) dir="$root/XUnitSample" ;;
  nunit) dir="$root/NUnitSample" ;;
  xunit-plain-reference)
    dir=$(project XUnitSample)
    edit 's/ ExcludeAssets="build;buildTransitive"//' "$dir/XUnitSample.csproj" ;;
  xunit-no-console-input)
    dir=$(project XUnitSample)
    edit '/Console.SetIn/d' "$dir/MauiProgram.cs" ;;
  nunit-readme-versions)
    dir=$(project NUnitSample)
    edit 's/Include="NUnit" Version="[^"]*"/Include="NUnit" Version="4.4.0"/' "$dir/NUnitSample.csproj"
    edit 's/Include="NUnit3TestAdapter" Version="[^"]*"/Include="NUnit3TestAdapter" Version="6.2.0"/' "$dir/NUnitSample.csproj"
    # The README does not name this package; the adapter brings the version that it needs.
    edit '/Include="Microsoft.Testing.Extensions.VSTestBridge"/d' "$dir/NUnitSample.csproj" ;;
  nunit-newest-adapter)
    dir=$(project NUnitSample)
    edit 's/Include="NUnit3TestAdapter" Version="[^"]*"/Include="NUnit3TestAdapter" Version="6.4.0"/' "$dir/NUnitSample.csproj"
    edit '/Include="Microsoft.Testing.Extensions.VSTestBridge"/d' "$dir/NUnitSample.csproj" ;;
  nunit-no-bridge-version)
    dir=$(project NUnitSample)
    edit '/Include="Microsoft.Testing.Extensions.VSTestBridge"/d' "$dir/NUnitSample.csproj" ;;
  xunit-run-with-open)
    dir=$(project XUnitSample)
    properties=(-p:RunWithOpen=true) ;;
  nunit-run-with-open)
    dir=$(project NUnitSample)
    properties=(-p:RunWithOpen=true) ;;
  *) echo "Unknown case: $case_name"; exit 1 ;;
esac

arguments=(-f "net11.0-$platform")
if [ "$platform" = ios ]; then
  arguments+=(--device "${DEVICE:?set DEVICE to a simulator id}")
else
  # After a crash, macOS asks whether to reopen windows, and the next start of that app waits for an answer.
  for app in mstestsample xunitsample nunitsample; do
    defaults write "com.companyname.$app" ApplePersistenceIgnoreState -bool YES
  done
  # Without it, the app writes its results to the user's Documents folder.
  arguments+=(--results-directory "$out/results")
fi

log="$out/dotnet-test.log"
run_tests() {
  (cd "$dir" && dotnet test "${arguments[@]}" ${properties[@]+"${properties[@]}"}) > "$log" 2>&1
  code=$?
  cat "$log"
}
run_tests
# Seen on a GitHub runner: Apple's device service is slow to start, and the app is never launched.
if grep -q 'Timed out waiting for CoreDeviceService' "$log"; then
  echo "CoreDeviceService timed out. Running $case_name once more."
  run_tests
fi
# On a GitHub runner the SDK colors its output, and the codes would hide words from the checks.
LC_ALL=C sed $'s/\033\\[[0-9;]*m//g' "$log" > "$log.plain" && mv "$log.plain" "$log"
# An app that `open` started is still running: stop only the one that this case built.
case $case_name in *-run-with-open) pkill -f "$dir/bin/" || true ;; esac

has() { grep -Eq "$1" "$log"; }
fail() { echo "FAILED: $case_name on $platform, exit code $code: $1"; exit 1; }

case $case_name in
  mstest)
    [ $code -eq 0 ] && has '^ *total: 1$' && has '^ *succeeded: 1$' || fail "expected 1 test to pass" ;;
  xunit|nunit)
    [ $code -eq 2 ] && has '^ *total: 4$' && has '^ *failed: 1$' && has '^ *succeeded: 3$' \
      || fail "expected 4 tests, 3 passed and 1 failed on purpose" ;;
  xunit-plain-reference)
    [ $code -ne 0 ] && has 'must build an app host' || fail "expected the build to ask for an app host" ;;
  xunit-run-with-open|nunit-run-with-open)
    [ $code -ne 0 ] && has '^ *total: 0$' || fail "expected no test to run" ;;
  xunit-no-console-input)
    [ $code -ne 0 ] && has '^ *total: 0$' || fail "expected no test to run"
    # Only Mac Catalyst prints the app's exception.
    [ "$platform" = ios ] || has 'System.Console.get_In' || fail "expected Console.In to throw" ;;
  nunit-no-bridge-version)
    [ $code -ne 0 ] && has '^ *total: 0$' || fail "expected no test to run"
    [ "$platform" = ios ] || has 'TypeLoadException' || fail "expected a TypeLoadException" ;;
  nunit-readme-versions|nunit-newest-adapter)
    [ $code -ne 0 ] && has '^ *total: 0$' || fail "expected no test to run"
    [ "$platform" = ios ] || has 'System.Console.add_CancelKeyPress' || fail "expected Console.CancelKeyPress to throw" ;;
esac
echo "OK: $case_name on $platform ended as expected (exit code $code)"
