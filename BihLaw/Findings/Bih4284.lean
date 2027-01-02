import BihLaw.Patterns.Numeric

/-!
# BIH-4284: demobilised veteran with an allowance for care: not counted in the income when the right to the subsistence allowance is proved (čl. 21 st. 2) vs a monthly benefit that brings the income over the limit ends the right (čl. 26 st. 1 tač. b)

Formalized in MH-3704. FBiH Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (54/19 to 59/26, consolidated by the project). No official consolidated text.

* Čl. 19 st. 1: 'demobilizirani branilac sa navršenih 65 godina života pod uslovom da je bio pripadnik Oružanih snaga najmanje 12 mjeseci, ukoliko ima prebivalište na teritoriji Bosne i Hercegovine, i ako ostvaruje
  mjesečne prihode u iznosu manjem od 50% minimalne penzije'. St. 2 to 5: younger veterans, returnees and widows, each with conditions of their own and the same limit.
* Čl. 21 st. 1: 'Lice iz člana 19. ovog zakona je dužno dokazati da nema drugih prihoda većih od 50% minimalne penzije'. St. 2 (81/23): 'U prihode u smislu stava (1) ovog člana ne uračunava se naknada za tuđu njegu i
  pomoć ostvarena u skladu sa odredbama Zakona o osnovama socijalne zaštite …'
* Čl. 24: the allowance 'pripada od prvog dana narednog mjeseca od dana podnošenja zahtjeva'.
* Čl. 26 st. 1 tač. b: the right ends 'zasnivanjem radnog odnosa, ostvarivanjem prava na penziju, prijavom samostalne djelatnosti ličnim radom, ostvarivanjem prava na mjesečnu naknadu po federalnim, kantonalnim i općinskim
  propisima, ostvarivanjem prihoda po osnovu izdavanja u zakup nekretnina, ukoliko po navedenom demobilizirani branilac ostvaruje mjesečne prihode u iznosu većem od 50% minimalne penzije'.

**The situation** is a month for which the service decides whether the right stands (čl. 23, 26 st. 4).

**Priority.** One act, no clause. The conditions cross: čl. 21 st. 2 also serves widows and persons whose other income is from a source čl. 26 does not list; čl. 26 also ends the right of who has no care allowance.

**What the words leave open**, each proved below:
* 'u smislu stava (1) ovog člana' may confine the exception to the proof on entry. The rule on the end then still meets it in the first month of the right (`conflict_if_entry_only`), unless čl. 26 wants a change after the
  right was recognised, as its st. 3 ('nastanka promjene') may suggest (`no_collision_if_end_needs_change`). Even then, an allowance awarded later ends a right that the same allowance, had earlier, would not have
  hindered (`same_income_two_results`).
* 'mjesečne prihode' of čl. 26 may be the income of čl. 21, one limit for one right (`no_collision_if_one_income`).
* On the shared cases alone čl. 21 st. 2 is the narrower rule and prevails (`settled_if_shared_cases_alone`). It is not without use outside them (`exception_keeps_other_cases`), unlike the words in BIH-2694.

Amounts are in KM; the lowest pension is not in the corpus, so the limit is a field.
-/

namespace BihLaw.Findings.Bih4284

open BihLaw BihLaw.Patterns

/-- A person of čl. 19 in a month for which the service decides whether the right stands. -/
structure Person where
  /-- a demobilised veteran; otherwise the widow of one (čl. 19 st. 4, 5) -/
  veteran : Bool
  /-- meets the conditions of a paragraph of čl. 19 other than the income: age, service of twelve months, residence, registration as unemployed where asked -/
  otherConditions : Bool
  /-- the first month of the right (čl. 24); otherwise a later one -/
  firstMonth : Bool
  /-- monthly income from the sources of čl. 26 st. 1 tač. b, the care allowance left out -/
  listed : Nat
  /-- monthly income from any other source -/
  unlisted : Nat
  /-- allowance for care by another person under the law on social protection (36/99 čl. 26); 0 if none -/
  care : Nat
  /-- 50 % of the lowest pension of December 2024 as adjusted -/
  limit : Nat
  deriving Repr

inductive Step where
  | stands
  | ends
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article }

/-- Čl. 21 st. 2 with čl. 19 and 21 st. 1 (quoted above). Conditions: the other conditions of čl. 19, a care allowance, and the income without it under the limit ('manjem od', the stricter wording of čl. 19 st. 1 and 2).
Compliant: the income condition is met, so the right stands. -/
def careNotCounted : Norm Person Step :=
  { source := law "čl. 21 st. 2"
    scope := fun s => s.otherConditions = true ∧ 0 < s.care ∧ s.listed + s.unlisted < s.limit
    deontic := .duty fun _ c => c = .stands }

/-- Čl. 26 st. 1 tač. b (quoted above), by its own words. Conditions: a veteran with the right, whose income from the listed sources is over the limit. A care allowance is a 'mjesečna naknada po federalnim, kantonalnim …
propisima'. Compliant: the right ends. -/
def incomeEnd : Norm Person Step :=
  { source := law "čl. 26 st. 1 tač. b"
    scope := fun s => s.veteran = true ∧ s.otherConditions = true ∧ s.limit < s.listed + s.care
    deontic := .duty fun _ c => c = .ends }

