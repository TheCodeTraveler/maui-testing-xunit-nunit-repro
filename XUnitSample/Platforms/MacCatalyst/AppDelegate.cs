using Foundation;
using Microsoft.Maui.Testing;

namespace XUnitSample;

[Register("AppDelegate")]
public sealed class AppDelegate : MauiTestAppDelegate
{
    protected override MauiTestApp CreateMauiTestApp() => MauiProgram.CreateMauiTestApp();
}
