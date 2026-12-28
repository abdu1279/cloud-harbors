using UnrealBuildTool;

public class CloudHarbors : ModuleRules
{
    public CloudHarbors(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new string[] {
            "Core", "CoreUObject", "Engine", "InputCore", "Paper2D", "UMG", "EnhancedInput"
        });
    }
}
