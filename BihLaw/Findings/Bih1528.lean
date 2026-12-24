import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1528: the only union, or one named by all, bargains without a decision (K10 čl. 123, 125, 131) vs only with established representativeness (ZR čl. 4, 22)

Formalized in MH-1060. The conflict rests on an open term: whether 'drugim zakonom' in čl. 1 of the cantonal law reaches the federal
special law. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o reprezentativnosti sindikata
i udruženja poslodavaca (Službene novine Federacije BiH 103/21; "ZR").

* K10 čl. 123 st. 1: 'Ako kod poslodavca djeluje samo jedan sindikat, taj se sindikat smatra reprezentativnim i njegova se
  reprezentativnost ne utvrđuje.' St. 2: of several unions, 'svi sindikati mogu pisanim sporazumom utvrditi koji se sindikati smatraju
  reprezentativnim te se reprezentativnost tih sindikata ne utvrđuje'; st. 3: the agreement states the number of members. Čl. 125 st. 1–3:
  the same for a branch in the canton.
* K10 čl. 131 st. 1: the union 'kojoj je utvrđena reprezentativnost, odnosno koji se smatraju reprezentativnim sukladno ovom zakonu ima
  pravo: … kolektivno pregovarati i zaključivati kolektivne ugovore'.
* ZR čl. 22 st. 1: 'Sindikat … kojem je utvrđena reprezentativnost u skladu sa ovim zakonom ima pravo: … c) kolektivno pregovarati i
  zaključivati kolektivne ugovore'. Čl. 4 st. 1: unions 'čija reprezentativnost nije utvrđena u skladu sa ovim zakonom' have the rights
  'koje nisu, u skladu sa ovim zakonom, isključivo data reprezentativnim sindikatima'.
* ZR čl. 35: unions whose representativeness was established before 30. 12. 2021 keep it.

**The federal prohibition.** Čl. 4 st. 1 keeps back the rights given only to representative unions. The law lists rights of representative
unions in one place, čl. 22 st. 1, and gives one of them to every union by an express clause (representing members before the employer,
čl. 4 st. 2). Were collective bargaining not among the rights kept back, the reservation would have nothing to refer to. The FBiH Zakon o radu
says the same: 'Pojedinačni kolektivni ugovor zaključuje reprezentativni sindikat kod poslodavca i poslodavac' (čl. 138 st. 4).

**K10 čl. 171 st. 2, decided: the articles stand.** Čl. 122–136 'prestat će važiti donošenjem posebnog propisa'. ZR (in force 30. 12. 2021)
is older than K10 (adopted 29. 7. 2022, in force 21. 9. 2022).
* The words are in the future: an event after the cantonal law. An act adopted before it ends nothing 'donošenjem'.
* Čl. 175 obliges unions and associations to file requests 'iz čl. 129. i 130.' within six months of the entry into force. Had ZR counted,
  that duty would have had no object on its first day, and fifteen articles would never have applied.
A regulation adopted later is encoded as an exception (`ended`).

**Čl. 1 of ZR, decided: it does not yield.** As in MH-1001 (`BihLaw/Findings/Bih1320.lean`), a cantonal general labour law is no 'drugi zakon' for it:
ZR sets the conditions for the area of a canton itself (čl. 7 st. 2, 8, 14 st. 2, 15) and leaves the cantonal ministry only the decision (čl. 20
st. 7, 21 st. 2). If each cantonal labour law displaced them, they would have no use.

**Čl. 1 of K10, left open.** The law governs 'ako drugim zakonom … nije drukčije određeno'. MH-1001 decided that the federal *general* labour law is not
meant, and that the clause covers special laws. ZR is a special law on this very subject, so that decision does not carry over.
* For the cantonal rules standing beside ZR: čl. 171 st. 2 is the law's own rule on its relation to a special regulation on
  representativeness, and ends the articles only by a later one; on the other reading each place where they differ from ZR was without effect
  from the first day.
* Against: the words 'drugim zakonom' have no limit, and čl. 171 shows that the canton meant its rules to last only until a special
  regulation exists.
The text does not decide it, so it is an `OpenTerm`. Two legal orders: *posterior* and *specialis* do not order the norms.

Modelling choices.
* Situation: a union that is to conclude a collective agreement, with the employer or for its branch in the canton. Conduct: whether it
  concludes one as the representative union.
-/

namespace BihLaw.Findings.Bih1528

/-- A trade union at an employer, or in one branch, in Kanton 10. -/
structure Case where
  /-- 'djeluje samo jedan sindikat' (K10 čl. 123 st. 1, 125 st. 1) -/
  onlyUnion : Bool
  /-- A written agreement of all the unions names it as representative (K10 čl. 123 st. 2, 125 st. 2). -/
  namedByAllUnions : Bool
  /-- That agreement states the number of members of each union it names (st. 3). -/
  agreementStatesMembers : Bool
  /-- Its representativeness was established under ZR. -/
  establishedUnderZR : Bool
  /-- Its representativeness was established before 30. 12. 2021 (ZR čl. 35). -/
  establishedBefore : Bool
  /-- A special regulation on representativeness was adopted after the cantonal law (K10 čl. 171 st. 2). -/
  laterSpecialRegulation : Bool
  /-- A special law regulates the representativeness of the applicant otherwise (ZR čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- Whether the union concludes a collective agreement as the representative union. -/
inductive Conduct where
  | concludes
  | doesNot
  deriving Repr, DecidableEq

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def zrSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
    gazette := "Službene novine Federacije BiH 103/21", article }

