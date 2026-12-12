// D656 at the applier's seam (BiomeInProgress.md): the colour the loaded map's baked identity decor (the Cols' rocks, El Dorado's reeds: the
// "Decor_<kind>" components of the baked Decor actor, a matte material of one linear colour each) takes in a biome. The rule itself
// (HOLBiome::RecolorIdentity) is tested in HOLBiomeRules_Test.as; these tests hold the CONVERSION between the material's linear colour and the
// rule's 8-bit sRGB pieces, and that the applier's function goes through the rule (a snow rock really comes out whiter).

// The baked rocks' dark brown (Tools/Editor/maps/common.py DECOR_KINDS "Stone").
FLinearColor BakedRock()
{
	return FLinearColor(0.036f, 0.031f, 0.024f, 1.0f);
}

// The snow whitens the Cols' rocks: every channel of the baked rock goes up, none past 1, the colour stays opaque.
void Test_IdentityColorSnowWhitensTheRocks(FUnitTest& T)
{
	FLinearColor Rock = BakedRock();
	FLinearColor Snowy = HOLBiomeApply::IdentityColorOf(HOLBiome::Snow, Rock);
	T.AssertTrue(Snowy.R > Rock.R && Snowy.G > Rock.G && Snowy.B > Rock.B, f"the rock is whiter in snow ({Snowy.R}, {Snowy.G}, {Snowy.B})");
	T.AssertTrue(Snowy.R <= 1.0f && Snowy.G <= 1.0f && Snowy.B <= 1.0f, "no channel past 1");
	T.AssertTrue(Math::Abs(Snowy.A - 1.0f) < 0.0005f, "the colour stays opaque");
}

// The dark forest darkens the same rock; the fresh grass leaves it as it was (within the 8-bit round trip).
void Test_IdentityColorForestDarkensGrassKeeps(FUnitTest& T)
{
	FLinearColor Rock = BakedRock();
	// The dark forest's tint (40, 52, 44) is darker than a light baked piece (the sand boulder, 0.33 0.23 0.11), not than the dark rock itself.
	FLinearColor Sand = FLinearColor(0.330f, 0.230f, 0.110f, 1.0f);
	FLinearColor Dark = HOLBiomeApply::IdentityColorOf(HOLBiome::DarkForest, Sand);
	T.AssertTrue(Dark.R < Sand.R && Dark.G < Sand.G && Dark.B < Sand.B, f"the sand boulder is darker in the dark forest ({Dark.R}, {Dark.G}, {Dark.B})");
	FLinearColor Fresh = HOLBiomeApply::IdentityColorOf(HOLBiome::FreshGrass, Rock);
	T.AssertTrue(Math::Abs(Fresh.R - Rock.R) < 0.004f && Math::Abs(Fresh.G - Rock.G) < 0.004f && Math::Abs(Fresh.B - Rock.B) < 0.004f, f"the fresh grass leaves the rock's colour ({Fresh.R}, {Fresh.G}, {Fresh.B})");
}

// The conversion goes through the rule: the result is the rule's 8-bit piece read back as a linear colour (computed here by the rule itself,
// never a retyped number), for every biome.
void Test_IdentityColorIsTheRulesPieceBackToLinear(FUnitTest& T)
{
	FLinearColor Rock = BakedRock();
	for (int Index = 0; Index < HOLBiome::Count; Index++)
	{
		FLinearColor Got = HOLBiomeApply::IdentityColorOf(Index, Rock);
		FHOLDecorPiece Piece;
		Piece.R = 53;
		Piece.G = 49;
		Piece.B = 43;
		FHOLDecorPiece Mixed = HOLBiome::Recolor(HOLBiome::At(Index), Piece);
		FLinearColor Expected = HOLBiomeApply::SrgbToLinear(FLinearColor(float(Mixed.R) / 255.0f, float(Mixed.G) / 255.0f, float(Mixed.B) / 255.0f, 1.0f));
		T.AssertTrue(Math::Abs(Got.R - Expected.R) < 0.004f && Math::Abs(Got.G - Expected.G) < 0.004f && Math::Abs(Got.B - Expected.B) < 0.004f, f"biome {Index}: the applier's colour is the rule's piece, back to linear");
	}
}
