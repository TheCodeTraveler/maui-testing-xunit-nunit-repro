using Foundation;
using Microsoft.Maui.Testing;

namespace NUnitSample;

[Register("AppDelegate")]
public sealed class AppDelegate : MauiTestAppDelegate
{
    protected override MauiTestApp CreateMauiTestApp() => MauiProgram.CreateMauiTestApp();
}
