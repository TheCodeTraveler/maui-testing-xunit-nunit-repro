namespace NUnitSample;

[TestFixture]
public sealed class Test1
{
    [Test]
    public void LabelText_CanBeSetAndRead()
    {
        var label = new Label
        {
            Text = "Hello, .NET MAUI!",
        };

        Assert.That(label.Text, Is.EqualTo("Hello, .NET MAUI!"));
    }

    // The second case fails on purpose, to show that a failure is reported.
    [TestCase(1)]
    [TestCase(2)]
    public void Number_IsOne(int number) => Assert.That(number, Is.EqualTo(1));

    [Test]
    public async Task InvokeOnMainThread_RunsOnMainThread() =>
        Assert.That(await MainThread.InvokeOnMainThreadAsync(() => MainThread.IsMainThread), Is.True);
}
