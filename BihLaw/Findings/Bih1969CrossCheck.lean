import BihLaw.Defeasible

/-!
# BIH-1969, cross-check (MH-1754)

Second formalization, written without reading `BihLaw.Findings.Bih1969` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1754 and the
texts in `corpus/`.

**Canton**, čl. 39 st. 1: "Vijeće mjesne zajednice biraju građani s područja mjesne zajednice koji imaju opće biračko pravo neposrednim i tajnim glasovanjem na način i postupkom utvrđenim odlukom
vijeća jedinice lokalne samouprave." St. 2: "Odlukom iz prethodnog stavka utvrđuje se mjesto i vrijeme održavanja izbora, tijela za provođenje izbora, sredstva za provođenje izbora, način utvrđivanja i
proglašenje rezultata izbora, kao i druga pitanja u svezi s izbornim procesom." The council of the community is one of its bodies (čl. 38). Čl. 37 st. 2 leaves 'postupak izbora' to the community's
statute only 'sukladno … ovim Zakonom', so within čl. 39.

**Federation**, čl. 28: "Statutom mjesne zajednice, u skladu sa statutom jedinice lokalne samouprave i aktom o osnivanju, utvrđuju se … organi, kao i postupak izbora, organizacija i rad organa, …". The
statute must accord with two acts: the municipality's statute and the founding act. The council's decision on elections of čl. 39 is neither (the founding decision is that of čl. 32 st. 2).

**What complying is.** Each article names the act whose rules govern the election. The two acts can say the same, and then one election follows both (`no_collision_if_same`). They collide when the
rules differ on a point both acts are to settle; the point chosen is the body that runs the election, which cantonal čl. 39 st. 2 names and which belongs to a 'postupak izbora'.

**Priority.** The norms belong to two legal orders and neither article gives way to the other. Federal čl. 58 st. 2 orders the cantons to align their laws, and st. 4 ends contrary provisions of
cantonal laws 'stupanjem na snagu ovog zakona' (7. 9. 2006). The cantonal law is later (in force 11. 3. 2009), so st. 4 did not end the article; it is no clause on later laws, and is not encoded.
Federal čl. 8 st. 2 keeps the municipality's own powers from being limited 'osim u slučajevima i u okvirima utvrđenim ustavom i zakonom'; it is no clause in favour of the canton either.
-/

namespace BihLaw.Findings.Bih1969CrossCheck

open BihLaw

/-- The cantonal law with 18/11 and 11/17 applied (neither touches the articles on local communities). -/
def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article }

/-- The federal framework law, 49/06 with 51/09 (which adds only the spent čl. 60a). -/
def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- Who runs the election: the rule an act lays down, and what is done. -/
inductive ElectionBody where
  /-- a commission chosen by the citizens' assembly of the community -/
  | chosenByAssembly
  /-- a commission appointed by the municipal council -/
  | appointedByCouncil
  deriving Repr, DecidableEq

/-- An election of the council of a local community. -/
structure Situation where
  /-- the municipality lies in Zapadnohercegovački kanton -/
  inCanton : Bool
  /-- the election is of the council of the community, one of its bodies (canton čl. 38, 39 st. 1) -/
  electsCommunityCouncil : Bool
  /-- the community's statute accords with the municipality's statute and the founding act (federal čl. 28) -/
  statuteAccords : Bool
  /-- the rule in the community's statute -/
  statuteRule : ElectionBody
  /-- the rule in the municipal council's decision on elections (canton čl. 39 st. 1 and 2) -/
  decisionRule : ElectionBody
  deriving Repr, DecidableEq

/-- Canton čl. 39 st. 1 and 2: the election is run as the municipal council's decision lays down. -/
def cantonal : Norm Situation ElectionBody :=
  { source := zzh "čl. 39 st. 1 i 2"
    enacted := 20090311
    scope := fun s => s.inCanton = true ∧ s.electsCommunityCouncil = true
    deontic := .duty fun s c => c = s.decisionRule }

/-- Federal čl. 28: the election is run as the community's statute, in accord with the two acts named, lays down. -/
def federal : Norm Situation ElectionBody :=
  { source := zpls "čl. 28"
    enacted := 20060907
    scope := fun s => s.electsCommunityCouncil = true ∧ s.statuteAccords = true
    deontic := .duty fun s c => c = s.statuteRule }

/-- The statute, contrary to neither the municipality's statute nor the founding act, gives the election to a commission chosen by the assembly; the council's decision to one it appoints. -/
def witness : Situation :=
  { inCanton := true, electsCommunityCouncil := true, statuteAccords := true, statuteRule := .chosenByAssembly, decisionRule := .appointedByCouncil }

/-- In the witness the election cannot be run by both rules. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, by simp [cantonal]⟩, ⟨⟨rfl, rfl⟩, by simp [federal]⟩, ?_⟩, unsettled_of_order_ne (by simp [cantonal, federal, zzh, zpls]) (fun h => h) (fun h => h)⟩
  intro c h
  exact absurd (h.1.symm.trans h.2) (by decide)

/-- Where the decision and the statute say the same, one election follows both. -/
theorem no_collision_if_same (s : Situation) (h : s.statuteRule = s.decisionRule) : ¬ Collide cantonal federal s :=
  fun hc => hc.2.2 s.decisionRule ⟨rfl, h.symm⟩

end BihLaw.Findings.Bih1969CrossCheck
