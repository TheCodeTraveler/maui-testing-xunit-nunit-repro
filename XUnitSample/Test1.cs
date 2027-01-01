namespace XUnitSample;

public sealed class Test1
{
    [Fact]
    public void LabelText_CanBeSetAndRead()
    {
        var label = new Label
        {
            Text = "Hello, .NET MAUI!",
        };

        Assert.Equal("Hello, .NET MAUI!", label.Text);
    }

    // The second row fails on purpose, to show that a failure is reported.
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    public void Number_IsOne(int number) => Assert.Equal(1, number);

    [Fact]
    public async Task InvokeOnMainThread_RunsOnMainThread() =>
        Assert.True(await MainThread.InvokeOnMainThreadAsync(() => MainThread.IsMainThread));
}
