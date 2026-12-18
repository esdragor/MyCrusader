// Copyright Epic Games, Inc. All Rights Reserved.

#include "Map/HOLCampLayout.h"

AHOLCampLayout::AHOLCampLayout()
{
	PrimaryActorTick.bCanEverTick = false;
	// Data for the server: the camps are the simulation's (a client receives the views of the camps it has in sight, N7).
	bNetLoadOnClient = false;
	SetCanBeDamaged(false);
	RootComponent = CreateDefaultSubobject<USceneComponent>(TEXT("Root"));
}
