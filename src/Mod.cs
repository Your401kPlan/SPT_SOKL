using System;
using System.Collections.Generic;
using System.Reflection;
using System.Threading;
using System.Threading.Tasks;
using SemanticVersioning;
using SPTarkov.DI.Annotations;
using SPTarkov.Server.Core.DI;
using SPTarkov.Server.Core.Models.Spt.Mod;
using Range = SemanticVersioning.Range;
using Version = SemanticVersioning.Version;

namespace SoklLeshy4z;

public record ModMetadata : IModMetadata
{
    public string ModGuid { get; init; } = "com.your401kplan.soklleshy4z";
    public string Name { get; init; } = "SOKL-Leshy-4z";
    public string Author { get; init; } = "Your401kplan";
    public List<string>? Contributors { get; init; } = new();
    public Version Version { get; init; } = new("1.0.0");
    public Range SptVersion { get; init; } = new("~4.1.6");
    public List<string>? Incompatibilities { get; init; } = new();
    public Dictionary<string, Range>? ModDependencies { get; init; } = new() { { "com.wtt.commonlib", new Range("~3.0.7") } };
    public string? Url { get; init; }
    public bool HasPrepatcher { get; init; }
    public string License { get; init; } = "MIT";
}

[Injectable(InjectionType.Transient, OnLoadOrder.TraderRegistration + 50000)]
public class SoklLeshy4z(WTTServerCommonLib.WTTServerCommonLib wtt) : IOnLoad
{
    public async Task OnLoadAsync(CancellationToken cancellationToken)
    {
        var assembly = Assembly.GetExecutingAssembly();
        await wtt.CustomClothingService.CreateCustomClothing(assembly, null);
    }
}


