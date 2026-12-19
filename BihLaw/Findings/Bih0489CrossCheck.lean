import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0489, cross-check (MH-612)

Second formalization, written without reading `BihLaw.Findings.Bih0489` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o Poreznoj upravi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 33/02, 28/04,
57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22), čl. 31:

* st. 1: "Lice koje kupi ili primi na poklon imovinu (primalac) drugog lica (prenositelja) odgovorno je za porezne
  obaveze prenositelja, ako je znalo ili imalo razlog da zna da je prenositelj ovu imovinu prenio na primaoca u
  cilju izbjegavanja plaćanja porezne obaveze."
* st. 2: "Postupak dokazivanja da je odgovornost na primaocu iz stava 1. ovog člana propisuje se podzakonskim
  aktima."

*Reading.* St. 1: a person who buys or receives as a gift another's property, knowing or having reason to know the
transfer was made to avoid paying tax, is liable for the transferor's tax obligations, with no limit. The
neighbouring čl. 30 st. 2 caps a liability expressly ("neće prelaziti iznos sredstava …"); čl. 31 has no such cap.
St. 2 delegates the procedure of proof only. Permission (for the Tax Administration): hold the transferee liable
for the whole of the transferor's tax obligations.

**Bylaw.** Pravilnik o procedurama prinudne naplate poreznih obaveza (Službene novine Federacije BiH 50/02,
54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25), čl. 33:

* st. 1: "Fizičko ili pravno lice koje kupuje ili prima imovinu (primalac) drugog fizičkog ili pravnog lica
  (davalac) odgovorno je, prema članu 31. Zakona, za obaveze davaoca, ako je primalac znao ili je imao razlog da
  zna da je imovina prenesena u svrhu utaje poreznih obaveza."
* st. 4: "… Služba donosi rješenje o odgovornosti primaoca, za neizmirene obaveze davaoca."
* st. 5: "Odgovornost primaoca je ograničena na tržišnu vrijednost prenesene imovine."

*Reading.* St. 5 caps the liability established under st. 1 and 4 at the market value of the property
transferred. Its case ('utaja', evasion) is one of the law's ('izbjegavanje plaćanja'); both are kept as separate
facts. Duty (on the Tax Administration): the liability established does not exceed the market value.

**Priority.** A law and its implementing bylaw of the Federation; neither yields. Different ranks: genuine.

**Conduct.** The amount (in fening) of the transferor's obligations for which the transferee is held liable.
-/

namespace BihLaw.Findings.Bih0489CrossCheck

open BihLaw

/-- A transfer of property and what the transferee knew. Amounts in fening. -/
structure Situation where
  /-- the transferee bought or received as a gift property of the transferor -/
  acquired : Bool
  /-- knew or had reason to know the transfer was made to avoid paying tax (law čl. 31 st. 1) -/
  knewAvoidance : Bool
  /-- knew or had reason to know the transfer was made to evade tax ("u svrhu utaje", bylaw čl. 33 st. 1) -/
  knewEvasion : Bool
  /-- the transferor's unpaid tax obligations -/
  transferorDebt : Nat
  /-- the market value of the property transferred -/
  marketValue : Nat
  deriving Repr, DecidableEq

structure Conduct where
  /-- the amount for which the transferee is held liable -/
  liability : Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Poreznoj upravi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o procedurama prinudne naplate poreznih obaveza",
    gazette := "Službene novine Federacije BiH 50/02, 54/03, 31/11, 38/16, 69/17, 18/21, 30/24, 27/25", article }

/-- Law čl. 31 st. 1: "Lice koje kupi ili primi na poklon imovinu (primalac) drugog lica (prenositelja) odgovorno
je za porezne obaveze prenositelja, ako je znalo ili imalo razlog da zna da je prenositelj ovu imovinu prenio na
primaoca u cilju izbjegavanja plaćanja porezne obaveze." Conditions: acquisition, knowledge of the purpose.
Permission: liability for the transferor's obligations in full. -/
def lawFull : Norm Situation Conduct :=
  { source := zakon "čl. 31 st. 1",
    scope := fun s => s.acquired = true ∧ s.knewAvoidance = true,
    deontic := .permission fun s c => c.liability = s.transferorDebt }

/-- Bylaw čl. 33 st. 5 with st. 1: "Odgovornost primaoca je ograničena na tržišnu vrijednost prenesene imovine."
Conditions: acquisition, knowledge that the transfer was made to evade tax. Duty: liability at most the market
value. -/
def bylawCap : Norm Situation Conduct :=
  { source := pravilnik "čl. 33 st. 5",
    scope := fun s => s.acquired = true ∧ s.knewEvasion = true,
    deontic := .duty fun s c => c.liability ≤ s.marketValue }

/-- A company owing 100.000 KM of tax gives a property worth 40.000 KM to a related person who knows why. -/
def witness : Situation :=
  { acquired := true, knewAvoidance := true, knewEvasion := true, transferorDebt := 10000000,
    marketValue := 4000000 }

theorem clash_of_lt {s : Situation} (h : s.marketValue < s.transferorDebt) :
    Deontic.Clash lawFull.deontic bylawCap.deontic s :=
  ⟨⟨s.transferorDebt⟩, rfl, Nat.not_le.mpr h⟩

theorem unsettled : ¬ Settled lawFull bylawCap ∧ ¬ Settled bylawCap lawFull :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the transferor owes 100.000 KM of tax and gives away property worth 40.000 KM; the transferee
knew it was done to evade (and so to avoid paying) the tax. Law čl. 31 st. 1 makes the transferee liable for the
transferor's tax obligations, 100.000 KM; bylaw čl. 33 st. 5 limits the liability to 40.000 KM. Holding the
transferee liable as the law allows breaks the bylaw's cap. Law against bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict lawFull bylawCap :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      clash_of_lt (by decide)⟩,
    unsettled⟩

/-- Control: where the property is worth at least the debt, the cap does not bite; no collision. -/
theorem no_collision_of_le (s : Situation) (h : s.transferorDebt ≤ s.marketValue) :
    ¬ Collide lawFull bylawCap s := by
  intro ⟨_, _, c, hc, hn⟩
  have hc' : c.liability = s.transferorDebt := hc
  exact hn (show c.liability ≤ s.marketValue by rw [hc']; exact h)

end BihLaw.Findings.Bih0489CrossCheck
