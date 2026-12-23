#include "HUD/HOLResourceIcons.h"

#include "Engine/Texture2D.h"
#include "Match/HOLResources.h"
#include "Misc/PackageName.h"
#include "UObject/UObjectGlobals.h"

namespace
{
	constexpr int32 NumResources = 4;
	/** The icons' folder and the textures' names, T_Res_<word> (the user's decision of 2026-12-23). */
	constexpr const TCHAR* IconFolder = TEXT("/Game/UI/Icons/Resources");
	const TCHAR* const ResourceWords[NumResources] = { TEXT("Food"), TEXT("Wood"), TEXT("Stone"), TEXT("Gold") };

	/** FScopedIconPathOverride's paths, by resource number (empty: none). */
	FString& OverridePath(const int32 Index)
	{
		static FString Paths[NumResources];
		return Paths[Index];
	}
}

FString HOLResourceIcons::GetIconPath(const EHOLResource Resource)
{
	const int32 Index = static_cast<int32>(Resource);
	if (Index < 0 || Index >= NumResources)
	{
		return FString();
	}
	if (!OverridePath(Index).IsEmpty())
	{
		return OverridePath(Index);
	}
	return FString::Printf(TEXT("%s/T_Res_%s.T_Res_%s"), IconFolder, ResourceWords[Index], ResourceWords[Index]);
}

UTexture2D* HOLResourceIcons::LoadIcon(const EHOLResource Resource)
{
	const FString Path = GetIconPath(Resource);
	return Path.IsEmpty() ? nullptr : LoadTextureIfExists(Path);
}

UTexture2D* HOLResourceIcons::LoadTextureIfExists(const FString& ObjectPath)
{
	if (ObjectPath.IsEmpty())
	{
		return nullptr;
	}
	// Already in memory: no disk access. Otherwise the package's existence first (editor: the content folder; cooked game: the package store), so a texture not
	// imported yet costs no "Failed to find object" warning. Called on every refresh of a Market cell: the answer for a missing package is not cached, the test is cheap
	// and an icon imported while the editor runs shows at the next refresh.
	if (UTexture2D* Loaded = FindObject<UTexture2D>(nullptr, *ObjectPath))
	{
		return Loaded;
	}
	if (!FPackageName::DoesPackageExist(FPackageName::ObjectPathToPackageName(ObjectPath)))
	{
		return nullptr;
	}
	return LoadObject<UTexture2D>(nullptr, *ObjectPath);
}

HOLResourceIcons::FScopedIconPathOverride::FScopedIconPathOverride(const EHOLResource InResource, const FString& Path)
{
	const int32 Resource = static_cast<int32>(InResource);
	if (Resource >= 0 && Resource < NumResources)
	{
		Index = Resource;
		Previous = OverridePath(Index);
		OverridePath(Index) = Path;
	}
}

HOLResourceIcons::FScopedIconPathOverride::~FScopedIconPathOverride()
{
	if (Index != INDEX_NONE)
	{
		OverridePath(Index) = Previous;
	}
}

FString UHOLResourceIconsLibrary::GetIconPath(const int32 Resource)
{
	return Resource >= 0 && Resource < NumResources ? HOLResourceIcons::GetIconPath(static_cast<EHOLResource>(Resource)) : FString();
}

UTexture2D* UHOLResourceIconsLibrary::LoadIcon(const int32 Resource)
{
	return Resource >= 0 && Resource < NumResources ? HOLResourceIcons::LoadIcon(static_cast<EHOLResource>(Resource)) : nullptr;
}
