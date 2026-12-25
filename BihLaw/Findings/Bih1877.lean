import BihLaw.Defeasible

/-!
# BIH-1877: passport for a child born out of wedlock when one parent refuses consent: consent required, exceptions listed (state Zakon o putnim ispravama čl. 18 st. 2, 3) vs decided on the social service's opinion on issuing it without consent (instruction 55/09 čl. 5, 6)

Formalized in MH-1382. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13) and Uputstvo o načinu utvrđivanja ispunjavanja uvjeta za
izdavanje putne isprave iz člana 18. stav (3) Zakona o putnim ispravama BiH (Službeni glasnik BiH 55/09, 12/14; in force 22. 7. 2009).

* ZPI čl. 18 st. 2: 'Za maloljetna … lica zahtjev za izdavanje putnih isprava podnosi jedan od roditelja uz saglasnost drugog roditelja, odnosno drugi
  zakonski zastupnik.'
* St. 3: 'Izuzetno od odredbi iz prethodnog stava putna isprava će se izdati u slijedećim slučajevima: a) ako se jedan od roditelja vodi kao nestala osoba,
  b) ako je jedan od roditelja nepoznatog prebivališta ili boravišta, i c) ako je jedan od roditelja nedostupan organu … d) ako je jednom od roditelja,
  odlukom suda, dodijeljeno starateljstvo nad djetetom, osim u slučaju …'
* St. 4: the authorities establish the conditions of st. 3 'u skladu sa podzakonskim aktom'.
* Instruction čl. 5: 'Ukoliko je maloljetna osoba … rođena u vanbračnoj zajednici, a drugi roditelj odbija dati saglasnost …, nadležni organ će od nadležne
  Službe socijalne zaštite … zatražiti pismeno mišljenje o opravdanosti izdavanja putne isprave bez saglasnosti drugog roditelja.'
* Čl. 6: 'Nadležni organ će poslije dobijanja pismenog mišljenja …, u slučajevima predviđenim u članu 4. i 5. ovog uputstva, rješenjem odlučiti o zahtjevu …'

**The readings.**
* Čl. 5 and 6 let the authority grant the application. The opinion is about whether issuing *without consent* is justified; if the authority had to
  refuse in any case, there would be nothing to ask. Were they read as leaving only a refusal, nothing would collide (`apart_if_only_refusal`).
* A refusal is not among the exceptions of ZPI čl. 18 st. 3: a parent who refuses has been found and has answered. St. 4 empowers the ministry to say how
  the conditions of st. 3 are established, not to add one.
* The four points are encoded as exceptions. Point d) is taken as met by **any** court decision awarding custody to one parent, whichever way its badly
  worded 'osim' clause is read, so the proof does not depend on that clause.

**Family law** (FBiH Porodični zakon 35/05, 41/05, 31/14, 32/19) does not give the decision to the authority: a dispute between parents on parental care goes
to the court (čl. 141 st. 3; for the parent the child does not live with, čl. 142 st. 4). Čl. 142 st. 1 lets the parent the child lives with decide without
the other's consent when the other is prevented, of unknown residence, does not pay maintenance or cannot be reached; a mere refusal is not named. To keep
the result independent of whether that rule reaches ZPI čl. 18 st. 2, the situation records it (`familyLawDispenses`) and the witness is outside it. The
family law of Republika Srpska is not in the corpus and was not compared.

Ranks differ, so neither *specialis* nor *posterior* reaches the pair; the law prevails and the instruction is unlawful where it goes further.
-/

namespace BihLaw.Findings.Bih1877

open BihLaw

/-- One parent's application for a passport for a minor. -/
structure Application where
  bornInCohabitation : Bool
  /-- the other parent consents -/
  otherConsents : Bool
  /-- the other parent, asked, refuses ('odbija dati saglasnost') -/
  otherRefuses : Bool
  otherMissing : Bool
  otherResidenceUnknown : Bool
  otherUnreachable : Bool
  /-- a court has awarded custody to one parent -/
  courtAwardedCustody : Bool
  /-- the social service has given its written opinion, in favour of issuing without consent -/
  favourableOpinion : Bool
  /-- FBiH family law čl. 142 st. 1 lets the parent the child lives with decide alone -/
  familyLawDispenses : Bool
  deriving DecidableEq, Repr

/-- What the authority does. -/
inductive Decision where
  | issue
  | refuse
  deriving DecidableEq, Repr

def zpi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

