import BihLaw.Defeasible

/-!
# BIH-1878, cross-check (MH-1709)

Second, independent formalization, written from the claim and the articles alone.

* Zakon o putnim ispravama BiH čl. 3 st. 1: a citizen has the right to a travel document under the conditions of
  the law. Those that stop an application are in čl. 21; a ban on issuing is a protective measure of at most two
  years for the offences of čl. 25a st. 1 (čl. 25a st. 2).
* Uputstvo (55/09, 103/13) čl. 4 st. 5: "Oduzimanje putne isprave predstavlja zabranu za izdavanje nove putne
  isprave istoj osobi", with no time limit and for every ground of seizure.

A seizure is no ground of refusal in čl. 21. The law ties a ban to a seizure only in čl. 24a st. 2 ("Nalog …
također sadrži zabranu izdavanja nove putne isprave"), in force until 30 June 2008 (čl. 33a), which shows that a
seizure under čl. 23 does not contain one. The witness is a seizure under čl. 23 st. 1 tač. b (the holder let another
person use the document), an offence of čl. 25b, for which no protective measure is provided at all.
-/

namespace BihLaw.Findings.Bih1878CrossCheck

/-- The ground on which an earlier travel document was seized (čl. 23 st. 1). -/
inductive Ground where
  | falseInformation
  | lentToAnother
  | citizenshipEnded
  | reasonOfArticle21
  deriving DecidableEq

/-- An application for a new travel document. -/
structure Situation where
  /-- 'Državljanin Bosne i Hercegovine' (čl. 3 st. 1). -/
  citizen : Bool
  /-- The earlier document was seized, and on which ground (čl. 23 st. 1; instruction čl. 3 and 4). -/
  seized : Option Ground
  /-- The applicant holds a valid document of the same kind (čl. 4 st. 2: 'samo jednu putnu ispravu iste vrste'). -/
  holdsSameKind : Bool
  /-- 'ispravno popunjen zahtjev sa priloženim dokumentima propisanim članom 19.' (čl. 21 st. 1 tač. 1). -/
  completeApplication : Bool
  /-- A refusal 'u skladu sa zakonom o krivičnom postupku' (čl. 21 st. 1 tač. 2) is in force. -/
  criminalProcedureBar : Bool
  /-- A competent court asked for the refusal because of an enforceable debt (čl. 21 st. 1 tač. 3). -/
  courtRequestForDebt : Bool
  /-- The authority holds that there is a founded suspicion of drug, customs or trade offences (čl. 21 st. 2). -/
  suspicionInvoked : Bool
  /-- A protective measure banning the issue of a travel document is in force (čl. 25a st. 2, 'do dvije godine'). -/
  banMeasureInForce : Bool

/-- What the authority decides on the application. -/
inductive Decision where
  | issue
  | refuse
  deriving DecidableEq

def law (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o putnim ispravama Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
  article := article

def instruction (article : String) : Source where
  jurisdiction := .state
  rank := .bylaw
  act := "Uputstvo o načinu oduzimanja i poništavanja putnih isprava"
  gazette := "Službeni glasnik BiH 55/09, 103/13"
  article := article

/-- Čl. 3 st. 1: "Državljanin Bosne i Hercegovine … ima pravo na putnu ispravu pod uslovima propisanim ovim
zakonom." The conditions: no other document of the same kind (čl. 4 st. 2) and a complete application (čl. 19,
čl. 21 st. 1 tač. 1).

Exceptions: čl. 21 st. 1 tač. 2 (criminal procedure) and 3 (debts, 'na zahtjev nadležnog suda'), čl. 21 st. 2
(suspicion, 'može se odbiti'), and čl. 25a st. 2: "Za prekršaje iz stava 1. … ovog člana može se izreći
zaštitna mjera oduzimanja putne isprave, odnosno zaštitna mjera zabrane izdavanja putne isprave do dvije
godine." -/
def rightToDocument : Norm Situation Decision where
  source := law "čl. 3 st. 1"
  scope s := s.citizen = true ∧ s.holdsSameKind = false ∧ s.completeApplication = true
  exceptions := [
    { source := law "čl. 21 st. 1 tač. 2", holds := fun s => s.criminalProcedureBar = true },
    { source := law "čl. 21 st. 1 tač. 3", holds := fun s => s.courtRequestForDebt = true },
    { source := law "čl. 21 st. 2", holds := fun s => s.suspicionInvoked = true },
    { source := law "čl. 25a st. 2", holds := fun s => s.banMeasureInForce = true }]
  deontic := .permission fun _ d => d = .issue

/-- Čl. 4 st. 5: "Oduzimanje putne isprave predstavlja zabranu za izdavanje nove putne isprave istoj osobi." -/
def seizureBan : Norm Situation Decision where
  source := instruction "čl. 4 st. 5"
  scope s := s.seized.isSome = true
  deontic := .duty fun _ d => d ≠ .issue

/-- A citizen let another person use their passport and it was seized for that (čl. 23 st. 1 tač. b). They hold no
other passport and file a complete application for a new one. No ground of čl. 21 is present and no
protective measure was imposed. -/
def witness : Situation where
  citizen := true
  seized := some .lentToAnother
  holdsSameKind := false
  completeApplication := true
  criminalProcedureBar := false
  courtRequestForDebt := false
  suspicionInvoked := false
  banMeasureInForce := false

theorem right_applies : rightToDocument.applies witness := by
  simp [Norm.applies, rightToDocument, witness]

theorem ban_applies : seizureBan.applies witness := by
  simp [Norm.applies, seizureBan, witness]

/-- In `witness` the law gives the right to a new passport, and the instruction forbids issuing it because the
earlier one was seized. A bylaw does not displace its law by being narrower or later. -/
theorem conflict : GenuineConflict rightToDocument seizureBan :=
  ⟨witness, ⟨right_applies, ban_applies, .issue, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by simp [rightToDocument, seizureBan, law, instruction]) id id⟩

end BihLaw.Findings.Bih1878CrossCheck
