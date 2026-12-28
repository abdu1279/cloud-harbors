using UnrealBuildTool;
using System.Collections.Generic;

public class CloudHarborsTarget : TargetRules
{
    public CloudHarborsTarget(TargetInfo Target) : base(Target)
    {
        Type = TargetType.Game;
        DefaultBuildSettings = BuildSettingsVersion.V5;
        IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_4;
        ExtraModuleNames.Add("CloudHarbors");
    }
}
