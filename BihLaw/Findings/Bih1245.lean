import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1245: Oral decision of an education inspector in an urgent case in Kanton 10: written only if a party asks (Zakon o prosvjetnoj inspekciji čl. 29 st. 3–4) vs a written decision within eight days of the oral one (FBiH Zakon o upravnom postupku čl. 212)

Formalized in MH-964; the twin of BIH-1189. Cantonal law ("INS"): Narodne novine Hercegbosanske županije 9/14, 10/26 (the amendment left
čl. 29 as it was). Federal law ("ZUP"): Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial consolidation in `corpus/`.

* INS čl. 29 st. 3: 'U iznimno žurnim slučajevima, kad se radi o poduzimanju mjera radi osiguranja javnog reda, mira i sigurnosti ili
  radi otklanjanja neposredne opasnosti za život i zdravlje ljudi ili za imovinu, rješenje iz stavka (1) ovoga članka može se donijeti i
  usmeno. Usmeno se rješenje mora unijeti u zapisnik.'
* INS čl. 29 st. 4: 'Na zahtjev stranke usmeno će se rješenje izdati u pisanome obliku u roku od petnaest (15) dana od dana podnošenja
  zahtjeva. Taj se zahtjev može podnijeti u roku od 60 dana od dana donošenja usmenoga rješenja.'
* ZUP čl. 212: 'Kad je riječ o poduzimanju iznimno hitnih mjera u cilju osiguranja javnog mira i sigurnosti ili radi otklanjanja
  neposredne opasnosti po život i zdravlje ljudi ili imovine, nadležni organ … može donijeti rješenje i usmeno i narediti njegovo
  izvršenje bez odgađanja, s tim što je dužan donijeti pismeno rješenje najkasnije u roku od osam dana od dana donošenja usmenog
  rješenja.'

**Both govern.** The inspector is a cantonal administrative body deciding in an administrative matter (ZUP čl. 1 st. 1; INS čl. 4 st. 7),
and the two descriptions of the urgent case are the same. The measures INS lets be ordered orally are those of its čl. 29 st. 1, a
condition of the cantonal norm (`urgentMeasure`).

**The reading the result rests on** (`Reading`).
* `writtenOnlyOnRequest`: st. 4 says when an oral decision is put in writing: on a party's request, fifteen days after it. Without a request
  the inspector may leave it at the entry in the record. For it: st. 3 names what is owed at once, the entry in the record, and st. 4 ties
  the written form to the request and gives 60 days for it, which would have no use if a written decision were due on the eighth day
  anyway; INS čl. 25 st. 2 takes the decisions of čl. 29 out of the general duty to serve a decision within thirty days; and the ZUP
  itself has the two models side by side, written 'ako ona to traži' (čl. 211 st. 2) and written always (čl. 212). `conflict` is proved on
  this reading.
* `besidesZup`: st. 4 only gives the party a right to be handed the decision in writing, and says nothing on when the inspector must make
  it, so that ZUP čl. 212 applies beside it (INS čl. 4 st. 7). Then the inspector is allowed nothing the ZUP forbids
  (`no_collision_besidesZup`).
* `threeDays`: INS čl. 28 st. 4 has a decision whose urgent measures an appeal does not delay served 'u roku od tri (3) dana od dana
  zaključenja zapisnika'. If that covers oral decisions too, a written one is due by then without a request, and the inspector is allowed
  nothing the ZUP forbids unless the record is closed later than the fifth day (`no_collision_threeDays`, `collide_threeDays`). Not taken:
  čl. 28 st. 4 speaks of a decision that says in its text that the appeal does not delay it, čl. 25 st. 2 names 'članka 28. stavka (4) i
  članka 29.' as two cases, and čl. 29 st. 4 with its 15 and 60 days would again have no use.

The entry in the record is written, but it is not a written decision: ZUP čl. 212 asks for the decision itself, of the same content.

**Priority.** Two legal orders. INS čl. 4 st. 7 applies the ZUP only in what INS does not regulate otherwise, so INS does not give way. The
ZUP gives way only to a special *federal* law (čl. 2, written as `yields`), and cantonal rules of procedure must conform to it (čl. 1
st. 2). The three days of the federal Zakon o inspekcijama čl. 124 are stricter still; whether that law reaches the education inspection
is the open reading of BIH-1244, and it is not used.
-/

namespace BihLaw.Findings.Bih1245

/-- What INS čl. 29 st. 4 says about an oral decision nobody has asked to have in writing. -/
inductive Reading where
  | writtenOnlyOnRequest
  | besidesZup
  | threeDays
  deriving DecidableEq, Repr

/-- An oral decision of an education inspector; days are counted from the day it was made. -/
structure OralDecision where
  /-- An exceptionally urgent case: public peace and safety, or an immediate danger to life, health or property. -/
  urgentCase : Bool
  /-- It orders a measure of INS čl. 29 st. 1. -/
  urgentMeasure : Bool
  /-- The day a party asked for it in writing, if one did. -/
  requestedOn : Option Nat
  /-- The day the record of the inspection is closed (INS čl. 24 st. 1, 28 st. 4). -/
  recordClosedOn : Nat
  deriving Repr

/-- What the inspector does: the day the written decision is made, if it is. -/
structure Handling where
  writtenOn : Option Nat
  deriving Repr

/-- The written decision is made by day `n`. -/
def Handling.writtenBy (h : Handling) (n : Nat) : Prop := ∃ d, h.writtenOn = some d ∧ d ≤ n

/-- INS čl. 29 st. 4: after a request in time (60 days) the written decision is due fifteen days from it. -/
def meetsRequest (o : OralDecision) (h : Handling) : Prop :=
  ∀ r, o.requestedOn = some r → r ≤ 60 → h.writtenBy (r + 15)

