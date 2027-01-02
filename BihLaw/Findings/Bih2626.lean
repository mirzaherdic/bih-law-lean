import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2626: survivor who stays in the Federation without residence there: the body of the stay decides on the status with the Commission's opinion (Law čl. 38, 41 st. 1) vs only the body of the residence starts the Commission's procedure (rulebook 5/24 čl. 4 st. 2)

Formalized in MH-3071.

Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 60/23; "the Law"):
* čl. 38: 'O pravima i statusu iz člana 10. ovog zakona rješava u prvom stepenu nadležni općinski organ, prema mjestu prebivališta ili boravišta podnosioca zahtjeva …'
* čl. 41 st. 1: 'Osim dokaza iz člana 40. st. (1), (2) i (3), status posebne kategorije civilnih žrtava rata … utvrđuje se i na osnovu stručnog mišljenja Komisije …'
* čl. 12 st. 1: the rights belong to citizens of BiH 'sa prebivalištem na području Federacije'; st. 2: they may apply after six months of residence.
* čl. 12 st. 4: 'Strani državljani, koji su tjelesno oštećenje zadobili … kao civilna žrtva rata, ostvaruju prava utvrđena ovim zakonom, ako po istom osnovu ne ostvaruju prava od države čiji su državljani ili države na
  čijem teritoriju imaju prebivalište.'
* čl. 12 st. 7: 'O ostvarivanju prava iz stava (4) ovog člana, rješava nadležni općinski organ prema mjestu posljednjeg prebivališta stranog državljanina u Federaciji.'

Pravilnik o radu Komisije za davanje stručnog mišljenja … (Službene novine Federacije BiH 5/24; "the rulebook"):
* čl. 4 st. 2: 'Postupak donošenja stručnog mišljenja pokreće centar za socijalni rad ili općinska služba socijalne zaštite na čijem području podnosilac zahtjeva ima prebivalište (u daljem tekstu: nadležni općinski organ).'
* čl. 5 st. 2 with st. 1 b): the registration of residence ('prijavu mjesta prebivališta') is in every minimum file.

Zakon o strancima (state law, Službeni glasnik BiH 88/15, 34/21, 63/23) čl. 102 st. 1, 2: a foreigner with permanent stay registers a 'prebivalište', one with temporary stay a 'boravište'. So a foreigner on temporary stay has no
residence in the rulebook's word.

Readings the proof rests on, each with the other one as a control.
* Čl. 4 st. 2 says who starts the procedure in every case, so no other body does. It may instead speak only of applicants who have a residence and leave the others to čl. 38 (`no_collision_if_only_residents`). Against that
  stands čl. 5 st. 2, which asks everyone for the registration of residence.
* Čl. 41 st. 1 has the status established with the opinion, not without it (`no_collision_if_opinion_optional`).

Not claimed: an applicant with residence elsewhere in the Federation. There the body of the residence can start the procedure while the body of the stay decides (`no_collision_with_residence`). Point 8 of the instruction 6/24 has the
deciding body send the case itself, but 'u skladu sa odredbama Pravilnika', so it takes over the rulebook's rule and gives no second duty.

Modelling choices: municipalities of the Federation are numbered; the situation is a request by a survivor (special category) filed with the body of one of them. The witness is chosen so that čl. 38 (stay) and čl. 12 st. 7 (last
residence) name the same body.
-/

namespace BihLaw.Findings.Bih2626

open BihLaw

/-- A request for the status of the special category, filed with the body of the municipality `filedAt`. -/
structure Request where
  filedAt : Nat
  citizen : Bool
  /-- municipality of the Federation where the applicant has residence, if any -/
  residence : Option Nat
  /-- for six months at least (čl. 12 st. 2) -/
  sixMonths : Bool
  /-- municipality of the Federation where the applicant stays, if any -/
  stay : Option Nat
  /-- municipality of the last residence in the Federation, if any (čl. 12 st. 7) -/
  lastResidence : Option Nat
  /-- bodily damage suffered as a civilian victim of the war (čl. 12 st. 4) -/
  bodilyDamage : Bool
  /-- rights on the same ground from another state (čl. 12 st. 4) -/
  rightsFromOtherState : Bool
  deriving DecidableEq, Repr

