import BihLaw.Defeasible

/-!
# BIH-3213, second formalization (MH-2405)

Written from the claim and the articles alone. The law taxes the services of čl. 9 on the consideration (čl. 20 st. 7), on the market value
where the consideration is lower or absent (st. 8); the rulebook taxes them always on the market value (čl. 22 st. 2).
-/

namespace BihLaw.Findings.Bih3213CrossCheck

/-- The VAT law, consolidated text of April 2025. -/
def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

/-- The rulebook the Upravni odbor UIO issued under čl. 70 of the law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article := article }

/-- A supply of services by a taxpayer in Bosnia and Herzegovina. Amounts are in KM without VAT. -/
structure Situation where
  /-- Čl. 9 st. 1 tač. 1: business goods are used for the non-business use of the taxpayer, employees or others. -/
  nonBusinessUseOfAsset : Bool
  /-- VAT on those goods is wholly or partly deductible. -/
  deductible : Bool
  /-- 'iznos naknade za izvršene usluge'; 0 when free. -/
  consideration : Nat
  /-- The market value (rulebook čl. 22 st. 4), if it can be established. -/
  market : Option Nat
  /-- The taxpayer's total direct and indirect costs of the service. -/
  costs : Nat
  deriving Repr, DecidableEq

/-- Čl. 9 st. 1 tač. 1: "upotreba dobara koja čine dio poslovne imovine, za vanposlovnu upotrebu poreskog obveznika,
zaposlenih ili drugih lica, kada je PDV na takva dobra moguće u potpunosti ili djelimično odbiti". It does not ask that the
use be free (tač. 2 does ask so of services). -/
def article9 (s : Situation) : Prop := s.nonBusinessUseOfAsset = true ∧ s.deductible = true

/-- Čl. 20 st. 8: "Ako je naknada za promet dobara ili usluga manja od tržišne vrijednosti ili ako je promet izvršen bez
naknade, osnovica je tržišna vrijednost dobara, odnosno usluga u momentu njihovog prometa, bez PDV-a." Taken here at its
widest, without the limits rulebook čl. 22 st. 3 puts on it. -/
def belowMarket (s : Situation) : Prop := s.consideration = 0 ∨ ∃ m, s.market = some m ∧ s.consideration < m

/-- Čl. 20 st. 7: "Osnovica za promet usluga iz člana 9. ovog zakona je iznos naknade za izvršene usluge." St. 8 is its
exception. -/
def consideration : Norm Situation Nat :=
  { source := law "čl. 20 st. 7"
    scope := article9
    exceptions := [{ source := law "čl. 20 st. 8", holds := belowMarket }]
    deontic := .duty fun s base => base = s.consideration }

/-- Rulebook čl. 22 st. 2: "Poreznu osnovicu kod prometa usluga iz člana 9. Zakona čini tržišna vrijednost pruženih usluga, a
ukoliko se tržišna vrijednost ne može utvrditi osnovicu za PDV čine ukupni troškovi poreznog obveznika koji su direktno ili
indirektno vezani za pružanje te usluge." -/
def marketValue : Norm Situation Nat :=
  { source := rulebook "čl. 22 st. 2"
    scope := article9
    deontic := .duty fun s base => base = s.market.getD s.costs }

/-- An employee has a company van for a private move and pays 600 KM; its hire is worth 500 KM on the market. -/
def van : Situation :=
  { nonBusinessUseOfAsset := true, deductible := true, consideration := 600, market := some 500, costs := 300 }

/-- **BIH-3213.** The base is 600 KM by the law and 500 KM by the rulebook. St. 8 is not met: the consideration is above the
market value. A bylaw against its law is never settled. -/
theorem conflict : GenuineConflict consideration marketValue := by
  refine ⟨van, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hb
    simp only [consideration, List.mem_singleton] at he
    subst he
    rcases hb with h | ⟨m, hm, hlt⟩
    · exact absurd h (by decide)
    · have : m = 500 := (Option.some.inj hm).symm
      subst this
      exact absurd hlt (by decide)
  · intro c h
    have h1 : c = 600 := h.1
    have h2 : c = 500 := h.2
    omega

/-- The law is the one to apply. -/
theorem law_prevails : PrevailsBy .superior consideration marketValue :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Where no market value can be established and something is paid, the rulebook takes the costs, the law still the
consideration. -/
theorem conflict_without_market : GenuineConflictAt consideration marketValue { van with market := none } := by
  refine ⟨⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hb
    simp only [consideration, List.mem_singleton] at he
    subst he
    rcases hb with h | ⟨m, hm, _⟩
    · exact absurd h (by decide)
    · cases hm
  · intro c h
    have h1 : c = 600 := h.1
    have h2 : c = 300 := h.2
    omega

/-- Control: for a use that is free or below the market value, st. 8 displaces st. 7 and nothing collides. The conflict is
confined to a consideration above the market value, or to one paid where no market value can be established. -/
theorem no_collision_below_market (s : Situation) (h : belowMarket s) : ¬ Collide consideration marketValue s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The other reading: st. 7, written for čl. 9 alone, is the special rule and st. 8 does not touch it. Then free use has the
base 0 by the law and the market value by the rulebook, and the conflict reaches every case where the two amounts differ. -/
def considerationAlways : Norm Situation Nat := { consideration with exceptions := [] }

theorem conflict_free_use_if_special :
    GenuineConflictAt considerationAlways marketValue { van with consideration := 0 } := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c = 0 := h.1
  have h2 : c = 500 := h.2
  omega

/-- Control: at exactly the market value both give one base. -/
theorem no_collision_at_market (s : Situation) (h : s.market = some s.consideration) :
    ¬ Collide consideration marketValue s :=
  fun hc => hc.2.2 s.consideration ⟨rfl, by simp [h]⟩

end BihLaw.Findings.Bih3213CrossCheck
