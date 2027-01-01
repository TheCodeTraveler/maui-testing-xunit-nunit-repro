using Microsoft.Maui.Testing;

namespace XUnitSample;

public static class MauiProgram
{
    public static MauiTestApp CreateMauiTestApp()
    {
        // iOS and Mac Catalyst have no console input, and xUnit reads Console.In.
        Console.SetIn(TextReader.Null);

        var builder = MauiTestApp.CreateBuilder();

        builder.ConfigureTestApplication(Xunit.MicrosoftTestingPlatform.TestPlatformTestFramework.RunAsync);

        return builder.Build();
    }
}
