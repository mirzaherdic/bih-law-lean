import BihLaw.Defeasible

/-!
# BIH-2369, cross-check (MH-2183)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Two texts name the body that appoints and dismisses the judges and prosecutors of Republika Srpska. The Constitution of
Republika Srpska names its own 'Visoki sudski i tužilački savjet Republike Srpske' (čl. 121a st. 2, čl. 130). The state law names
the Council it founds, an independent organ of BiH (čl. 1 st. 2, čl. 17), and abolished the Council of Republika Srpska (čl. 91 st. 1).
-/

namespace BihLaw.Findings.Bih2369CrossCheck

inductive Order where
  | state | federation | republikaSrpska | brcko
  deriving DecidableEq

/-- The office. Judges of an entity's constitutional court are excepted by both texts. -/
inductive Office where
  | judge | constitutionalCourtJudge | prosecutor
  deriving DecidableEq

inductive Step where
  | appointment
  /-- Dismissal as the result of a disciplinary procedure. -/
  | dismissal
  deriving DecidableEq

structure Decision where
  order : Order
  office : Office
  step : Step
  deriving DecidableEq

/-- Who takes the decision. -/
inductive Body where
  | councilRS | councilBiH | other
  deriving DecidableEq

/-- Čl. 121a st. 2: "Nadležnosti Visokog sudskog i tužilačkog savjeta, između ostalog, uključuju imenovanje, sprovođenje
disciplinskog postupka i razrješenje sudija, osim sudija Ustavnog suda Republike Srpske i obuhvataju i javne tužioce i zamjenike
javnih tužilaca u Republici Srpskoj"; the first sentence gives the full name, 'Visoki sudski i tužilački savjet Republike Srpske'.
Čl. 130: "Sudije, uključujući i predsjednike sudova, javne tužioce i zamjenike javnih tužilaca odabira, imenuje, provodi
disciplinski postupak protiv i razrješava Visoki sudski i tužilački savjet u skladu sa zakonom."
'U skladu sa zakonom' says how the Council acts, not that a law may name another body. -/
def rsConstitution : Norm Decision Body :=
  (fixes
    { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
      gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
      article := "čl. 121a st. 2, čl. 130" }
    (fun s => s.order = .republikaSrpska ∧ s.office ≠ .constitutionalCourtJudge) Body.councilRS).toNorm

/-- Čl. 17: "Vijeće ima sljedeće nadležnosti: (1) imenuje sudije, uključujući predsjednike sudova, … u sve sudove na državnom,
entitetskom, kantonalnom, okružnom, osnovnom i općinskom nivou …, sa izuzetkom ustavnih sudova entitetâ …; (2) imenuje glavne
tužioce, zamjenike glavnog tužioca i tužioce u sva tužilaštva …". Dismissal: tač. 4 (disciplinary measures), čl. 58 st. 1 tač. f
('razrješenje od dužnosti'), čl. 88 st. 1 tač. e ('razrješenja od strane Vijeća kao rezultat disciplinskog postupka').
Čl. 91 st. 1: the councils founded by the three earlier laws, that of Republika Srpska among them, 'ukidaju se'. -/
def stateLaw : Norm Decision Body :=
  (fixes
    { jurisdiction := .state, rank := .law
      act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
      article := "čl. 17 tač. 1, 2 i 4, čl. 91 st. 1" }
    (fun s => s.office ≠ .constitutionalCourtJudge) Body.councilBiH).toNorm

/-- The appointment of a judge of a court in Republika Srpska. -/
def witness : Decision := { order := .republikaSrpska, office := .judge, step := .appointment }

/-- The two texts collide in every decision on a judge or prosecutor of Republika Srpska, appointment or dismissal. -/
theorem collide_all (s : Decision) (hr : s.order = .republikaSrpska) (hc : s.office ≠ .constitutionalCourtJudge) :
    Collide rsConstitution stateLaw s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hc⟩, Norm.applies_of_no_exceptions rfl hc,
    fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩

/-- **The conflict.** One appointment of a judge in Republika Srpska: the Constitution gives it to the Council of Republika
Srpska, the state law to the Council of BiH. One decision has one author. The orders differ and neither text yields. -/
theorem conflict : GenuineConflict rsConstitution stateLaw :=
  ⟨witness, collide_all witness rfl (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: since the state Council is the legal successor of the abolished one (čl. 91 st. 2), the name in the
Constitution would now mean the state Council. The Constitution's own words name a Council 'Republike Srpske'. -/
def rsConstitutionSuccessor : Norm Decision Body :=
  { rsConstitution with deontic := .duty fun _ c => c = Body.councilBiH }

/-- Control: on that reading nothing collides. The finding rests on the name as written. -/
theorem no_conflict_if_successor : ¬ GenuineConflict rsConstitutionSuccessor stateLaw := by
  rintro ⟨s, ⟨_, _, h⟩, _⟩
  exact h Body.councilBiH ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2369CrossCheck
