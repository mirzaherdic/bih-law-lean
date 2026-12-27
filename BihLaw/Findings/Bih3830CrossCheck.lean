import BihLaw.Defeasible

/-!
# BIH-3830, blind cross-check (MH-2579)

Independent second formalization, from the claim and the corpus text only. A payer has corrected a return once already, or the year has
ended, when the Brčko Tax Administration notifies a further error. Čl. 26 st. 4 lets an amended return be filed only once for the
period and not after the end of the year; čl. 26 st. 5 obliges the payer to file one in line with the notice.
-/

namespace BihLaw.Findings.Bih3830CrossCheck

/-- Zakon o Poreznoj upravi of Brčko District, at the article given. -/
def zpu (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20"
    article }

/-- One payer and one accounting period. -/
structure Situation where
  /-- a return for the period was filed (čl. 26 st. 1, 5: 'ranije podnesenoj') -/
  returnFiled : Bool
  /-- amended returns already filed for the period, after the time for the return itself (čl. 26 st. 2 counts earlier ones as the return) -/
  amended : Nat
  /-- the year in which the return was due has ended -/
  yearOver : Bool
  /-- the Tax Administration has notified an error or omission in the return (čl. 26 st. 5) -/
  notified : Bool

structure Conduct where
  /-- the payer now files a (further) amended return for the period -/
  files : Bool

/-- The point from which čl. 26 st. 4 shuts out an amended return. -/
def Closed (s : Situation) : Prop := 1 ≤ s.amended ∨ s.yearOver = true

/-- Čl. 26 st. 4: 'Izmijenjena porezna prijava može se podnijeti samo jednom za obračunski period na koji se prijava odnosi, a najkasnije do
kraja godine u kojoj je rok za podnošenje porezne prijave'. Read as a ban for the cases it shuts out: one was filed, or the year is over. -/
def once : Norm Situation Conduct where
  source := zpu "čl. 26 st. 4"
  scope s := s.returnFiled = true ∧ Closed s
  deontic := .duty fun _ c => c.files = false

/-- Čl. 26 st. 5: 'Ukoliko porezni obveznik primi obavještenje od Porezne uprave o napravljenoj greški ili propustu u ranije podnesenoj poreznoj
prijavi, dužan je izmijenjenu poreznu prijavu podnijeti u skladu s obavještenjem'. No number, no last day and no reference to st. 4. -/
def onNotice : Norm Situation Conduct where
  source := zpu "čl. 26 st. 5"
  scope s := s.returnFiled = true ∧ s.notified = true
  deontic := .duty fun _ c => c.files = true

/-- The payer amended the return once in May; in September of that year the Tax Administration notifies another error. -/
def witness : Situation := { returnFiled := true, amended := 1, yearOver := false, notified := true }

theorem unsettled : ¬ Settled once onNotice ∧ ¬ Settled onNotice once :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with notified := false }) (by simp [once, Closed, witness]) (by simp [onNotice, witness]))
    (not_moreSpecific_of (t := { witness with amended := 0 }) (by simp [onNotice, witness]) (by simp [once, Closed, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness may not file a second amended return and must. It rests on reading st. 4 as a ban for the cases it shuts out; see
`settled_if_general_limit`. -/
theorem conflict : GenuineConflict once onNotice := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [once, Closed, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [onNotice, witness]), ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  simp only [] at h1 h2
  rw [h1] at h2; cases h2

/-- The year's end alone is enough: no amended return yet, but the notice comes in the next year. -/
theorem collide_after_year : Collide once onNotice { witness with amended := 0, yearOver := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [once, Closed, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [onNotice, witness]), ?_⟩
  intro c ⟨h1, h2⟩
  simp only [] at h1 h2
  rw [h1] at h2; cases h2

/-- The other reading of čl. 26 st. 4: a limit on every amended return, with number and time in the conduct. -/
def limit : Norm Situation Conduct :=
  { once with
    scope := fun s => s.returnFiled = true
    deontic := .duty fun s c => c.files = true → ¬ Closed s }

/-- Control, the main objection: read so, st. 5 (only returns the Administration has notified) is strictly narrower and prevails as the
special rule of the same article. -/
theorem settled_if_general_limit : Settled onNotice limit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with notified := false }, by simp [limit, witness], by simp [onNotice, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a first amended return within the year meets both paragraphs. -/
theorem no_collision_when_open (s : Situation) (h : ¬ Closed s) : ¬ Collide once onNotice s :=
  fun hc => h hc.1.1.2

end BihLaw.Findings.Bih3830CrossCheck
