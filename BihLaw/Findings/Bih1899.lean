import BihLaw.Defeasible

/-!
# BIH-1899: collecting a stateless person's travel document by proxy: open to every holder (state Zakon o putnim ispravama čl. 18 st. 7) vs only where the application was taken by the mobile station (rulebook 65/16 čl. 10 st. 1, 4)

Proved in MH-1392. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13), Pravilnik o putnoj ispravi za lice bez državljanstva
(Službeni glasnik BiH 65/16, in force 10. 9. 2016), Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte (79/13, in force 22. 10. 2013).

* ZPI čl. 18 st. 7: 'Putna isprava može se preuzeti lično, posredstvom opunomoćenika i poštom, na način koji će biti propisan uputstvom koje donosi
  Ministarstvo civilnih poslova Bosne i Hercegovine.' Čl. 4 st. 3: 'Putne isprave za strane državljane u smislu ovog Zakona su: … putna isprava za lica
  bez državljanstva …'.
* Rulebook čl. 10 st. 1: 'Putnu ispravu podnosilac zahtjeva preuzima lično u Službi.' St. 4: 'Izuzetno, putna isprava može biti preuzeta putem
  punomoćnika, u slučaju kada je zahtjev za izdavanje putne isprave Služba zaprimila putem mobilne radne stanice.'
* Instruction čl. 2: 'podnositelj zahtjeva u skladu sa odredbom člana 18. stav (7) Zakona … može odlučiti o načinu preuzimanja putne isprave lično,
  putem punomoćnika ili putem pošte'.

**The same reading as BIH-1876, another result.** There the rulebook of 2009 gave way to the later instruction of 2013, which agrees with the law. This rulebook
is later than the instruction, so *lex posterior* points to the rulebook (`rulebook_settled_over_instruction`): the instruction does not remove the clash.

**Readings.** (1) ZPI leaves the *manner* of collection to a bylaw, not the choice among the three ways. (2) The Zakon o strancima čl. 46 st. 2 lets the
ministry regulate 'postupanje prilikom izdavanja i druga tehnička pitanja'; it does not say that collection may depart from ZPI. (3) St. 6 of the
rulebook's čl. 10 (a proxy not authorised before the mobile station's officers brings a certified authorisation) says how a proxy proves the power in the
case of st. 4; it does not open collection by proxy to everybody, or 'Izuzetno … u slučaju kada' would mean nothing.

Minors and persons without capacity (čl. 10 st. 2, 3) are outside the situation type.
-/

namespace BihLaw.Findings.Bih1899

open BihLaw

/-- An adult stateless person's application for the travel document for stateless persons. -/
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

/-- ZPI čl. 18 st. 7 with čl. 4 st. 3 (quoted above): any of the three ways, for every travel document of the law. -/
def law : Norm Application Collection :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 18 st. 7" }
    enacted := 19971231
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Rulebook čl. 10 st. 4: a proxy may collect where the Service took the application through the mobile station. -/
def mobileStation : Exception Application :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva",
        gazette := "Službeni glasnik BiH 65/16", article := "čl. 10 st. 4" }
    holds := fun a => a.viaMobileStation = true }

/-- Rulebook čl. 10 st. 1: the applicant collects in person at the Service. -/
def rulebook : Norm Application Collection :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva",
        gazette := "Službeni glasnik BiH 65/16", article := "čl. 10 st. 1" }
    enacted := 20160910
    scope := fun _ => True
    exceptions := [mobileStation]
    deontic := .duty fun _ c => c = .inPerson }

/-- Instruction 79/13 čl. 2 (quoted above): every applicant chooses among the three ways. -/
def instruction : Norm Application Collection :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte",
        gazette := "Službeni glasnik BiH 79/13", article := "čl. 2" }
    enacted := 20131022
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

theorem rulebook_applies (a : Application) (h : a.viaMobileStation = false) : rulebook.applies a :=
  ⟨trivial, by simp [rulebook, mobileStation, h]⟩

/-- Witness: an adult stateless person applied at the Service's counter and sends an authorised person to collect the document. The law allows it for
every travel document; the rulebook demands collection in person, and its exception covers only applications taken by the mobile station. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨⟨false⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, rulebook_applies _ rfl, .byProxy, trivial, by simp⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

/-- Unlike in BIH-1876, the rulebook is the later bylaw: the instruction of 2013 does not displace it. -/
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

/-- Control: where the mobile station took the application the rulebook's duty to collect in person does not apply. -/
theorem no_clash_via_mobile_station : ¬ Collide law rulebook ⟨true⟩ :=
  not_collide_of_defeated_right ⟨mobileStation, by simp [rulebook], rfl⟩

end BihLaw.Findings.Bih1899
