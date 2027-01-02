import BihLaw.Defeasible

/-!
# BIH-4384, second formalization (MH-3966)

Written from the claim and the articles alone. To decide on the permanent allowance the body adds up the household's income. The cantonal law
counts 'primanja po propisima o boračko-invalidskoj zaštiti' (čl. 15 st. 1 tač. 4) and leaves out a personal disability allowance ('lična
invalidnina') only if it was obtained under three named laws (st. 4), the veterans' law not among them. The FBiH law does not count an
'invalidnina za oštećenje organizma' under any law (čl. 27 st. 3).

That a war invalid's 'lična invalidnina' is such a benefit: FBiH Zakon o pravima branilaca i članova njihovih porodica čl. 9 st. 1 and 2 and
čl. 12 st. 1 (its group follows the percentage of 'oštećenje organizma'), čl. 33 st. 1 (a choice between it and the 'novčana naknada za
oštećenje organizma po drugom propisu' for the same damage).

Controls: čl. 15 st. 4 with its last words tied to the last items alone; čl. 27 st. 3 kept to benefits outside the veterans' law.
-/

namespace BihLaw.Findings.Bih4384CrossCheck

/-- What the receipt is paid for. -/
inductive Benefit where
  /-- Personal disability allowance, for damage to the body ('lična invalidnina'). -/
  | personalDisability
  /-- Allowance for care and help by another person. -/
  | care
  | orthopaedic
  | permanentAllowance
  | childAllowance
  | scholarship
  /-- Disability allowance of the family of a killed or deceased veteran ('porodična invalidnina') and other receipts. -/
  | other
  deriving Repr, DecidableEq

/-- A household member's receipt, when the body determines the household's income. -/
structure Situation where
  /-- The income is determined for the permanent allowance (FBiH čl. 27 st. 1; cantonal čl. 12, 13). -/
  forPermanentAllowance : Bool
  benefit : Benefit
  /-- Paid under the rules on the protection of veterans and war invalids or of civilian victims of war (cantonal čl. 15 st. 1 tač. 4). -/
  underVeteransOrVictimsRules : Bool
  /-- Obtained under the federal law on social protection, 52/22 or the cantonal law itself (cantonal čl. 15 st. 4). -/
  underListedLaws : Bool
  deriving Repr, DecidableEq

/-- What the body does with the receipt. -/
inductive Conduct where
  | count
  | leaveOut
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

/-- Čl. 15 st. 1: "Ukupan prihod domaćinstva čine prihodi koje članovi domaćinstva ostvaruju po osnovu: … 4. primanja po propisima o
boračko-invalidskoj zaštiti i zaštiti civilnih žrtava rata". St. 4, the exception: "Prihodom se ne smatraju: lična invalidnina, novčana naknada
za pomoć i njegu od strane drugog lica, ortopedski dodatak, stalna novčana pomoć, dječiji dodatak i stipendije učenika i studenata ostvareni u
skladu sa Federalnim zakonom, Zakonom o materijalnoj podršci … i ovim zakonom." 'Ostvareni' (masculine plural) is read with the whole list.
With the scholarships alone it would be 'ostvarene'; with 'dječiji dodatak i stipendije' together it fits as well, so the grammar does not decide
(corrected after the comparison). -/
def cantonal : Norm Situation Conduct :=
  { source := cantonSource "čl. 15 st. 1 tač. 4"
    scope := fun s => s.forPermanentAllowance = true ∧ s.underVeteransOrVictimsRules = true
    exceptions :=
      [{ source := cantonSource "čl. 15 st. 4", holds := fun s => s.benefit ≠ .other ∧ s.underListedLaws = true }]
    deontic := .duty fun _ c => c = .count }

/-- Čl. 27 st. 3: "Kod utvrđivanja prihoda domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir prihodi ostvareni na ime novčane
naknade, odnosno invalidnine za oštećenje organizma, novčane naknade za pomoć i njegu od strane drugog lica, dodatka na djecu i stipendije
učenika i studenata." It limits the canton's power of st. 1 to say which income counts, and names no law under which the benefit is paid. -/
def federal : Norm Situation Conduct :=
  { source := federalSource "čl. 27 st. 3"
    scope := fun s => s.forPermanentAllowance = true ∧
      (s.benefit = .personalDisability ∨ s.benefit = .care ∨ s.benefit = .childAllowance ∨ s.benefit = .scholarship)
    deontic := .duty fun _ c => c = .leaveOut }

/-- A war invalid's household asks for the permanent allowance; the invalid is paid a personal disability allowance under the FBiH veterans'
law, which is none of the three laws of čl. 15 st. 4. -/
def witness : Situation :=
  { forPermanentAllowance := true, benefit := .personalDisability, underVeteransOrVictimsRules := true, underListedLaws := false }

theorem collide : Collide cantonal federal witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, ?_⟩
  · intro e he
    simp only [cantonal, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => nomatch h.2
  · intro c ⟨h1, h2⟩
    have h : Conduct.count = .leaveOut := Eq.trans (Eq.symm h1) h2
    cases h

/-- **BIH-4384.** The body must count the war invalid's allowance under the cantonal law and must leave it out under the federal one. Two
legal orders; neither article gives way in words. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading: the last words of čl. 15 st. 4 tied to the child allowance and the scholarships, so that a 'lična invalidnina' is left out
under whatever law. No words exclude it. -/
def cantonalWideExemption : Norm Situation Conduct :=
  { cantonal with exceptions :=
      [{ source := cantonSource "čl. 15 st. 4",
         holds := fun s => s.benefit ≠ .other ∧ (s.benefit = .childAllowance ∨ s.benefit = .scholarship → s.underListedLaws = true) }] }

theorem no_collision_on_disability_allowance_if_wide {s : Situation} (h : s.benefit = .personalDisability) :
    ¬ GenuineConflictAt cantonalWideExemption federal s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, by
    refine ⟨?_, ?_⟩
    · rw [h]; exact fun h' => nomatch h'
    · intro h'; rw [h] at h'; rcases h' with h' | h' <;> cases h'⟩)

/-- Control: čl. 27 st. 3 kept to benefits outside the rules on veterans and victims. Not taken: it has no such limit. -/
def federalNarrow : Norm Situation Conduct :=
  { federal with scope := fun s => federal.scope s ∧ s.underVeteransOrVictimsRules = false }

theorem no_conflict_if_federal_narrow : ¬ GenuineConflict cantonal federalNarrow := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2
  have h2 := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih4384CrossCheck
