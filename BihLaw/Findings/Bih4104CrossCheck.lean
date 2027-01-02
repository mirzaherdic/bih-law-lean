import BihLaw.Defeasible

/-!
# BIH-4104, second formalization (MH-3939)

Written from the claim and the articles alone. The law of Kanton Sarajevo on higher education orders a new institution to carry
out its institutional accreditation 'u roku od godinu dana' (čl. 49 st. 3). The accreditation rulebook lets a new institution
file the request for it three years after the work permit at the earliest (čl. 10 st. 1).

Čl. 49 st. 3 does not say from which day the year runs. The article's st. 1 counts 'od dana upisa u Registar', and its heading
speaks of the duties of new institutions, so the main theorem counts from that entry; the year from the work permit gives the
same result. A reading on which nothing collides is proved as a control: the year runs from the first day on which the request
may be filed (three years and one are the four years of čl. 78 st. 1). A second control: čl. 81 st. 2, which sends to the
time limits of the Ministry's acts for filing, read as making čl. 49 st. 3 give way.

Times are in months after the day of the work permit. The norms are of different rank, so `enacted` is left out.
-/

namespace BihLaw.Findings.Bih4104CrossCheck

/-- An institution with its seat in Kanton Sarajevo that has the minister's ruling that it meets the conditions for work. By
čl. 14 st. 2 of the founding rulebook (46/23) this ruling is the licence 'kojom se visokoškolskoj ustanovi odobrava rad', so it
is the 'dozvola za rad' of the accreditation rulebook. -/
structure Situation where
  /-- 'novoosnovana visokoškolska ustanova': founded for the first time and a legal person (rulebook čl. 10 st. 2); for the law,
  the heading of čl. 49 ('Obaveze novoosnovanih visokoškolskih ustanova'). -/
  newlyFounded : Bool
  /-- Month of the entry in the Register of institutions, which follows the ruling (čl. 47 st. 1). -/
  registeredAt : Nat
  deriving Repr, DecidableEq

/-- What the institution does about its institutional accreditation. An accreditation is given only on a request (law čl. 79
st. 2, čl. 80 st. 2; rulebook čl. 11, 12, 26), so it is completed some time after the filing, never before it. -/
inductive Conduct where
  | noRequest
  | request (filedAt monthsToRuling : Nat)
  deriving Repr, DecidableEq

/-- The accreditation is carried out by month `t`. -/
def Conduct.accreditedBy : Conduct → Nat → Prop
  | .noRequest, _ => False
  | .request f d, t => f + d ≤ t

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa"
    gazette := "Službene novine Kantona Sarajevo 48/23", article := article }

/-- Čl. 49 st. 3: "Visokoškolska ustanova je u roku od godinu dana dužna izvršiti institucionalnu akreditaciju.", with the
start of the year as a parameter. -/
def accreditWithinYearFrom (start : Situation → Nat) : Norm Situation Conduct :=
  { source := lawSource "čl. 49 st. 3"
    scope := fun s => s.newlyFounded = true
    deontic := .duty fun s c => c.accreditedBy (start s + 12) }

/-- The reading taken: the year runs from the entry in the Register, as in st. 1 of the article. -/
def accreditWithinYear : Norm Situation Conduct := accreditWithinYearFrom Situation.registeredAt

/-- Rulebook čl. 10 st. 1: "Visokoškolska ustanova kao novoosnovana visokoškolska ustanova zahtjev za akreditaciju može podnijeti
najranije tri godine, a najkasnije pet godina od dana dobijanja dozvole za rad." Its first limit: no request before the end of
the third year. -/
def noRequestBeforeThreeYears : Norm Situation Conduct :=
  { source := rulebookSource "čl. 10 st. 1"
    scope := fun s => s.newlyFounded = true
    deontic := .duty fun _ c => ∀ f d, c = .request f d → 36 ≤ f }

/-- Whatever the start of the year, no conduct keeps both where the year ends before the third year after the permit does. -/
theorem collide_of_start (start : Situation → Nat) (s : Situation) (hn : s.newlyFounded = true) (h : start s < 24) :
    Collide (accreditWithinYearFrom start) noRequestBeforeThreeYears s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hn, Norm.applies_of_no_exceptions rfl hn, ?_⟩
  intro c hc
  cases c with
  | noRequest => exact hc.1
  | request f d =>
    have h1 : f + d ≤ start s + 12 := hc.1
    have h2 : 36 ≤ f := hc.2 f d rfl
    omega

/-- A new institution entered in the Register in the month after its permit. With a permit of December 2023, the whole year of
čl. 49 st. 3 lies between the rulebook's entry into force (17 November 2023) and its amendment by 21/25 (29 May 2025). -/
def witness : Situation := { newlyFounded := true, registeredAt := 1 }

/-- **BIH-4104.** The law wants the accreditation done by month 13; the rulebook forbids to ask for it before month 36. A bylaw
against its law: no rule settles it. -/
theorem conflict : GenuineConflict accreditWithinYear noRequestBeforeThreeYears :=
  ⟨witness, collide_of_start _ witness rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same if the year runs from the work permit (month 0). -/
theorem conflict_from_permit : GenuineConflict (accreditWithinYearFrom fun _ => 0) noRequestBeforeThreeYears :=
  ⟨witness, collide_of_start _ witness rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails accreditWithinYear noRequestBeforeThreeYears witness :=
  have hc := collide_of_start Situation.registeredAt witness rfl (by decide)
  (superior_beats_posterior (a := accreditWithinYear) (b := noRequestBeforeThreeYears) rfl (by decide) (fun h => h)
    (fun h => h) hc.1 hc.2.1).2

/-- Control: if the year ran from the first day on which the rulebook admits the request, both could be kept, by the end of the
fourth year (čl. 78 st. 1). Not taken: no word of the law names that day, and the law would take its start from a bylaw. -/
theorem no_conflict_if_year_from_first_filing_day :
    ¬ GenuineConflict (accreditWithinYearFrom fun _ => 36) noRequestBeforeThreeYears := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  refine h (.request 36 12) ⟨Nat.le_refl 48, ?_⟩
  intro f d e
  cases e
  exact Nat.le_refl 36

/-- Control: if čl. 81 st. 2 ('obavezna podnijeti zahtjev … u skladu s rokovima utvrđenim aktima koje donose Agencija i
Ministarstvo') made čl. 49 st. 3 give way to the rulebook, the pair would be settled. Not taken: that paragraph leaves the day
of filing to the acts below the law and says nothing against the law's own time limit for completing the accreditation. -/
theorem settled_if_law_yields :
    Settled noRequestBeforeThreeYears { accreditWithinYear with yields := fun src => src.rank = .bylaw } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih4104CrossCheck