/-- A veteran of 66 with twelve months of service and residence in BiH: rent of 200 KM, a care allowance of 150 KM, an invented limit of 300 KM. First month of the right. -/
def witness : Person :=
  { veteran := true, otherConditions := true, firstMonth := true, listed := 200, unlisted := 0, care := 150, limit := 300 }

/-- The widow of a veteran with the same income. -/
def widow : Person := { witness with veteran := false }

/-- A veteran without a care allowance whose rent alone is over the limit. -/
def richer : Person := { witness with listed := 400, care := 0 }

/-- The witness in words: the veteran lets a room for 200 KM and has 150 KM for care by another person; the limit is 300 KM. By čl. 21 st. 2 the income is 200 KM and the right stands. By čl. 26 the rent and the monthly
benefit are 350 KM and the right ends. One act, crossing conditions, no clause: no rule decides. -/
theorem conflict : GenuineConflict careNotCounted incomeEnd :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := widow) (t₂ := richer)
    ⟨rfl, by decide, by decide⟩ (fun h => Bool.noConfusion h.1)
    ⟨rfl, rfl, by decide⟩ (fun h => absurd h.2.1 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The exception confined to the proof on entry -/

/-- Čl. 21 st. 2 for the recognition alone, which gives the right from its first month (čl. 24). -/
def careNotCountedOnEntry : Norm Person Step :=
  { careNotCounted with scope := fun s => careNotCounted.scope s ∧ s.firstMonth = true }

/-- Confined so, the exception still meets čl. 26 in the first month: the right is recognised for it and has ended in it. -/
theorem conflict_if_entry_only : GenuineConflict careNotCountedOnEntry incomeEnd :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, by decide, by decide⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := widow) (t₂ := richer)
    ⟨⟨rfl, by decide, by decide⟩, rfl⟩ (fun h => Bool.noConfusion h.1)
    ⟨rfl, rfl, by decide⟩ (fun h => absurd h.1.2.1 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 26 as a rule on changes after the recognition only. -/
def incomeEndAfterChange : Norm Person Step :=
  { incomeEnd with scope := fun s => incomeEnd.scope s ∧ s.firstMonth = false }

/-- If besides that čl. 26 wants a later change, the two rules never govern the same month. -/
theorem no_collision_if_end_needs_change (s : Person) : ¬ Collide careNotCountedOnEntry incomeEndAfterChange s :=
  fun ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩ => Bool.noConfusion (h1.2.symm.trans h2.2)

/-- On that reading one income has two results: it does not hinder the right on entry, and ends it when it comes about later. -/
theorem same_income_two_results :
    careNotCountedOnEntry.applies witness ∧ incomeEndAfterChange.applies { witness with firstMonth := false } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, by decide, by decide⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, by decide⟩, rfl⟩⟩

/-! ## The other readings -/

/-- Čl. 26 with 'mjesečne prihode' read as the income of čl. 21: the care allowance is not counted. -/
def incomeEndSameIncome : Norm Person Step :=
  { incomeEnd with scope := fun s => s.veteran = true ∧ s.otherConditions = true ∧ s.limit < s.listed }

/-- One notion of income for one limit: nothing collides. -/
theorem no_collision_if_one_income (s : Person) : ¬ Collide careNotCounted incomeEndSameIncome s := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  have h3 : s.listed + s.unlisted < s.limit := h1.2.2
  have h4 : s.limit < s.listed := h2.2.2
  omega

/-- Čl. 21 st. 2 taken only for the veterans whom čl. 26 reaches. -/
def careSharedCases : Norm Person Step :=
  { careNotCounted with scope := fun s => careNotCounted.scope s ∧ incomeEnd.scope s }

/-- Compared on the shared cases alone, čl. 21 st. 2 is the narrower rule and the right stands. -/
theorem settled_if_shared_cases_alone : Settled careSharedCases incomeEnd :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, richer, ⟨rfl, rfl, by decide⟩, fun h => absurd h.1.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The exception decides a case if the income is over the limit with the care allowance and under it without. -/
def Decides (s : Person) : Prop := careNotCounted.applies s ∧ s.limit < s.listed + s.unlisted + s.care

/-- A veteran with 200 KM from a source čl. 26 does not list. -/
def otherSource : Person := { witness with listed := 0, unlisted := 200 }

/-- Čl. 21 st. 2 decides cases that čl. 26 does not reach, so it is not idle if čl. 26 prevails where they meet: a widow, and a veteran with income from an unlisted source. -/
theorem exception_keeps_other_cases :
    (Decides widow ∧ ¬ incomeEnd.applies widow) ∧ (Decides otherSource ∧ ¬ incomeEnd.applies otherSource) :=
  ⟨⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, by decide⟩, fun h => Bool.noConfusion h.1.1⟩,
    ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, by decide⟩, fun h => absurd h.1.2.2 (by decide)⟩⟩

end BihLaw.Findings.Bih4284