def pointA : Exception Application := { source := zpi "čl. 18 st. 3 tač. a", holds := fun a => a.otherMissing = true }
def pointB : Exception Application := { source := zpi "čl. 18 st. 3 tač. b", holds := fun a => a.otherResidenceUnknown = true }
def pointC : Exception Application := { source := zpi "čl. 18 st. 3 tač. c", holds := fun a => a.otherUnreachable = true }
def pointD : Exception Application := { source := zpi "čl. 18 st. 3 tač. d", holds := fun a => a.courtAwardedCustody = true }

/-- ZPI čl. 18 st. 2 with st. 3 (quoted above). Condition: a parent applies for a minor (every situation); the points of st. 3 are the exceptions.
Compliant: the passport is issued only with the other parent's consent. -/
def consentRequired : Norm Application Decision :=
  { source := zpi "čl. 18 st. 2, 3"
    enacted := 19971231
    scope := fun _ => True
    exceptions := [pointA, pointB, pointC, pointD]
    deontic := .duty fun a d => d = .issue → a.otherConsents = true }

/-- Instruction čl. 5 and 6 (quoted above). Conditions: the child was born in cohabitation without marriage; the other parent refuses; the opinion has
been obtained (here: a favourable one). Allowed: either decision. -/
def decidesOnOpinion : Norm Application Decision :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Uputstvo o načinu utvrđivanja ispunjavanja uvjeta za izdavanje putne isprave iz člana 18. stav (3) Zakona o putnim ispravama BiH",
        gazette := "Službeni glasnik BiH 55/09, 12/14", article := "čl. 5, 6" }
    enacted := 20090722
    scope := fun a => a.bornInCohabitation = true ∧ a.otherRefuses = true ∧ a.favourableOpinion = true
    deontic := .permission fun _ _ => True }

/-- The parents never married; the father lives at a known address, pays maintenance, was asked and refused; no court has decided on custody. -/
def witness : Application :=
  { bornInCohabitation := true, otherConsents := false, otherRefuses := true, otherMissing := false, otherResidenceUnknown := false,
    otherUnreachable := false, courtAwardedCustody := false, favourableOpinion := true, familyLawDispenses := false }

theorem conflict_at_witness : GenuineConflictAt decidesOnOpinion consentRequired witness :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      ⟨trivial, by simp [consentRequired, pointA, pointB, pointC, pointD, witness]⟩,
      .issue, trivial, by simp [witness]⟩,
    unsettled_of_rank_ne (by simp [decidesOnOpinion, consentRequired, zpi]) (fun h => h) (fun h => h)⟩

/-- The witness in words: a mother applies for a passport for her child, born while she lived with the father without marriage. The father, who can be
reached and pays maintenance, refuses. The social service finds that issuing the passport without his consent is justified. The instruction lets the
authority issue it; the law requires his consent, and none of its exceptions is met. -/
theorem conflict : GenuineConflict decidesOnOpinion consentRequired := ⟨witness, conflict_at_witness⟩

/-- The witness lies outside the cases in which FBiH family law čl. 142 st. 1 needs no consent. -/
theorem conflict_outside_family_law_rule :
    ∃ a, a.familyLawDispenses = false ∧ GenuineConflictAt decidesOnOpinion consentRequired a :=
  ⟨witness, rfl, conflict_at_witness⟩

/-- Control: in each case of ZPI čl. 18 st. 3 nothing collides. -/
theorem apart_in_listed_cases (a : Application)
    (h : a.otherMissing = true ∨ a.otherResidenceUnknown = true ∨ a.otherUnreachable = true ∨ a.courtAwardedCustody = true) :
    ¬ Collide decidesOnOpinion consentRequired a := by
  apply not_collide_of_defeated_right
  rcases h with h | h | h | h
  · exact ⟨pointA, by simp [consentRequired], h⟩
  · exact ⟨pointB, by simp [consentRequired], h⟩
  · exact ⟨pointC, by simp [consentRequired], h⟩
  · exact ⟨pointD, by simp [consentRequired], h⟩

/-- The reading **not** taken: čl. 6 only has the authority refuse by a formal decision. -/
def onlyRefusal : Norm Application Decision := { decidesOnOpinion with deontic := .permission fun _ d => d = .refuse }

theorem apart_if_only_refusal (a : Application) : ¬ Collide onlyRefusal consentRequired a := by
  rintro ⟨_, _, c, hc, hn⟩
  exact hn fun h => by cases hc.symm.trans h

end BihLaw.Findings.Bih1877