/-- K10 čl. 1: the law governs 'ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno'. Held to be met when the federal
special law 103/21 is not such another law, so that the cantonal rules on representativeness apply beside it. -/
def notOtherwiseProvided : OpenTerm Case :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := k10Src "čl. 1"
    decidedBy := "the body applying the cantonal law (the cantonal ministry of labour, the employer), under court review"
    why := "the law does not say whether the special federal law on representativeness, older than it, is such another law" }

/-- K10 čl. 171 st. 2: 'Odredbe čl. 122. - 136. ovoga zakona prestat će važiti donošenjem posebnog propisa o reprezentativnosti
sindikata i udruge poslodavaca.' Read as a regulation adopted after the cantonal law (reasons in `BihLaw/Findings/Bih1528.lean`). -/
def ended : Exception Case := { source := k10Src "čl. 171 st. 2", holds := fun s => s.laterSpecialRegulation = true }

/-- ZR čl. 1: 'ako drugim zakonom nije drugačije određeno', read as a special law, not as a cantonal general labour law. -/
def specialLaw : Exception Case := { source := zrSrc "čl. 1", holds := fun s => s.specialLaw = true }

/-- ZR čl. 35: 'Sindikati i udruženja poslodavaca kojima je do dana stupanja na snagu ovog zakona utvrđena reprezentativnost, zadržavaju
svoju reprezentativnost.' -/
def keptFromBefore : Exception Case := { source := zrSrc "čl. 35", holds := fun s => s.establishedBefore = true }

/-- K10 čl. 131 st. 1 tač. b with čl. 123 st. 1–3 and 125 st. 1–3 (quoted above).

Conditions encoded: the only union, or one named in a written agreement of all that states the members; čl. 1 (open term). Exception:
čl. 171 st. 2. -/
def cantonalRight : Norm Case Conduct :=
  { source := k10Src "čl. 131 st. 1"
    enacted := 20220921
    scope := fun s => (s.onlyUnion = true ∨ (s.namedByAllUnions = true ∧ s.agreementStatesMembers = true)) ∧
      notOtherwiseProvided.Holds s
    exceptions := [ended]
    deontic := .permission fun _ _ => True }

/-- ZR čl. 22 st. 1 tač. c with čl. 4 st. 1 (quoted above).

Condition encoded: representativeness not established under ZR. Exceptions: čl. 1 and 35. -/
def federalReserved : Norm Case Conduct :=
  { source := zrSrc "čl. 22 st. 1"
    enacted := 20211230
    scope := fun s => s.establishedUnderZR = false
    exceptions := [specialLaw, keptFromBefore]
    deontic := .duty fun _ c => c = .doesNot }

/-- The only union at an employer in Tomislavgrad; it never asked for a decision. -/
def witness : Case :=
  { onlyUnion := true, namedByAllUnions := false, agreementStatesMembers := false, establishedUnderZR := false,
    establishedBefore := false, laterSpecialRegulation := false, specialLaw := false }

theorem collision (h : Determined [notOtherwiseProvided] witness) : Collide cantonalRight federalReserved witness := by
  refine ⟨⟨⟨Or.inl rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨rfl, ?_⟩, .concludes, trivial, ?_⟩
  · simp [cantonalRight, ended, witness]
  · simp [federalReserved, specialLaw, keptFromBefore, witness]
  · intro h'; cases h'

/-- One union works at an employer in Tomislavgrad. It has never asked for a decision on its representativeness and concludes a collective
agreement with the employer. **If** the federal special law is no 'drugi zakon' in čl. 1 of the cantonal law, the cantonal law gives it that
right without a decision, and the federal law reserves the right to a union whose representativeness has been established. -/
theorem conflict (h : Determined [notOtherwiseProvided] witness) : GenuineConflict cantonalRight federalReserved :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: once a decision under ZR establishes its representativeness, the union may conclude the agreement under both laws. -/
theorem no_collision_if_established (s : Case) (h : s.establishedUnderZR = true) : ¬ Collide cantonalRight federalReserved s := by
  intro hc
  have h' : s.establishedUnderZR = false := hc.2.1.1
  rw [h] at h'; cases h'

/-- Control, the other reading of K10 čl. 1: where the federal law is 'drugi zakon', the cantonal rule gives way and nothing collides. -/
theorem compatible_if_other_law (s : Case) (h : ¬ notOtherwiseProvided.Holds s) : ¬ Collide cantonalRight federalReserved s :=
  fun hc => h hc.1.1.2

/-- Control, the reading of K10 čl. 171 st. 2 not taken: after a special regulation that counts, nothing collides. -/
theorem no_collision_once_ended (s : Case) (h : s.laterSpecialRegulation = true) : ¬ Collide cantonalRight federalReserved s :=
  not_collide_of_defeated_left ⟨ended, by simp [cantonalRight], h⟩

end BihLaw.Findings.Bih1528
