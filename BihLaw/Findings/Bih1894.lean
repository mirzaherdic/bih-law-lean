import BihLaw.Defeasible

/-!
# BIH-1894: refugee's application for a travel document through an authorised person: allowed (state Zakon o azilu čl. 75) vs filed in person (rulebook 65/16 čl. 5 st. 1)

Formalized in MH-1391.

* Zakon o azilu (11/16, 16/16; in force 27. 2. 2016) čl. 75: 'Na lični zahtjev, odnosno zahtjev staratelja, opunomoćenika ili zakonskog zastupnika stranca kome je
  konačnom odlukom iz člana 41. (1) a) ovog zakona priznat status izbjeglice u BiH Ministarstvo može izdati putnu ispravu'.
* Pravilnik o putnoj ispravi za izbjeglice (65/16; in force 10. 9. 2016) čl. 5 st. 1: 'Zahtjev za izdavanje putne isprave, lice s priznatim izbjegličkim statusom …
  podnosi lično Ministarstvu sigurnosti'. St. 2: 'Teško bolesna i nepokretna lica zahtjev … podnose putem mobilne radne stanice.' St. 3: for a minor and a person
  without legal capacity a parent, guardian or other legal representative files.
* Zakon o putnim ispravama (ZPI) čl. 18 st. 1: 'Zahtjev za izdavanje putne isprave podnosi se lično', for all travel documents.

**The readings.**
* 'Lično' excludes an authorised person. The law sets the two side by side ('lični zahtjev, odnosno zahtjev … opunomoćenika'; also čl. 73 st. 2), and so does the
  rulebook where it wants both: čl. 10 st. 1 'preuzima lično ili putem punomoćnika'.
* 'Može izdati' leaves open whether the Ministry must issue. Who may apply is said without it, so the discretion does not touch this pair.
* Rulebook čl. 6 st. 2 wants a photograph, fingerprints and a signature from the applicant 'uz zahtjev'. The refugee may have to come for them; that is another duty
  than who files the application, and it is not encoded.
* ZPI čl. 18 st. 1 is a law and also says 'lično'. It is the earlier and general rule for every travel document; čl. 75 is later and only for refugees, so it
  prevails (`asylum_law_settled_over_travel_law`). The rulebook cannot rest on the rule that gave way.
-/

namespace BihLaw.Findings.Bih1894

open BihLaw

/-- An application for a travel document. -/
structure Application where
  /-- for the travel document for refugees, by a person whose refugee status is recognised by a final decision -/
  refugee : Bool
  /-- a minor or a person without legal capacity (rulebook čl. 5 st. 3) -/
  minorOrIncapable : Bool
  /-- seriously ill and immobile (rulebook čl. 5 st. 2) -/
  illAndImmobile : Bool
  deriving DecidableEq, Repr

/-- Who files it. -/
inductive Filer where
  | inPerson
  | authorisedPerson
  | guardianOrLegalRepresentative
  deriving DecidableEq, Repr

/-- Asylum law čl. 75 (quoted above). Condition: recognised refugee status. Allowed: filing in person or by a guardian, authorised person or legal representative. -/
def law : Norm Application Filer :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o azilu", gazette := "Službeni glasnik BiH 11/16, 16/16", article := "čl. 75" }
    enacted := 20160227
    scope := fun a => a.refugee = true
    deontic := .permission fun _ _ => True }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za izbjeglice", gazette := "Službeni glasnik BiH 65/16", article }

/-- Rulebook čl. 5 st. 1 (quoted above). Condition: a refugee. St. 2 (mobile station) and st. 3 (minors, no legal capacity) are exceptions. Compliant: filed in
person. -/
def rulebook : Norm Application Filer :=
  { source := rulebookSrc "čl. 5 st. 1"
    enacted := 20160910
    scope := fun a => a.refugee = true
    exceptions :=
      [ { source := rulebookSrc "čl. 5 st. 2", holds := fun a => a.illAndImmobile = true },
        { source := rulebookSrc "čl. 5 st. 3", holds := fun a => a.minorOrIncapable = true } ]
    deontic := .duty fun _ f => f = .inPerson }

def witness : Application := { refugee := true, minorOrIncapable := false, illAndImmobile := false }

/-- The witness in words: a healthy adult refugee sends an authorised person to the Ministry with the application for the travel document. The law admits the
application; the rulebook has the refugee file it in person. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, by simp [rulebook, witness]⟩, .authorisedPerson, trivial, Filer.noConfusion⟩,
    unsettled_of_rank_ne (by simp [law, rulebook, rulebookSrc]) (fun h => h) (fun h => h)⟩

/-- Control: for a minor or a person without legal capacity the rulebook's st. 1 does not apply. -/
theorem apart_for_minors (a : Application) (h : a.minorOrIncapable = true) : ¬ Collide law rulebook a :=
  not_collide_of_defeated_right ⟨{ source := rulebookSrc "čl. 5 st. 3", holds := fun a => a.minorOrIncapable = true }, by simp [rulebook], h⟩

/-- ZPI čl. 18 st. 1 (quoted above), for every travel document; its other rules on filing (st. 1 second half, 2, 5, 6) are left out, which only widens it. -/
def travelLaw : Norm Application Filer :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 18 st. 1" }
    enacted := 19971231
    scope := fun _ => True
    deontic := .duty fun _ f => f = .inPerson }

/-- The asylum law is later and narrower, so the travel document law gives way to it. -/
theorem asylum_law_settled_over_travel_law : Settled law travelLaw := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [law, travelLaw], by simp [travelLaw], by simp [law, travelLaw]⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 ⟨false, false, false⟩ trivial : false = true)
  | posterior => exact absurd hp.2.2.2.2 (by simp [law, travelLaw])
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih1894
