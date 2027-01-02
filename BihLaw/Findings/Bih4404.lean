import BihLaw.Patterns.Numeric

/-!
# BIH-4404: demobilised veteran under 57 in Kanton Sarajevo with an allowance for care: not counted in the income for the subsistence allowance (čl. 57 st. 4) vs a monthly federal benefit that brings the income over the limit ends the right (čl. 60 st. 2 tač. b)

Formalized in MH-3755, alike with BIH-4284 (the federal law). Kanton Sarajevo, Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (31/22 with 8/24 and 13/25, consolidated by the project).

* Čl. 57 st. 2: a demobilised veteran 'do navršavanja 57. godina života', with a year in the armed forces, no circumstance of čl. 36 of the federal law, a year on the register of the unemployed, residence in the canton (ten years: čl. 4 st. 2),
  'i ako ostvaruje mjesečne prihode u iznosu manjem od 50% minimalne penzije'. St. 3: the widow, with the same limit.
* Čl. 57 st. 4 (8/24): 'U prihode u smislu stava (2) ovog člana ne uračunava se naknada za tuđu njegu i pomoć ostvarena u skladu sa odredbama Zakona o osnovama socijalne zaštite …' It names st. 2, so the veteran only.
* Čl. 60 st. 1: the right 'pripada … od prvog narednog mjeseca od dana podnošenja zahtjeva'.
* Čl. 60 st. 2 tač. b: it ends 'zasnivanjem radnog odnosa, ostvarivanjem prava na penziju, prijavom samostalne djelatnosti ličnim radom, odjave lica sa evidencije nezaposlenih, ostvarivanjem prava na mjesečnu naknadu po federalnom propisu,
  ostvarivanjem prihoda po osnovu izdavanja u zakup nekretnina, ukoliko po navedenom demobilizirani branioc ili supruga umrlog demobiliziranog branioca ostvaruje mjesečne prihode u većem iznosu od 50% minimalne penzije'.

**The care allowance is a benefit 'po federalnom propisu'**: čl. 57 st. 4 itself calls it acquired under the federal law (36/99), though the canton pays it and regulates the procedure.

**Priority.** One act, no clause. The conditions cross: čl. 57 st. 4 also serves veterans whose other income is from a source čl. 60 does not list; čl. 60 also reaches widows and who has no care allowance.

**What the words leave open**, each proved below:
* 'u smislu stava (2)' may confine the exception to the entry. The two still meet in the first month (`conflict_if_entry_only`), unless čl. 60 wants a change after the recognition, as 'nastanka promjene' in its st. 7 may suggest
  (`no_collision_if_end_needs_change`); then one income has two results (`same_income_two_results`).
* 'Mjesečne prihode' in čl. 60 may be the income of čl. 57, one measure for one right (`no_collision_if_one_income`). For it: čl. 73 st. 1 (rights are used 'dok postoje propisani uvjeti'), and the Ministry's instruction on this allowance (33/22, 12/24), čl. 3
  st. 7, which leaves the allowance out of the income without naming st. 2, and čl. 7 st. 1, which ends the right when 'dozvoljene mjesečne prihode' are passed. A bylaw does not settle what its law says. Against it: 8/24 wrote the exception into čl. 57
  only, though it also changed čl. 60 (its čl. 5 and 8).
* On the shared cases alone čl. 57 st. 4 is the narrower rule and prevails (`settled_if_shared_cases_alone`); it keeps other cases (`exception_keeps_other_cases`), so the rule of BIH-2694 does not settle the pair.

Amounts are in KM; the lowest pension is not in the corpus, so the limit is a field.
-/

namespace BihLaw.Findings.Bih4404

open BihLaw BihLaw.Patterns

/-- A person of čl. 57 in a month for which the municipal service decides whether the right stands. -/
structure Person where
  /-- a demobilised veteran (čl. 57 st. 2); otherwise the widow of one (st. 3) -/
  veteran : Bool
  /-- meets the conditions of čl. 4 and 57 other than the income -/
  otherConditions : Bool
  /-- the first month of the right (čl. 60 st. 1); otherwise a later one -/
  firstMonth : Bool
  /-- monthly income from the sources of čl. 60 st. 2 tač. b, the care allowance left out -/
  listed : Nat
  /-- monthly income from any other source -/
  unlisted : Nat
  /-- allowance for care by another person under the federal law on social protection (36/99 čl. 26); 0 if none -/
  care : Nat
  /-- 50 % of the lowest pension of December of the year before -/
  limit : Nat
  deriving Repr

inductive Step where
  | stands
  | ends
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine"
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- Čl. 57 st. 4 with st. 2 (quoted above). Conditions: a veteran who meets the other conditions, a care allowance, the income without it under the limit. Compliant: the income condition is met, so the right stands. -/
def careNotCounted : Norm Person Step :=
  { source := law "čl. 57 st. 4"
    scope := fun s => s.veteran = true ∧ s.otherConditions = true ∧ 0 < s.care ∧ s.listed + s.unlisted < s.limit
    deontic := .duty fun _ c => c = .stands }

