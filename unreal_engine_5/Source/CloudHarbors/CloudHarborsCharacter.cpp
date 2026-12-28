#include "CloudHarborsCharacter.h"
#include "GameFramework/CharacterMovementComponent.h"

ACloudHarborsCharacter::ACloudHarborsCharacter()
{
    JumpMaxCount = 2; // Double Jump enabled
    GetCharacterMovement()->bConstrainToPlane = true;
    GetCharacterMovement()->SetPlaneConstraintNormal(FVector(0.f, -1.f, 0.f));
    GetCharacterMovement()->GravityScale = 2.0f;
    GetCharacterMovement()->JumpZVelocity = 680.f;
    GetCharacterMovement()->AirControl = 0.85f;
}

void ACloudHarborsCharacter::BeginPlay()
{
    Super::BeginPlay();
    CurrentHealth = MaxHealth;
}

void ACloudHarborsCharacter::PerformLightAttack()
{
    ComboStep = (ComboStep + 1) % 3;
    // Trigger Paper2D flipbook attack montage & radial hit trace in Blueprint subclass
}

void ACloudHarborsCharacter::PerformHeavyAttack()
{
    // Heavy Wind-Blade burst dealing 2x AttackDamage
}

void ACloudHarborsCharacter::PerformDodge()
{
    bIsInvulnerable = true;
    const FVector Forward = GetActorForwardVector();
    LaunchCharacter(Forward * DodgeImpulse, true, false);
}

void ACloudHarborsCharacter::ApplyHeroDamage(int32 Amount)
{
    if (bIsInvulnerable || CurrentHealth <= 0) return;
    CurrentHealth = FMath::Max(0, CurrentHealth - Amount);
}
