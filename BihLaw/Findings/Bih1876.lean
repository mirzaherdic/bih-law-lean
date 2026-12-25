import BihLaw.Defeasible

/-!
# BIH-1876: collecting a travel document by proxy: open to every holder (state Zakon o putnim ispravama čl. 18 st. 7) vs only where the application was taken by the mobile station (rulebook 55/09 čl. 2 st. 1, 3 st. 1). REJECTED

Examined in MH-1382. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13), Pravilnik o načinu preuzimanja putnih isprava (Službeni
glasnik BiH 55/09, in force 22. 7. 2009) and Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte (79/13, in force 22. 10. 2013).

* ZPI čl. 18 st. 7 (added by 60/13): 'Putna isprava može se preuzeti lično, posredstvom opunomoćenika i poštom, na način koji će biti propisan uputstvom
  koje donosi Ministarstvo civilnih poslova Bosne i Hercegovine.'
* Rulebook čl. 2 st. 1: 'Putnu ispravu podnosilac zahtjeva …, preuzima lično kod organa nadležnog za izdavanje putne isprave …'; čl. 3 st. 1: 'Izuzetno,
  putna isprava može se preuzeti putem punomoćnika, u slučaju kada je zahtjev … zaprimio putem mobilne radne stanice.'
* Instruction čl. 2: 'Prilikom podnošenja zahtjeva …, podnositelj zahtjeva u skladu sa odredbom člana 18. stav (7) Zakona o putnim ispravama BiH može
  odlučiti o načinu preuzimanja putne isprave lično, putem punomoćnika ili putem pošte …'

**Why rejected.** Taken alone, the law and the rulebook collide (`conflict_if_rulebook_still_applied`). But the rulebook's rule no longer governs the case:
the same ministry has since regulated it anew, for every applicant, in the very instruction the law calls for. Rulebook and instruction are bylaws of one legal
order, neither issued under the other, so *lex posterior* settles the pair for the instruction (`instruction_settled`), which agrees with the law
(`law_and_instruction_agree`). No norm in force for the case is left that contradicts the law. The instruction does not name the rulebook, and no act
repealing it was found; what remains is a need to tidy up, not a clash.

The rulebook's rule is modelled as general (every applicant), with čl. 3 st. 1 as its exception, as the act words it. It is not a special rule for
applications made at the counter, which *lex specialis* could protect.
Minors (rulebook čl. 2 st. 3, 4) and dispatch by consular missions (st. 2) are outside the situation type: an adult applies at the counter in BiH or
through the mobile station.
-/

namespace BihLaw.Findings.Bih1876

open BihLaw

/-- An adult's application for a travel document. -/
structure Application where
  /-- taken through the mobile station ('putem mobilne radne stanice') -/
  viaMobileStation : Bool
  deriving DecidableEq, Repr

/-- How the document is collected. -/
inductive Collection where
  | inPerson
  | byProxy
  | byPost
  deriving DecidableEq, Repr

/-- ZPI čl. 18 st. 7 (quoted above): every holder may collect in any of the three ways. -/
def law : Norm Application Collection :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 18 st. 7" }
    enacted := 19971231
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 3 st. 1: a proxy may collect where the mobile station took the application. -/
def mobileStation : Exception Application :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu preuzimanja putnih isprava", gazette := "Službeni glasnik BiH 55/09",
        article := "čl. 3 st. 1" }
    holds := fun a => a.viaMobileStation = true }

/-- Rulebook čl. 2 st. 1: the applicant collects in person. -/
def rulebook : Norm Application Collection :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o načinu preuzimanja putnih isprava", gazette := "Službeni glasnik BiH 55/09",
        article := "čl. 2 st. 1" }
    enacted := 20090722
    scope := fun _ => True
    exceptions := [mobileStation]
    deontic := .duty fun _ c => c = .inPerson }

/-- Instruction čl. 2: every applicant chooses among the three ways. -/
def instruction : Norm Application Collection :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte",
        gazette := "Službeni glasnik BiH 79/13", article := "čl. 2" }
    enacted := 20131022
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

theorem rulebook_applies (a : Application) (h : a.viaMobileStation = false) : rulebook.applies a :=
  ⟨trivial, by simp [rulebook, mobileStation, h]⟩

/-- Rulebook and instruction do collide for an application made at the counter: this is the case *lex posterior* decides. -/
theorem instruction_collides (a : Application) (h : a.viaMobileStation = false) : Collide instruction rulebook a :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, rulebook_applies a h, .byProxy, trivial, by simp⟩

/-- The later instruction prevails over the rulebook, and no rule points the other way. -/
theorem instruction_settled : Settled instruction rulebook := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [instruction, rulebook], by simp [rulebook], by simp [instruction, rulebook]⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 trivial
  | posterior => exact absurd hp.2.2.2.2 (by simp [instruction, rulebook])
  | superior => rcases hp.1 with h | h | h <;> simp_all [instruction, rulebook, Rank.Above, StateConstitutionOver]
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- So rulebook and instruction are in no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict instruction rulebook :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl instruction_settled) h

/-- The instruction that now governs the case contradicts nothing in the law. -/
theorem law_and_instruction_agree (a : Application) : ¬ Collide law instruction a := fun h => h.2.2

/-- Control, the reading **not** taken: had the instruction not displaced the rulebook, the rulebook would contradict the law. -/
theorem conflict_if_rulebook_still_applied : GenuineConflict law rulebook :=
  ⟨⟨false⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, rulebook_applies _ rfl, .byProxy, trivial, by simp⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1876
