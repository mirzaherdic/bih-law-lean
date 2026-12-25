import BihLaw.Defeasible

/-!
# BIH-1878: a new travel document after a seizure: a right on the law's own conditions (state Zakon o putnim ispravama čl. 3 st. 1, 21, 25a st. 2) vs any seizure bans a new document (instruction 55/09 čl. 4 st. 5)

Formalized in MH-1382. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13) and Uputstvo o načinu oduzimanja i poništavanja putnih
isprava (Službeni glasnik BiH 55/09, 103/13; in force 22. 7. 2009).

* ZPI čl. 3 st. 1: 'Državljanin Bosne i Hercegovine … ima pravo na putnu ispravu pod uslovima propisanim ovim zakonom.' Čl. 4 st. 2: 'Državljanin BiH može
  imati samo jednu putnu ispravu iste vrste.'
* Čl. 21: the application 'odbiće se … u slijedećim slučajevima': documents of čl. 19 missing (st. 1 t. 1), criminal procedure (t. 2), an enforceable debt,
  at a court's request (t. 3); it 'može se odbiti' on suspicion of offences on drugs, customs or foreign trade (st. 2). An earlier seizure is not named.
* Čl. 23 st. 1: grounds of seizure: a) false information, 'b) ako drugom licu dozvoli korišćenje svoje putne isprave', c) end of citizenship, d) the grounds
  of čl. 21 st. 1 t. 2, 3 and st. 2.
* Čl. 25a st. 2: for the misdemeanours of its st. 1, 'zaštitna mjera zabrane izdavanja putne isprave do dvije godine'. Lending one's passport is a misdemeanour
  of čl. 25b, for which no such measure is provided. Čl. 25 st. 1 tač. a: the ministry prescribes 'način oduzimanja i poništavanja'.
* Instruction čl. 4 st. 5: 'Oduzimanje putne isprave predstavlja zabranu za izdavanje nove putne isprave istoj osobi.'

**The readings.**
* The conditions are those 'propisanim ovim zakonom', so a bylaw cannot add one. Čl. 22 ('ili iz drugih razloga') gives an appeal to whoever is refused for
  another reason; it does not say which reasons are lawful.
* The law knows a ban after a seizure, and orders it where it wants it: čl. 25a st. 2, and čl. 24a st. 2, which expired on 30 June 2008 (čl. 33a).
* Čl. 4 st. 2 (one document of a kind) can explain the ban while the seized document is still valid. The permission is therefore encoded only for a person
  who holds no valid one, and the witness's old passport has expired.
* Čl. 4 st. 5 has no end and no ground. Read as lasting only as long as the reason for the seizure (as čl. 5 st. 2 has a *temporarily* seized
  document returned), it would not reach the witness (`apart_if_ban_ends_with_reason`). The words do not say so.

Ranks differ, so neither *specialis* nor *posterior* reaches the pair.
-/

namespace BihLaw.Findings.Bih1878

open BihLaw

/-- The ground of an earlier seizure, ZPI čl. 23 st. 1. -/
inductive Ground where
  | falseInformation
  | lentToAnother
  | citizenshipEnded
  | groundOfRefusal
  deriving DecidableEq, Repr

/-- An application for a travel document. -/
structure Application where
  citizen : Bool
  /-- the form is in order and the documents of čl. 19 are enclosed (čl. 21 st. 1 t. 1) -/
  documentsComplete : Bool
  /-- a valid document of the same kind exists in the applicant's name, also one held by an authority (čl. 4 st. 2) -/
  hasValidOne : Bool
  /-- a ground of čl. 21 st. 1 t. 2 or 3 or st. 2 exists -/
  refusalGround : Bool
  /-- a protective measure of čl. 25a st. 2 is running -/
  protectiveBan : Bool
  /-- an earlier document was seized, and why -/
  seized : Option Ground
  /-- the reason for that seizure still exists -/
  reasonPersists : Bool
  deriving DecidableEq, Repr