structure Handling where
  /-- the body the request was filed with decides on it -/
  decided : Bool
  /-- municipality whose body started the Commission's procedure, if it was started -/
  startedBy : Option Nat
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o radu Komisije za davanje stručnog mišljenja radi utvrđivanja statusa posebne kategorije civilnih žrtava rata",
    gazette := "Službene novine Federacije BiH 5/24", article }

/-- Who may ask (čl. 12 st. 1, 2, 4, 7): a citizen with six months' residence in the Federation, or a foreign citizen with bodily damage and no such rights elsewhere, at the body of the last residence. -/
def Admitted (r : Request) : Prop :=
  (r.citizen = true ∧ r.residence.isSome = true ∧ r.sixMonths = true) ∨
  (r.citizen = false ∧ r.bodilyDamage = true ∧ r.rightsFromOtherState = false ∧ r.lastResidence = some r.filedAt)

/-- The Law, čl. 38 with čl. 12 and čl. 41 st. 1 (quoted above).

Conditions: an applicant čl. 12 admits; the request is at the body of the residence or the stay. Compliant: that body decides, with the Commission's opinion, so the Commission's procedure was started. -/
def law : Norm Request Handling :=
  { source := lawSource "čl. 38"
    enacted := 20230817
    scope := fun r => Admitted r ∧ (r.residence = some r.filedAt ∨ r.stay = some r.filedAt)
    deontic := .duty fun _ c => c.decided = true ∧ c.startedBy.isSome = true }

/-- The rulebook, čl. 4 st. 2 (quoted above).

Conditions: a request for the special category (the situation type). Compliant: if the procedure is started, the body of the applicant's residence starts it. -/
def rulebook : Norm Request Handling :=
  { source := rulebookSource "čl. 4 st. 2"
    enacted := 20240127
    scope := fun _ => True
    deontic := .duty fun r c => ∀ m, c.startedBy = some m → r.residence = some m }

theorem collide_without_residence (r : Request) (h : law.scope r) (hr : r.residence = none) : Collide law rulebook r := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨⟨_, hs⟩, hb⟩
  obtain ⟨m, hm⟩ := Option.isSome_iff_exists.1 hs
  exact Option.noConfusion (hr.symm.trans (hb m hm))

def witness : Request :=
  { filedAt := 1, citizen := false, residence := none, sixMonths := false, stay := some 1, lastResidence := some 1,
    bodilyDamage := true, rightsFromOtherState := false }

/-- A survivor with bodily damage lived in Zenica during the war, is now a foreign citizen without rights on that ground elsewhere, and has temporary stay in Zenica, so a 'boravište' and no residence. The body in Zenica is competent by the stay (čl. 38) and by
the last residence (čl. 12 st. 7), and needs the Commission's opinion; by the rulebook only the body of the residence starts that procedure, and there is none. A bylaw against its law: no reconciling rule decides. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨witness, collide_without_residence witness ⟨Or.inr ⟨rfl, rfl, rfl, rfl⟩, Or.inr rfl⟩ rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With a residence in the Federation both can be met, also when the body of the stay decides: the body of the residence starts the procedure. -/
theorem no_collision_with_residence (r : Request) (m : Nat) (hr : r.residence = some m) : ¬ Collide law rulebook r :=
  fun h => h.2.2 { decided := true, startedBy := some m } ⟨⟨rfl, rfl⟩, fun _ hn => hr.trans hn⟩

/-- Control, the other reading of čl. 4 st. 2: it picks the body among applicants with a residence and is silent on the others, for whom čl. 38 decides. -/
def rulebookOnlyResidents : Norm Request Handling := { rulebook with scope := fun r => r.residence.isSome = true }

theorem no_collision_if_only_residents (r : Request) : ¬ Collide law rulebookOnlyResidents r := by
  intro h
  obtain ⟨m, hm⟩ := Option.isSome_iff_exists.1 h.2.1.1
  exact h.2.2 { decided := true, startedBy := some m } ⟨⟨rfl, rfl⟩, fun _ hn => hm.trans hn⟩

/-- Control, the other reading of čl. 41 st. 1: the opinion is one more means of proof, and the body may decide without it. -/
def lawOpinionOptional : Norm Request Handling := { law with deontic := .duty fun _ c => c.decided = true }

theorem no_collision_if_opinion_optional (r : Request) : ¬ Collide lawOpinionOptional rulebook r :=
  fun h => h.2.2 { decided := true, startedBy := none } ⟨rfl, fun _ hn => Option.noConfusion hn⟩

end BihLaw.Findings.Bih2626
