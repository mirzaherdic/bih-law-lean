import BihLaw.Defeasible

/-!
# BIH-1859 (rejected): refusal or revocation of conditional release by the Federal Commission: no appeal (FBiH Zakon o izvršenju krivičnih sankcija čl. 115 st. 1), and the party's right of appeal (FBiH Zakon o upravnom postupku čl. 11, 222 st. 7)

* Zakon o izvršenju krivičnih sankcija u Federaciji BiH (ZIKS; 44/98 to 39/24) čl. 115 st. 1: 'Protiv odluka Komisije iz čl. 113. i 114. ovog zakona ne može se izjaviti
  žalba, niti pokrenuti upravni spor.' Written by 42/11 čl. 22, which replaced the article.
* Zakon o upravnom postupku (ZUP; 2/98, 48/99, 61/22) čl. 11 st. 1: 'Protiv rješenja donesenog u prvom stupnju stranka ima pravo žalbe. Samo zakonom može se propisati da
  u pojedinim upravnim stvarima žalba nije dopuštena, i to ako se na drugi način osigura zaštita prava i zakonitosti.' St. 2: 'Ako nema organa uprave drugog
  stupnja, žalba protiv prvostepenog rješenja može se izjaviti samo kad je to zakonom predviđeno. Tim zakonom odredit će se i organ koji će rješavati po
  žalbi.'
* ZUP čl. 222 st. 7: 'Žalba mora biti dozvoljena protiv svih prvostepenih rješenja u kojima je zakonom isključen upravni spor.' Čl. 2: a special federal law
  may regulate single questions of procedure differently, but not 'suprotna načelima ovog zakona'.

Rejected in MH-1356. Assume, for the candidate, that conditional release is an administrative matter and the Commission's decision a first-instance ruling.

**The ZUP itself gives no appeal here** (`not_genuine`). The federal minister appoints the Commission (ZIKS čl. 110 st. 1). No provision of the ZIKS names a body above it, and ZUP čl. 224
st. 7 leaves the body for rulings of federal bodies to a federal law. So there is no second instance, and čl. 11 st. 2 allows an appeal only if a law provides
one. The ZIKS provides none; it excludes it.

**ZUP čl. 222 st. 7 gives the party nothing either.** Like st. 3 and 4 it tells the legislatures of st. 1 and 2 how to regulate the appeal, the reading
on which BIH-0017 was rejected. A law cannot bind a later law of equal rank in this way, and no conduct of the party or the Commission meets or breaks it.

**Without čl. 11 st. 2** the ZIKS would still prevail as the special and later rule (`settled_without_st2`), unless ZUP čl. 2 protected čl. 11 against later laws
(`conflict_if_principles_bind`). That question, open in BIH-1695, does not arise here.

Whether a prisoner has enough protection by another way (ZUS čl. 60, a new request after three months) is a question of the Constitution, not of these two laws.
-/

namespace BihLaw.Findings.Bih1859

open BihLaw

/-- A first-instance ruling in an administrative matter. -/
structure FirstRuling where
  /-- of the Commission, on conditional release or its revocation (ZIKS čl. 113, 114) -/
  conditionalRelease : Bool
  /-- there is an administrative body of the second instance -/
  secondInstance : Bool
  /-- a law provides an appeal although there is no such body -/
  appealProvided : Bool
  deriving Repr

inductive Step where
  | appeals
  | accepts
  deriving DecidableEq, Repr

/-- ZIKS čl. 115 st. 1 (quoted above). In force 21. 7. 2011 (42/11 of 13. 7. 2011, čl. 29). -/
def noAppeal : Norm FirstRuling Step :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article := "čl. 115 st. 1" }
    enacted := 20110721
    scope := fun s => s.conditionalRelease = true
    deontic := .duty fun _ c => c ≠ .appeals }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku", gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZUP čl. 11 st. 2 (quoted above): no body of the second instance and no law that provides an appeal. -/
def noSecondInstance : Exception FirstRuling :=
  { source := zup "čl. 11 st. 2", holds := fun s => s.secondInstance = false ∧ s.appealProvided = false }

/-- ZUP čl. 11 st. 1 (quoted above): the party may appeal against a first-instance ruling. In force 28. 1. 1998. `binds`: whether čl. 2 protects the principles against
special laws, also later ones. -/
def rightOfAppeal (binds : Bool) (es : List (Exception FirstRuling)) : Norm FirstRuling Step :=
  { source := zup "čl. 11 st. 1"
    enacted := 19980128
    scope := fun _ => True
    exceptions := es
    overrides := fun _ => binds = true
    deontic := .permission fun _ c => c = .appeals }

/-- **BIH-1859 is no genuine conflict**, whatever the effect of ZUP čl. 2: the Commission has no second instance above it and no law provides an appeal. -/
theorem not_genuine (binds : Bool) (s : FirstRuling) (h2 : s.secondInstance = false) (hp : s.appealProvided = false) :
    ¬ GenuineConflictAt noAppeal (rightOfAppeal binds [noSecondInstance]) s :=
  not_genuine_of_defeated (Or.inr ⟨noSecondInstance, List.mem_singleton.2 rfl, h2, hp⟩)

theorem more_specific (binds : Bool) (es : List (Exception FirstRuling)) : MoreSpecific noAppeal (rightOfAppeal binds es) :=
  ⟨fun _ _ => trivial, ⟨false, true, false⟩, trivial, fun h => Bool.noConfusion h⟩

/-- Čl. 11 st. 2 left aside, the special and later law prevails. -/
theorem settled_without_st2 : Settled noAppeal (rightOfAppeal false []) := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, more_specific _ _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨_, h⟩ => h trivial
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20110721 < 19980128 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, noAppeal, rightOfAppeal, zup])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact Bool.noConfusion h.1

/-- Only without čl. 11 st. 2, and with ZUP čl. 2 binding later laws, would the pair be open. -/
theorem conflict_if_principles_bind : GenuineConflict noAppeal (rightOfAppeal true []) :=
  ⟨⟨true, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, .appeals, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis ⟨rfl, rfl, more_specific _ _⟩⟩

end BihLaw.Findings.Bih1859
