#pragma once

#include "CoreMinimal.h"
#include "GameFramework/SaveGame.h"
#include "CloudHarborsSaveGame.generated.h"

UCLASS()
class CLOUDHARBORS_API UCloudHarborsSaveGame : public USaveGame
{
    GENERATED_BODY()

public:
    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    int32 Gold = 240;

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    int32 CloudShards = 12;

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    int32 RareCrystals = 4;

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    int32 HeroLevel = 1;

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    int32 RodLevel = 1;

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    TArray<int32> UnlockedRegions = {1};

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    TArray<FString> UnlockedCompanions = {TEXT("sifan")};

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    TMap<FString, int32> IslandBuildingLevels;

    UPROPERTY(BlueprintReadWrite, Category = "CloudHarbors|Save")
    TMap<FString, int32> FishInventory;
};
