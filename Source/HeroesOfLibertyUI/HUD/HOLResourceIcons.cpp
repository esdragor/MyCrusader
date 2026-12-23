#include "HUD/HOLResourceIcons.h"

#include "Engine/Texture2D.h"
#include "Match/HOLResources.h"
#include "UObject/UObjectGlobals.h"

namespace
{
	constexpr int32 NumResources = 4;

	/** FScopedIconPathOverride's paths, by resource number (empty: none). */
	FString& OverridePath(const int32 Index)
	{
		static FString Paths[NumResources];
		return Paths[Index];
	}
}

FString HOLResourceIcons::GetIconPath(const EHOLResource Resource)
{
	// RED STUB (GLORFINDEL-1700r): no path yet.
	const int32 Index = static_cast<int32>(Resource);
	if (Index < 0 || Index >= NumResources)
	{
		return FString();
	}
	return OverridePath(Index);
}

UTexture2D* HOLResourceIcons::LoadIcon(const EHOLResource Resource)
{
	const FString Path = GetIconPath(Resource);
	return Path.IsEmpty() ? nullptr : LoadTextureIfExists(Path);
}

UTexture2D* HOLResourceIcons::LoadTextureIfExists(const FString& ObjectPath)
{
	// RED STUB (GLORFINDEL-1700r): loads without checking (a missing texture warns).
	return ObjectPath.IsEmpty() ? nullptr : LoadObject<UTexture2D>(nullptr, *ObjectPath);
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
