import BihLaw.Defeasible

/-!
# BIH-1900: collecting a refugee's travel document by post: allowed (state Zakon o putnim ispravama čl. 18 st. 7) vs in person or by proxy at the Ministry (rulebook 65/16 čl. 10 st. 1)

Proved in MH-1392. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13), Pravilnik o putnoj ispravi za izbjeglice (Službeni glasnik BiH
65/16, in force 10. 9. 2016), Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte (79/13, in force 22. 10. 2013).

* ZPI čl. 18 st. 7: 'Putna isprava može se preuzeti lično, posredstvom opunomoćenika i poštom, na način koji će biti propisan uputstvom koje donosi
  Ministarstvo civilnih poslova Bosne i Hercegovine.' Čl. 4 st. 3 counts the 'putna isprava za izbjeglice' among the travel documents of the law.
* Rulebook čl. 10 st. 1: 'Putnu ispravu podnosilac zahtjeva preuzima lično ili putem punomoćnika u Ministarstvu.'
* Instruction čl. 2: the applicant 'može odlučiti o načinu preuzimanja putne isprave lično, putem punomoćnika ili putem pošte'.

**The reading it rests on.** St. 1 is read as closed: it takes two of the law's three ways, leaves out the third, and fixes the place ('u Ministarstvu'). The
rulebook for stateless persons, issued the same day by the same ministry, shows that such a sentence is meant as closed: there st. 1 names collection in
person only, and a proxy needs an express exception ('Izuzetno', st. 4). If st. 1 only named the usual ways, there would be no clash (`no_clash_if_not_closed`).

**What does not remove it.** The instruction of 2013 is the earlier bylaw (`rulebook_settled_over_instruction`). The application form of the Ministry of
Security (64/16 čl. 3 st. 3 tač. l, in force 7. 9. 2016) still has the box 'putem pošte'; it is earlier too, and it shows a refugee being offered what
čl. 10 then refuses. The Zakon o azilu čl. 75 itself speaks of the document 'propisanu … Zakonom o putnim ispravama BiH', so that law applies.
ZPI leaves the manner to a bylaw, not the choice among the three ways (as in BIH-1876 and BIH-1899).

Minors (čl. 10 st. 2, 3) are outside the situation type.
-/

namespace BihLaw.Findings.Bih1900

open BihLaw

/-- An adult refugee whose travel document is ready to be collected. Neither provision has a further condition. -/
structure Refugee where
  deriving DecidableEq, Repr

/-- How the document is collected. -/
inductive Collection where
  | inPerson
  | byProxy
  | byPost
  deriving DecidableEq, Repr

/-- ZPI čl. 18 st. 7 with čl. 4 st. 3 (quoted above): any of the three ways, for every travel document of the law. -/
def law : Norm Refugee Collection :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 18 st. 7" }
    enacted := 19971231
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 10 st. 1 (quoted above), read as closed: in person or by proxy, at the Ministry. -/
def rulebook : Norm Refugee Collection :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice", gazette := "Službeni glasnik BiH 65/16",
        article := "čl. 10 st. 1" }
    enacted := 20160910
    scope := fun _ => True
    deontic := .duty fun _ c => c = .inPerson ∨ c = .byProxy }

/-- Instruction 79/13 čl. 2 (quoted above): every applicant chooses among the three ways. -/
def instruction : Norm Refugee Collection :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte",
        gazette := "Službeni glasnik BiH 79/13", article := "čl. 2" }
    enacted := 20131022
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Witness: a refugee living far from Sarajevo asks for the document by post. The law allows it for every travel document; the rulebook has the document
collected at the Ministry, in person or by proxy. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨⟨⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, .byPost, trivial, by simp⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

/-- The rulebook is the later bylaw: the instruction of 2013 does not displace it. -/
theorem rulebook_settled_over_instruction : Settled rulebook instruction := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [instruction, rulebook], by simp [instruction], by simp [instruction, rulebook]⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 trivial
  | posterior => exact absurd hp.2.2.2.2 (by simp [instruction, rulebook])
  | superior => rcases hp.1 with h | h | h <;> simp_all [instruction, rulebook, Rank.Above, StateConstitutionOver]
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The reading **not** taken: st. 1 names the usual ways and leaves the others open, so it too only permits. -/
def rulebookNotClosed : Norm Refugee Collection :=
  { rulebook with deontic := .permission fun _ c => c = .inPerson ∨ c = .byProxy }

theorem no_clash_if_not_closed (r : Refugee) : ¬ Collide law rulebookNotClosed r := fun h => h.2.2

end BihLaw.Findings.Bih1900
