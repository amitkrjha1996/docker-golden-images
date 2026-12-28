var builder = WebApplication.CreateBuilder(args);
var app = builder.Build();

app.MapGet("/", () => Results.Text("Hello from the Golden .NET 10 sample."));
app.MapGet("/health", () => Results.Json(new
{
    status = "healthy",
    framework = System.Runtime.InteropServices.RuntimeInformation.FrameworkDescription
}));

app.Run();
