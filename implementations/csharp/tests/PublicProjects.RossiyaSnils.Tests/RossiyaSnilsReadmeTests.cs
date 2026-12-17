// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
using System.Linq;
using Xunit;

namespace PublicProjects.Tests;

public class RossiyaSnilsReadmeTests
{
    /// <summary>README: 1. Validate what the user typed</summary>
    [Fact]
    public void Tutorial1()
    {
        var typed = "112-233-445 95";
        if (RossiyaSnils.Validate(typed) is null)
        {
            // Accept the value.
        }
        Assert.True(RossiyaSnils.IsValid(typed));
    }

    /// <summary>README: 2. Tell the user what is wrong</summary>
    [Fact]
    public void Tutorial2()
    {
        static string Message(RossiyaSnilsError error) => error switch
        {
                RossiyaSnilsError.Characters => "This number contains characters that are not allowed.",
                RossiyaSnilsError.Length => "This number has the wrong number of characters.",
                RossiyaSnilsError.Checksum => "This number looks mistyped: its check digit does not match.",
                RossiyaSnilsError.Date => "The date of birth in this number is not a real date.",
                RossiyaSnilsError.Structure => "This number does not follow the issuing rules.",
            _ => "This number is not valid.",
        };

        var error = RossiyaSnils.Validate("\u00a712-233-445 95");
        Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
    }

    /// <summary>README: 3. Keep the validated value</summary>
    [Fact]
    public void Tutorial3()
    {
        static string Record(RossiyaSnils id) => $"stored {id.Value.Length} characters";

        var id = RossiyaSnils.Parse("112-233-445 95");
        Assert.Equal("11223344595", id.Value);
        Assert.Equal("stored 11 characters", Record(id));
    }

    /// <summary>README: 4. Normalize before storing</summary>
    [Fact]
    public void Tutorial4()
    {
        Assert.Equal("11223344595", RossiyaSnils.Compact("112-233-445 95"));
    }

    /// <summary>README: 5. Check many values at once</summary>
    [Fact]
    public void Tutorial5()
    {
        string[] inputs = ["112-233-445 95", "\u00a712-233-445 95", ""];
        var accepted = inputs.Where(RossiyaSnils.IsValid).ToArray();
        Assert.Equal(new[] { "112-233-445 95" }, accepted);

        var problems = inputs.Select(RossiyaSnils.Validate).Where(error => error is not null).ToArray();
        Assert.Equal(2, problems.Length);
    }

    /// <summary>README: 6. Catch an invalid value</summary>
    [Fact]
    public void Tutorial6()
    {
        var thrown = Assert.Throws<RossiyaSnilsException>(() => RossiyaSnils.Parse("\u00a712-233-445 95"));
        Assert.Equal(RossiyaSnilsError.Characters, thrown.Error);
        Assert.False(RossiyaSnils.TryParse("\u00a712-233-445 95", out _));
    }
}
