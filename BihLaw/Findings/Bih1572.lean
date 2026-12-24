import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1572 (rejected): acting director of the legal aid institute of Zapadnohercegovački kanton, without a time limit (Zakon o Županijskom zavodu za pravnu pomoć čl. 10 st. 4), and the FBiH appointments law (čl. 3, 4, 6)

Examined in MH-1085, by the reading of BIH-1400. "ZPP" is the law on the institute, "ZDS" the canton's civil service law, "ZMVI" the
FBiH appointments law.

* ZPP čl. 10 st. 4: 'Do postavljenja ravnatelja, Vlada može imenovati vršitelja dužnosti ravnatelja, koji će obavljati funkciju
  ravnatelja.' Čl. 2: 'Zavod je samostalna županijska upravna organizacija.' Čl. 15: its expert associates are employed under the ZDS.
* ZMVI čl. 6 st. 1: 'da se nijedno konačno imenovanje u regulirane organe ne izvrši ukoliko nisu primijenjene odredbe ovog zakona';
  čl. 4 with čl. 3 st. 2 excepts appointments 'na najviše tri mjeseca koja se ne mogu ponoviti'.
* ZMVI čl. 2 st. 1 tač. 1.5: a 'regulirani organ' (i) is one in which the authorities have a legal interest, '(ii) nije obuhvaćen Zakonom
  o državnoj službi niti je izričito izuzet navedenim zakonima i' (iii) one to which they have the lawful right to appoint.
* ZDS čl. 1 st. 1: it regulates the civil servants 'u tijelima državne uprave' in the canton. Čl. 6 st. 1 a) lists the head of a
  'samostalna upravna organizacija' among the posts. Čl. 5 st. 1: 'ravnatelj Županijskog zavoda za pravnu pomoć i branitelji Županijskog
  zavoda za pravnu pomoć nisu državni službenici'; čl. 16a st. 2 takes the same director out of the rule on heads.

**Why nothing collides.** The federal law binds appointments to a 'regulirani organ', and point (ii) excludes the institute on either
reading. Read of the *body* (as decided for BIH-1400), the institute is an administrative organisation whose staff the ZDS covers. Read of
the *post*, the ZDS does not cover the director, but it exempts the director expressly, by name, and point (ii) leaves out the exempted
as well as the covered. So the federal law does not reach the appointment (`not_genuine`), whether or not an acting appointment is a
'konačno imenovanje' and whether or not the federal law applies in the canton at all (BIH-1570). Since 20/13 ZPP čl. 10 st. 2 refers to
the canton's own appointments law, not to the federal one, so no reference brings the three months in either.

**The other reading.** If point (ii) meant only the FBiH Zakon o državnoj službi, and that law were held not to reach cantonal bodies any
more, the institute would be regulated and the pair a genuine conflict (`conflict_if_regulated`). BIH-1400 did not take that reading: the
point speaks of several laws ('navedenim zakonima') and the cantonal civil service laws stand where the federal one stood.

The canton's own appointments law has no point (ii) since 17/20 and its čl. 4 leaves in the appointments the ZDS exempts, so it does
reach the director. That pair, inside one legal order, is a separate candidate.
-/

namespace BihLaw.Findings.Bih1572

open BihLaw

def zppSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o Županijskom zavodu za pravnu pomoć",
    gazette := "Narodne novine Županije Zapadnohercegovačke 5/08, 4/09, 20/13, 10/17, 26/24",
    article := "čl. 10 st. 4" }

def zmviSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- What a civil service law says of a body or a post. -/
inductive Status where
  | covered
  | exempted
  | notMentioned
  deriving DecidableEq, Repr

/-- The post to be filled. -/
inductive Office where
  /-- the director of the institute -/
  | instituteDirector
  /-- another post, with what the civil service law says of its body and of the post itself -/
  | other (body post : Status)
  deriving DecidableEq, Repr

/-- Whether point (ii) is read of the body or of the post. -/
inductive Reading where
  | body
  | post
  deriving DecidableEq, Repr

/-- The institute is covered as a body (ZPP čl. 2, 15; ZDS čl. 1, 6); its director is expressly exempted (ZDS čl. 5 st. 1, 16a st. 2). -/
def Office.status : Reading → Office → Status
  | .body, .instituteDirector => .covered
  | .post, .instituteDirector => .exempted
  | .body, .other b _ => b
  | .post, .other _ p => p

structure Case where
  office : Office
  /-- tač. 1.5 (i) -/
  legalInterest : Bool
  /-- tač. 1.5 (iii) -/
  rightToAppoint : Bool
  /-- no director has been appointed yet (ZPP čl. 10 st. 4) -/
  vacant : Bool

structure Appointment where
  /-- by the open procedure of the ZMVI -/
  openProcedure : Bool
  months : Nat
  repeated : Bool

/-- ZPP čl. 10 st. 4 (quoted above). Conditions: the director of the institute, not yet appointed. Allowed: an acting director, with no
procedure and no length named. -/
def actingDirector : Norm Case Appointment :=
  { source := zppSource
    enacted := 20080408
    scope := fun k => k.office = .instituteDirector ∧ k.rightToAppoint = true ∧ k.vacant = true
    deontic := .permission fun _ _ => True }

/-- What the ZMVI asks: the open procedure, unless at most three months and not repeated (čl. 3 st. 1, 2, čl. 4, 6 st. 1). -/
def openUnlessShort (a : Appointment) : Prop :=
  a.openProcedure = true ∨ (a.months ≤ 3 ∧ a.repeated = false)

/-- 'Regulirani organ', tač. 1.5: (i), (ii) and (iii) together. -/
def regulated (r : Reading) (k : Case) : Prop :=
  k.legalInterest = true ∧ k.office.status r = .notMentioned ∧ k.rightToAppoint = true

/-- ZMVI čl. 3, 4, 6 st. 1 (quoted above). Condition: an appointment to a regulated body. An acting appointment is counted as an
appointment under the law, the reading most favourable to the candidate. -/
def openProcedure (r : Reading) : Norm Case Appointment :=
  { source := zmviSource "čl. 6 st. 1", enacted := 20030226, scope := regulated r,
    deontic := .duty fun _ a => openUnlessShort a }

/-- On neither reading do the two norms share a situation. -/
theorem no_shared_case (r : Reading) (k : Case) : ¬ (actingDirector.scope k ∧ (openProcedure r).scope k) := by
  intro ⟨⟨ho, _⟩, _, hs, _⟩
  rw [ho] at hs
  cases r <;> exact Status.noConfusion hs

theorem not_genuine : ∀ r, ¬ GenuineConflict actingDirector (openProcedure r) :=
  fun r ⟨k, h⟩ => no_shared_case r k ⟨h.1.1.1, h.1.2.1.1⟩

/-- The reading not taken: point (ii) excludes nothing here, so the institute is a regulated body. -/
def openProcedureIfRegulated : Norm Case Appointment :=
  { source := zmviSource "čl. 6 st. 1", enacted := 20030226,
    scope := fun k => k.legalInterest = true ∧ k.rightToAppoint = true,
    deontic := .duty fun _ a => openUnlessShort a }

/-- On that reading an acting director appointed for eight months without the procedure is allowed by one law and barred by the other. -/
theorem conflict_if_regulated : GenuineConflict actingDirector openProcedureIfRegulated := by
  refine ⟨⟨.instituteDirector, true, true, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨false, 8, false⟩, trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h
  rcases h with h | h
  · exact Bool.noConfusion h
  · exact absurd h.1 (by decide)

end BihLaw.Findings.Bih1572
