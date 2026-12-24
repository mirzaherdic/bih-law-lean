import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1690: holder of category DE without category C and a CE combination, has the right (čl. 185 st. 19) vs acquires it only after category C (čl. 185 st. 20)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1248.

Modelling choices.
* St. 19: 'a vozač kome je izdata vozačka dozvola kategorije DE ima pravo upravljati motornim vozilom kategorija BE i CE i potkategorije C1E i D1E.'
  St. 20: 'Pravo upravljanja motornim vozilom kategorija BE, CE i DE vozač stiče samo ako je prethodno stekao pravo upravljanja vozilima odgovarajućih
  kategorija B, C i D.' 'Odgovarajućih' pairs them: CE needs C.
* **Such a driver exists.** Category DE needs D (čl. 184a st. 5); D needs B or C or D1 for two years (st. 7); a licence for D carries B, B1 and D1, not C
  (čl. 185 st. 18). So a driver can go from B to D to DE without ever having C.
* **How it came about.** In 6/06 a licence for D carried C too (st. 18), so every holder of DE had C and st. 19 and 20 agreed. 8/17 čl. 43 took C out of
  st. 18 and put 'odgovarajućih' into st. 20, and left st. 19 as it was.
* Conduct: the combination driven. St. 20 is a prohibition for a driver who lacks one of B, C and D: no right to the matching combination, and čl. 172
  st. 1 lets only a person with a licence 'odgovarajuće kategorije' drive. It asks nothing of a driver who has all three.
* **The conditions cross**: a DE holder who has C is under st. 19 only, a driver with B alone under st. 20 only. Read as a rule for every driver, st. 20
  would be the general rule and st. 19 the special one (`settled_if_general`): the right would exist. Read as a limit on st. 19, st. 20 would take
  the right away and nothing would collide (`no_collision_if_limited`). The text does not choose, and the results are opposite.
-/

namespace BihLaw.Findings.Bih1690

open BihLaw

/-- The combinations of vehicles of čl. 185. -/
inductive Combination where
  | BE
  | CE
  | DE
  | C1E
  | D1E
  deriving DecidableEq, Repr

/-- A driver, by the rights already acquired. -/
structure Case where
  hasB : Bool
  hasC : Bool
  hasD : Bool
  /-- Holds a licence for category DE. -/
  holdsDE : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 185 st. 19 (quoted above), second half. Condition encoded: a licence for category DE. Allowed: driving BE, CE, C1E and D1E combinations. -/
def carriedByDE : Norm Case Combination :=
  { source := src "čl. 185 st. 19"
    scope := fun s => s.holdsDE = true
    deontic := .permission fun _ v => v = .BE ∨ v = .CE ∨ v = .C1E ∨ v = .D1E }

/-- What st. 20 asks: BE only with B, CE only with C, DE only with D. -/
def Matching (s : Case) (v : Combination) : Prop :=
  (v = .BE → s.hasB = true) ∧ (v = .CE → s.hasC = true) ∧ (v = .DE → s.hasD = true)

/-- Čl. 185 st. 20 (quoted above), with čl. 172 st. 1. Condition encoded: a driver who has not acquired one of B, C and D. Compliant: not driving the
matching combination. -/
def firstTheCategory : Norm Case Combination :=
  { source := src "čl. 185 st. 20"
    scope := fun s => s.hasB = false ∨ s.hasC = false ∨ s.hasD = false
    deontic := .duty Matching }

/-- A driver with B, then D, then DE, never C. -/
def busDriver : Case := { hasB := true, hasC := false, hasD := true, holdsDE := true }

/-- The same with C. -/
def withC : Case := { busDriver with hasC := true }

/-- A driver with B only. -/
def onlyB : Case := { hasB := true, hasC := false, hasD := false, holdsDE := false }

/-- The witness in words: a bus driver who went from category B to D and then to DE drives an articulated lorry of category CE. St. 19 gives a holder
of DE the right to do so; under st. 20 the right to CE is acquired only by a driver who first acquired C, which this driver never did. One act, no
clause on priority, and each paragraph has cases the other lacks. -/
theorem conflict : GenuineConflict carriedByDE firstTheCategory :=
  ⟨busDriver,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
      .CE, Or.inr (Or.inl rfl), fun h => Bool.noConfusion (h.2.1 rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := withC) rfl (fun h => by rcases h with h | h | h <;> exact Bool.noConfusion h))
      (not_moreSpecific_of (t := onlyB) (Or.inr (Or.inl rfl)) (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: a holder of DE who has B, C and D honours both paragraphs whatever is driven. -/
theorem no_collision_with_all (s : Case) (hb : s.hasB = true) (hc : s.hasC = true) (hd : s.hasD = true) :
    ¬ Collide carriedByDE firstTheCategory s := by
  intro ⟨_, h, _⟩
  rcases h.1 with h | h | h
  · exact Bool.noConfusion (h.symm.trans hb)
  · exact Bool.noConfusion (h.symm.trans hc)
  · exact Bool.noConfusion (h.symm.trans hd)

/-! ## Readings not taken -/

/-- St. 20 as a rule for every driver. -/
def firstGeneral : Norm Case Combination :=
  { firstTheCategory with scope := fun _ => True }

/-- Then st. 19 is the special rule: the holder of DE has the right. -/
theorem settled_if_general : Settled carriedByDE firstGeneral :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, onlyB, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 19 limited by st. 20: a holder of DE has only the combinations whose category was acquired first. -/
def carriedLimited : Norm Case Combination :=
  { carriedByDE with
    deontic := .permission fun s v => (v = .BE ∨ v = .CE ∨ v = .C1E ∨ v = .D1E) ∧ Matching s v }

/-- Then the holder has no right to CE and nothing collides. -/
theorem no_collision_if_limited (s : Case) : ¬ Collide carriedLimited firstTheCategory s :=
  fun ⟨_, _, _, h, hn⟩ => hn h.2

end BihLaw.Findings.Bih1690