/-- Čl. 60 st. 2 tač. b (quoted above), by its own words. Conditions: a veteran or widow with the right, whose income from the listed sources is over the limit. Compliant: the right ends (st. 7: by a decision of the service). -/
def incomeEnd : Norm Person Step :=
  { source := law "čl. 60 st. 2 tač. b"
    scope := fun s => s.otherConditions = true ∧ s.limit < s.listed + s.care
    deontic := .duty fun _ c => c = .ends }

/-- A veteran of 55: rent of 200 KM, a care allowance of 150 KM from before the age limit of 65 was set (36/99 čl. 26 st. 2), an invented limit of 300 KM. First month of the right. -/
def witness : Person :=
  { veteran := true, otherConditions := true, firstMonth := true, listed := 200, unlisted := 0, care := 150, limit := 300 }

/-- The same veteran with 200 KM from a source čl. 60 does not list, and no rent. -/
def otherSource : Person := { witness with listed := 0, unlisted := 200 }

/-- A widow with the witness's income: st. 4 does not name her, čl. 60 does. -/
def widow : Person := { witness with veteran := false }

/-- The witness in words: by čl. 57 st. 4 the income is 200 KM and the right stands; by čl. 60 the rent and the monthly federal benefit are 350 KM and the right ends. One act, crossing conditions, no clause: no rule decides. -/
theorem conflict : GenuineConflict careNotCounted incomeEnd :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := otherSource) (t₂ := widow)
    ⟨rfl, rfl, by decide, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The exception confined to the entry -/

/-- Čl. 57 st. 4 for the recognition alone, which gives the right from its first month (čl. 60 st. 1). -/
def careNotCountedOnEntry : Norm Person Step :=
  { careNotCounted with scope := fun s => careNotCounted.scope s ∧ s.firstMonth = true }

/-- Confined so, the exception still meets čl. 60 in the first month: the right is recognised for it and has ended in it. -/
theorem conflict_if_entry_only : GenuineConflict careNotCountedOnEntry incomeEnd :=
  genuine_of_one_act (s := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, by decide, by decide⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := otherSource) (t₂ := widow)
    ⟨⟨rfl, rfl, by decide, by decide⟩, rfl⟩ (fun h => absurd h.2 (by decide))
    ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 60 as a rule on changes after the recognition only. -/
def incomeEndAfterChange : Norm Person Step :=
  { incomeEnd with scope := fun s => incomeEnd.scope s ∧ s.firstMonth = false }

/-- If besides that čl. 60 wants a later change, the two rules never govern the same month. -/
theorem no_collision_if_end_needs_change (s : Person) : ¬ Collide careNotCountedOnEntry incomeEndAfterChange s :=
  fun ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩ => Bool.noConfusion (h1.2.symm.trans h2.2)

/-- On that reading one income has two results: it does not hinder the right on entry, and ends it when it comes about later. -/
theorem same_income_two_results :
    careNotCountedOnEntry.applies witness ∧ incomeEndAfterChange.applies { witness with firstMonth := false } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, by decide, by decide⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, by decide⟩, rfl⟩⟩

/-! ## The other readings -/

/-- Čl. 60 with 'mjesečne prihode' read as the income of čl. 57: a veteran's care allowance is not counted. -/
def incomeEndSameIncome : Norm Person Step :=
  { incomeEnd with scope := fun s => s.otherConditions = true ∧ s.limit < s.listed + (if s.veteran then 0 else s.care) }

/-- One measure of income for one right: nothing collides. -/
theorem no_collision_if_one_income (s : Person) : ¬ Collide careNotCounted incomeEndSameIncome s := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  have h3 : s.listed + s.unlisted < s.limit := h1.2.2.2
  have h4 : s.limit < s.listed + (if s.veteran then 0 else s.care) := h2.2
  rw [h1.1] at h4
  simp at h4
  omega

/-- Čl. 57 st. 4 taken only for the cases čl. 60 reaches. -/
def careSharedCases : Norm Person Step :=
  { careNotCounted with scope := fun s => careNotCounted.scope s ∧ incomeEnd.scope s }

/-- Compared on the shared cases alone, čl. 57 st. 4 is the narrower rule and the right stands. -/
theorem settled_if_shared_cases_alone : Settled careSharedCases incomeEnd :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, widow, ⟨rfl, by decide⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 57 st. 4 decides a case čl. 60 does not reach: over the limit with the care allowance, under it without, the other income from an unlisted source. So it is not idle if čl. 60 prevails where they meet. -/
theorem exception_keeps_other_cases :
    careNotCounted.applies otherSource ∧ otherSource.limit < otherSource.listed + otherSource.unlisted + otherSource.care ∧
      ¬ incomeEnd.applies otherSource :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, by decide, fun h => absurd h.1.2 (by decide)⟩

end BihLaw.Findings.Bih4404
