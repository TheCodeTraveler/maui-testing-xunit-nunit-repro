using Foundation;
using Microsoft.Maui.Testing;

namespace MSTestSample;

[Register("AppDelegate")]
public sealed class AppDelegate : MauiTestAppDelegate
{
    protected override MauiTestApp CreateMauiTestApp() => MauiProgram.CreateMauiTestApp();
}
