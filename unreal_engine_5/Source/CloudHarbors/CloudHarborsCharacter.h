#pragma once

#include "CoreMinimal.h"
#include "PaperCharacter.h"
#include "CloudHarborsCharacter.generated.h"

UCLASS()
class CLOUDHARBORS_API ACloudHarborsCharacter : public APaperCharacter
{
    GENERATED_BODY()

public:
    ACloudHarborsCharacter();

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "CloudHarbors|Stats")
    int32 MaxHealth = 120;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "CloudHarbors|Stats")
    int32 CurrentHealth = 120;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "CloudHarbors|Combat")
    int32 AttackDamage = 25;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "CloudHarbors|Movement")
    float DodgeImpulse = 950.0f;

    UFUNCTION(BlueprintCallable, Category = "CloudHarbors|Combat")
    void PerformLightAttack();

    UFUNCTION(BlueprintCallable, Category = "CloudHarbors|Combat")
    void PerformHeavyAttack();

    UFUNCTION(BlueprintCallable, Category = "CloudHarbors|Movement")
    void PerformDodge();

    UFUNCTION(BlueprintCallable, Category = "CloudHarbors|Stats")
    void ApplyHeroDamage(int32 Amount);

protected:
    virtual void BeginPlay() override;
    bool bIsInvulnerable = false;
    int32 ComboStep = 0;
};
