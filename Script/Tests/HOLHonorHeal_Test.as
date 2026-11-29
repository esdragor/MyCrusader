// Dawn Honor source rates (A5b healing, A5d damage absorbed by the Knight's Challenge), HOLHonorSources.as. The HP -> Honor conversion with its
// carry and the gauge cap is the C++ credit (UHOLHealProcessor::AddHonorHp / CreditHonor, tested by HeroesOfLiberty.Zone.HealHonor): the script
// twins ApplyHealed, ApplyAbsorbed and ApplyPerHp were removed, one source (D839). The script owns the table check only. Fixture numbers only:
// no game value is asserted.

FHOLHonorSourceValues HonorHealFixtureValues()
{
	FHOLHonorSourceValues Values;
	Values.HealHpPerHonor = 10;
	Values.AbsorbHpPerHonor = 20;
	return Values;
}
// A negative rate is not a table: refused; a null rate is allowed (source off).
void Test_HonorRatesCoherence(FUnitTest& T)
{
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(HonorHealFixtureValues()), "the fixture table is coherent");
	FHOLHonorSourceValues Bad = HonorHealFixtureValues();
	Bad.HealHpPerHonor = -1;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "a negative heal rate is refused");
	Bad = HonorHealFixtureValues();
	Bad.AbsorbHpPerHonor = -5;
	T.AssertFalse(HOLHonorSources::ValuesAreCoherent(Bad), "a negative absorb rate is refused");
	Bad = HonorHealFixtureValues();
	Bad.HealHpPerHonor = 0;
	Bad.AbsorbHpPerHonor = 0;
	T.AssertTrue(HOLHonorSources::ValuesAreCoherent(Bad), "null rates mean the sources are off, still coherent");
}
