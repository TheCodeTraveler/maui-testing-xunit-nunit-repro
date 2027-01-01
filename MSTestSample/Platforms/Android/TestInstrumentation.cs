using Android.App;
using Android.Runtime;
using Microsoft.Maui.Testing;

namespace MSTestSample;

[Instrumentation(Name = "com.companyname.mstestsample.TestInstrumentation")]
public sealed class TestInstrumentation : MauiTestInstrumentation
{
    public TestInstrumentation(IntPtr handle, JniHandleOwnership ownership)
        : base(handle, ownership)
    {
    }

    protected override MauiTestApp CreateMauiTestApp() => MauiProgram.CreateMauiTestApp();
}
