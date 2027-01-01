using Microsoft.Maui.Testing;
using NUnit.VisualStudio.TestAdapter.TestingPlatformAdapter;

namespace NUnitSample;

public static class MauiProgram
{
    public static MauiTestApp CreateMauiTestApp()
    {
        var builder = MauiTestApp.CreateBuilder();

        builder.ConfigureTestApplication(testApplication =>
            testApplication.AddNUnit(() => [typeof(MauiProgram).Assembly]));

        return builder.Build();
    }
}