inductive Decision where
  | issue
  | refuse
  deriving DecidableEq, Repr

def zpi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

/-- Čl. 21 st. 1 t. 2, 3 and st. 2 (st. 2 only allows a refusal; it is taken out of the right as well, against the finding). -/
def grounds : Exception Application := { source := zpi "čl. 21 st. 1 t. 2, 3, st. 2", holds := fun a => a.refusalGround = true }

/-- Čl. 25a st. 2. -/
def measure : Exception Application := { source := zpi "čl. 25a st. 2", holds := fun a => a.protectiveBan = true }

/-- ZPI čl. 3 st. 1 with čl. 4 st. 2, 19 and 21 (quoted above). Conditions: a citizen; a complete application; no valid document of the kind. The grounds of
refusal and the protective measure are exceptions. Allowed: the document is issued. -/
def right : Norm Application Decision :=
  { source := zpi "čl. 3 st. 1"
    enacted := 19971231
    scope := fun a => a.citizen = true ∧ a.documentsComplete = true ∧ a.hasValidOne = false
    exceptions := [grounds, measure]
    deontic := .permission fun _ d => d = .issue }

/-- Instruction čl. 4 st. 5 (quoted above). Condition: a document of the same person was seized, on any ground. Compliant: no new one is issued. -/
def ban : Norm Application Decision :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Uputstvo o načinu oduzimanja i poništavanja putnih isprava",
        gazette := "Službeni glasnik BiH 55/09, 103/13", article := "čl. 4 st. 5" }
    enacted := 20090722
    scope := fun a => a.seized.isSome = true
    deontic := .duty fun _ d => d ≠ .issue }

def witness : Application :=
  { citizen := true, documentsComplete := true, hasValidOne := false, refusalGround := false, protectiveBan := false,
    seized := some .lentToAnother, reasonPersists := false }

/-- Every application the law's right covers collides once an earlier document was seized. -/
theorem collide (a : Application) (hr : right.applies a) (hs : a.seized.isSome = true) : Collide right ban a :=
  ⟨hr, Norm.applies_of_no_exceptions rfl hs, .issue, rfl, fun h => h rfl⟩

/-- The witness in words: a citizen once let another person use their passport, and it was seized (čl. 23 st. 1 tač. b). Its period of validity has since
run out. They file a complete application for a new passport; no ground of čl. 21 exists, and no court has imposed a ban. The law gives them the right to
the passport; the instruction forbids issuing it, without end. -/
theorem conflict : GenuineConflict right ban :=
  ⟨witness, collide witness ⟨⟨rfl, rfl, rfl⟩, by simp [right, grounds, measure, witness]⟩ rfl,
    unsettled_of_rank_ne (by simp [right, ban, zpi]) (fun h => h) (fun h => h)⟩

/-- Control: where the law itself refuses or bans the document, nothing collides. -/
theorem apart_where_law_refuses (a : Application) (h : a.refusalGround = true ∨ a.protectiveBan = true) : ¬ Collide right ban a := by
  apply not_collide_of_defeated_left
  rcases h with h | h
  · exact ⟨grounds, by simp [right], h⟩
  · exact ⟨measure, by simp [right], h⟩

/-- Control: a person who is no longer a citizen has no right under čl. 3 st. 1. -/
theorem apart_without_citizenship (a : Application) (h : a.citizen = false) : ¬ Collide right ban a :=
  fun ⟨hr, _, _⟩ => Bool.noConfusion (h.symm.trans hr.1.1)

/-- The reading **not** taken: the ban lasts only while the reason for the seizure does. -/
def banWhileReasonLasts : Norm Application Decision :=
  { ban with scope := fun a => a.seized.isSome = true ∧ a.reasonPersists = true }

theorem apart_if_ban_ends_with_reason (a : Application) (h : a.reasonPersists = false) : ¬ Collide right banWhileReasonLasts a :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2)

end BihLaw.Findings.Bih1878
