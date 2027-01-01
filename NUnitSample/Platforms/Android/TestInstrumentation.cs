using Android.App;
using Android.Runtime;
using Microsoft.Maui.Testing;

namespace NUnitSample;

[Instrumentation(Name = "com.companyname.nunitsample.TestInstrumentation")]
public sealed class TestInstrumentation : MauiTestInstrumentation
{
    public TestInstrumentation(IntPtr handle, JniHandleOwnership ownership)
        : base(handle, ownership)
    {
    }

    protected override MauiTestApp CreateMauiTestApp() => MauiProgram.CreateMauiTestApp();
}
