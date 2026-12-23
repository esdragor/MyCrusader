#pragma once

#include "CoreMinimal.h"
#include "Kismet/BlueprintFunctionLibrary.h"
#include "HOLResourceIcons.generated.h"

class UTexture2D;
enum class EHOLResource : uint8;

/**
 * GLORFINDEL-1700r (Placeholders.txt « Icônes des ressources », the user's decision of 2026-12-23): the four resources' 2D icons,
 * /Game/UI/Icons/Resources/T_Res_<Food|Wood|Stone|Gold> (generated on 2026-12-27, prompts in Saved/IconesRessources_2026-12-24/prompts.txt).
 * The ONE source of their paths, read by the Market's trade cells (UHOLGridCell::SetGain, D781) and by the script's top bar (HOLTopBar.as,
 * through UHOLResourceIconsLibrary). While a texture is not imported, LoadIcon gives nullptr without a warning (the package's existence is
 * checked before LoadObject) and each place keeps its coloured square.
 * C++, not script: the grid cell (a C++ widget) reads it, and the script has no quiet existence test of a package (a binding to expose).
 */
namespace HOLResourceIcons
{
	/** The object path of the resource's icon, "/Game/UI/Icons/Resources/T_Res_Wood.T_Res_Wood"; empty for a value outside the four. */
	HEROESOFLIBERTYUI_API FString GetIconPath(EHOLResource Resource);

	/** The resource's icon, nullptr while its texture is not imported (quiet: no "Failed to find object" warning). */
	HEROESOFLIBERTYUI_API UTexture2D* LoadIcon(EHOLResource Resource);

	/** The texture at ObjectPath when its package exists, nullptr otherwise, without a warning in the log. */
	HEROESOFLIBERTYUI_API UTexture2D* LoadTextureIfExists(const FString& ObjectPath);

	/** Tests only: GetIconPath gives Path for Resource while this lives (an imported texture stands in for an icon not made yet). */
	struct HEROESOFLIBERTYUI_API FScopedIconPathOverride
	{
		FScopedIconPathOverride(EHOLResource InResource, const FString& Path);
		~FScopedIconPathOverride();

	private:
		int32 Index = INDEX_NONE;
		FString Previous;
	};
}

/** HOLResourceIcons for Angelscript (HOLTopBar.as): the resource comes as its number, 0 food, 1 wood, 2 stone, 3 gold. Wrappers only. */
UCLASS()
class HEROESOFLIBERTYUI_API UHOLResourceIconsLibrary : public UBlueprintFunctionLibrary
{
	GENERATED_BODY()

public:
	/** HOLResourceIcons::GetIconPath of the resource number Resource (empty outside 0..3). */
	UFUNCTION(BlueprintPure, Category = "HeroesOfLiberty|ResourceIcons")
	static FString GetIconPath(int32 Resource);

	/** HOLResourceIcons::LoadIcon of the resource number Resource: nullptr while its texture is not imported, or outside 0..3. */
	UFUNCTION(BlueprintCallable, Category = "HeroesOfLiberty|ResourceIcons")
	static UTexture2D* LoadIcon(int32 Resource);
};
