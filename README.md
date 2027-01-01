# xUnit v3 and NUnit inside Microsoft.Maui.Testing

`dotnet new mauitest` makes an MSTest project and has no option for another framework. xUnit v3 and NUnit do run inside Microsoft.Maui.Testing today on iOS and Mac Catalyst, but only after changes by hand, which this repo shows and checks.

## Run it

```console
cd XUnitSample
dotnet test -f net11.0-maccatalyst
```

Use `NUnitSample` for NUnit, and `MSTestSample` for the template's own framework. For iOS, add `-f net11.0-ios --device <simulator id>` instead.

- **Expected one day:** `dotnet new mauitest --test-framework xunit` (or `nunit`) makes a project like `XUnitSample` that needs no change.
- **Today:** the template has no such option. With the changes below, both frameworks run 4 tests: 3 pass, and 1 fails on purpose.

Needs: macOS, Xcode 27.2, and .NET SDK 11.0.100 with workload set 11.0.100.1 (both in `global.json`). `dotnet workload install maui` in this folder installs that set.

## The changes by hand

Each project started as the output of `dotnet new mauitest` (first commit). The second commit keeps iOS and Mac Catalyst and pins .NET MAUI Controls 11.0.20, because the template's `$(MauiVersion)` (11.0.0 with this workload set) is older than Microsoft.Maui.Testing needs. Then one commit per framework shows every change:

- **xUnit v3:** commit "XUnitSample: set up xUnit v3 by hand"
  - `xunit.v3.core.mtp-v2` with `ExcludeAssets="build;buildTransitive"`, and `xunit.v3.assert`
  - `Console.SetIn(TextReader.Null);` before the tests start (the build warns with CA1416)
  - `ConfigureTestApplication(Xunit.MicrosoftTestingPlatform.TestPlatformTestFramework.RunAsync)`
  - `IsTestingPlatformApplication` = `true`, `GenerateTestingPlatformEntryPoint` = `false`, `RunWithOpen` = `false`
- **NUnit:** commit "NUnitSample: set up NUnit by hand"
  - `NUnit` 5.1.0, `NUnit3TestAdapter` 5.2.0, `Microsoft.Testing.Extensions.VSTestBridge` 2.3.2
  - `AddNUnit(...)`
  - `EnableNUnitRunner` = `true`, `GenerateTestingPlatformEntryPoint` = `false`, `RunWithOpen` = `false`

## What happens without them

`./check.sh <ios|maccatalyst> <case>` changes one thing in a copy of a project and checks the result. For iOS, set `DEVICE` to a simulator id first.

| Case | The one change | Result |
| --- | --- | --- |
| `xunit-plain-reference` | No `ExcludeAssets` | The build fails: "xUnit.net v3 test projects must build an app host" |
| `xunit-no-console-input` | No `Console.SetIn` | No test runs. `Console.In` throws `PlatformNotSupportedException` |
| `nunit-readme-versions` | The package versions that the [README of Microsoft.Maui.Testing](https://github.com/dotnet/maui-labs/blob/ce18150fc248e0239d2ee69d23c368434549246f/src/Testing/README.md#L82-L100) names: NUnit 4.4.0, adapter 6.2.0 | No test runs. `Console.CancelKeyPress` throws `PlatformNotSupportedException` |
| `nunit-newest-adapter` | Adapter 6.4.0, the newest release | The same |
| `nunit-no-bridge-version` | No `Microsoft.Testing.Extensions.VSTestBridge` 2.3.2 | No test runs. Adapter 5.2.0 brings version 1.9.0, which doesn't fit the Microsoft.Testing.Platform 2.3.2 that Microsoft.Maui.Testing brings (`TypeLoadException`) |
| `xunit-run-with-open`, `nunit-run-with-open` (Mac Catalyst) | `RunWithOpen` = `true` | No test is reported. With NUnit, the app also keeps running |

On iOS, `dotnet test` doesn't print the exceptions. `dotnet run` does.

The `Console.CancelKeyPress` problem is known: [nunit/nunit3-vs-adapter#1549](https://github.com/nunit/nunit3-vs-adapter/issues/1549).

The workflow runs all of this on iOS and Mac Catalyst. It is green only while every case ends as written here.

## Not covered

Android, Windows, Release builds, trimming and NativeAOT. In a separate trial, neither framework ran a test on Android.

Issue: https://github.com/dotnet/maui-labs/issues/1137