/-- ZUP čl. 212: written by the eighth day after the oral decision. -/
def meetsZup (h : Handling) : Prop := h.writtenBy 8

def insSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Hercegbosanske županije 9/14, 10/26", article := "čl. 29 st. 3, 4" }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 212" }

/-- INS čl. 29 st. 3 and 4 (quoted above). Conditions: an oral decision in an urgent case, ordering a measure of st. 1. Allowed: any
conduct that puts the decision in writing within fifteen days of a request in time; on the second reading, only if it also meets the
ZUP; on the third, only if the decision is also written three days after the record is closed. -/
def onRequest (r : Reading) : Norm OralDecision Handling :=
  { source := insSource
    scope := fun o => o.urgentCase = true ∧ o.urgentMeasure = true
    deontic := .permission fun o h => meetsRequest o h ∧ (r = .besidesZup → meetsZup h) ∧
      (r = .threeDays → h.writtenBy (o.recordClosedOn + 3)) }

/-- ZUP čl. 212 (quoted above). Condition: an oral decision in an urgent case. Gives way to a special federal law (čl. 2). Compliant: the
written decision is made by the eighth day. -/
def withinEightDays : Norm OralDecision Handling :=
  { source := zupSource
    scope := fun o => o.urgentCase = true
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"
    deontic := .duty fun _ h => meetsZup h }

/-- No request: leaving the decision unwritten is allowed by INS and forbidden by the ZUP. -/
theorem collide_unrequested (o : OralDecision) (hu : o.urgentCase = true) (hm : o.urgentMeasure = true)
    (hr : o.requestedOn = none) : Collide (onRequest .writtenOnlyOnRequest) withinEightDays o := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hu, hm⟩, Norm.applies_of_no_exceptions rfl hu,
    { writtenOn := none }, ⟨?_, fun h => Reading.noConfusion h, fun h => Reading.noConfusion h⟩, ?_⟩
  · intro r h
    rw [hr] at h
    cases h
  · intro ⟨d, h, _⟩
    cases h

/-- A request on any day: writing on the fifteenth day after it is allowed by INS and late under the ZUP. -/
theorem collide_requested (o : OralDecision) (r : Nat) (hu : o.urgentCase = true) (hm : o.urgentMeasure = true)
    (hr : o.requestedOn = some r) : Collide (onRequest .writtenOnlyOnRequest) withinEightDays o := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hu, hm⟩, Norm.applies_of_no_exceptions rfl hu,
    { writtenOn := some (r + 15) }, ⟨?_, fun h => Reading.noConfusion h, fun h => Reading.noConfusion h⟩, ?_⟩
  · intro r' h _
    rw [hr] at h
    cases h
    exact ⟨r + 15, rfl, Nat.le_refl _⟩
  · intro ⟨d, h, hd⟩
    cases h
    omega

/-- An inspector orally forbids work in a classroom whose ceiling is coming down and enters it in the record; nobody asks for the
decision in writing. -/
def witness : OralDecision := { urgentCase := true, urgentMeasure := true, requestedOn := none, recordClosedOn := 0 }

/-- In the witness INS čl. 29 st. 4 lets the inspector leave the decision unwritten, because no party asked; ZUP čl. 212 obliges the
inspector to make a written decision by the eighth day. Two legal orders; INS does not give way, and the ZUP gives way only to a special
federal law. -/
theorem conflict : GenuineConflict (onRequest .writtenOnlyOnRequest) withinEightDays :=
  ⟨witness, collide_unrequested witness rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The other reading: ZUP čl. 212 applies beside st. 4, and INS allows nothing it forbids. -/
theorem no_collision_besidesZup (o : OralDecision) : ¬ Collide (onRequest .besidesZup) withinEightDays o :=
  fun ⟨_, _, _, ha, hn⟩ => hn (ha.2.1 rfl)

/-- The third reading: with the record closed by the fifth day the written decision is due by the eighth. -/
theorem no_collision_threeDays (o : OralDecision) (h5 : o.recordClosedOn ≤ 5) :
    ¬ Collide (onRequest .threeDays) withinEightDays o := by
  intro ⟨_, _, _, ha, hn⟩
  obtain ⟨d, h, hd⟩ := ha.2.2 rfl
  exact hn ⟨d, h, Nat.le_trans hd (by omega)⟩

/-- The third reading with a record closed later: the clash remains. -/
theorem collide_threeDays (o : OralDecision) (hu : o.urgentCase = true) (hm : o.urgentMeasure = true)
    (hr : o.requestedOn = none) (h6 : 6 ≤ o.recordClosedOn) : Collide (onRequest .threeDays) withinEightDays o := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hu, hm⟩, Norm.applies_of_no_exceptions rfl hu,
    { writtenOn := some (o.recordClosedOn + 3) },
    ⟨?_, fun h => Reading.noConfusion h, fun _ => ⟨_, rfl, Nat.le_refl _⟩⟩, ?_⟩
  · intro r h
    rw [hr] at h
    cases h
  · intro ⟨d, h, hd⟩
    cases h
    omega

/-- The inspector can honour both by writing the decision within eight days unasked: the clash is a permission against a duty. -/
theorem both_can_be_met (o : OralDecision) : ∃ h, meetsRequest o h ∧ meetsZup h :=
  ⟨{ writtenOn := some 0 }, fun _ _ _ => ⟨0, rfl, Nat.zero_le _⟩, 0, rfl, Nat.zero_le _⟩

end BihLaw.Findings.Bih1245
