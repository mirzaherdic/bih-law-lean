import BihLaw.Defeasible

/-!
# BIH-2352: refusal of citizenship to a person of special benefit: the decision of the Council of Ministers needs no reasons (state rulebook 67/09 čl. 3 st. 4) vs decisions refusing citizenship must give reasons in writing (Zakon o državljanstvu BiH čl. 34 st. 1)

Formalized in MH-1771. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Pravilnik o postupku prijema u državljanstvo …
lica koja se smatraju od naročite koristi … (67/09, a ministry's copy).

* Law čl. 34 st. 1: 'Nadležni organi iz člana 31. st. (1) i (2) moraju riješiti molbu u periodu od 60 dana od primanja uredne prijave. Odluke o odbijanju
  prijave za sticanje ili otpust ili odluke da se oduzme državljanstvo BiH, moraju sadržavati razloge u pisanoj formi.' St. 2: 'Zainteresovana lica mogu
  pokrenuti upravni spor protiv odluke iz prethodnog stava.'
* Law čl. 31 st. 3: 'Odluke prema članu 15. donosi konsenzusom Vijeće ministara Bosne i Hercegovine.'
* Rulebook čl. 3 st. 3: 'Vijeće ministara … donosi odluke o svakom zahtjevu pojedinačno.' St. 4: 'Bez obzira na ispunjenje uvjeta … odluka Vijeće
  ministara Bosne i Hercegovine je diskrecionog karaktera i ne podliježe posebnom obrazloženju.' St. 5: if the request is not accepted, the Ministry
  of Civil Affairs 'će o tome obavijestiti podnosioca zahtjeva'.

**The second sentence of čl. 34 st. 1 reaches the Council.** The first names the bodies of čl. 31 st. 1 and 2, the second names none: it speaks of 'odluke o
odbijanju prijave za sticanje', and a refusal under čl. 15 is one. The limit of the first fits its subject, the 60 days. Read into the second as
well, it would remove the collision (`no_collision_if_only_named_bodies`).

**'Posebno obrazloženje'** is read as the statement of reasons of the decision: the sentence draws it from the discretion ('diskrecionog karaktera i …'),
and st. 5 leaves the applicant a mere notice. If it meant only reasons beyond the ordinary ones, nothing would collide
(`no_collision_if_only_special_reasons`).

**The procedure law does not help the rulebook.** ZUP čl. 200 st. 3 lets a law or other regulation excuse the reasons of a discretionary decision, in the
public interest. That is an exception from the ZUP's own duty to give reasons. The duty here is that of čl. 34, which has no such exception.

**Priority.** A bylaw against a law; neither gives way in its text. 'Bez obzira na' in st. 4 speaks of the conditions, not of other norms.

Modelling choices. A situation is one decision on an application for citizenship; conduct: what reasons it states in writing.
-/

namespace BihLaw.Findings.Bih2352

open BihLaw

/-- Who decides (law čl. 31). -/
inductive Body where
  /-- st. 1 -/
  | ministry
  /-- st. 2 -/
  | entity
  /-- st. 3, only under čl. 15 (special benefit) -/
  | council
  deriving DecidableEq, Repr

structure Decision where
  body : Body
  refuses : Bool
  deriving DecidableEq, Repr

/-- The written decision. -/
structure Text where
  /-- it states the reasons for its result -/
  reasons : Bool
  /-- it states further, special reasons -/
  specialReasons : Bool
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu",
    gazette := "Službeni glasnik BiH 67/09", article }

/-- Law čl. 34 st. 1, second sentence (quoted above). Condition encoded: a refusal of an application for citizenship. Compliant: it gives reasons. -/
def reasonsRequired : Norm Decision Text :=
  { source := law "čl. 34 st. 1"
    scope := fun d => d.refuses = true
    deontic := .duty fun _ t => t.reasons = true }

/-- Rulebook čl. 3 st. 4 (quoted above). Condition encoded: a decision of the Council of Ministers. Allowed: any text, one without reasons too. -/
def noReasonsNeeded : Norm Decision Text :=
  { source := rulebook "čl. 3 st. 4"
    enacted := 20090826
    scope := fun d => d.body = .council
    deontic := .permission fun _ _ => True }

/-- The Council of Ministers refuses a scientist who applied as a person of special benefit. -/
def witness : Decision := ⟨.council, true⟩

/-- `witness`: the rulebook lets the refusal go out without reasons; the law says that refusals must contain them in writing. -/
theorem conflict : GenuineConflict noReasonsNeeded reasonsRequired :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ⟨false, false⟩, trivial, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken of čl. 34 st. 1: its second sentence, too, binds only the bodies of čl. 31 st. 1 and 2. -/
def namedBodiesOnly : Norm Decision Text :=
  { reasonsRequired with scope := fun d => d.refuses = true ∧ d.body ≠ .council }

theorem no_collision_if_only_named_bodies (d : Decision) : ¬ Collide noReasonsNeeded namedBodiesOnly d :=
  fun ⟨hr, hl, _⟩ => hl.1.2 hr.1

/-- The reading not taken of čl. 3 st. 4: only reasons beyond the ordinary ones may be left out. -/
def noSpecialReasonsNeeded : Norm Decision Text :=
  { noReasonsNeeded with deontic := .permission fun _ t => t.reasons = true }

theorem no_collision_if_only_special_reasons (d : Decision) : ¬ Collide noSpecialReasonsNeeded reasonsRequired d :=
  fun ⟨_, _, _, ha, hn⟩ => hn ha

/-- Control: a decision that grants citizenship needs no reasons under čl. 34 either. -/
theorem no_collision_if_granted (d : Decision) (h : d.refuses = false) : ¬ Collide noReasonsNeeded reasonsRequired d :=
  fun ⟨_, hl, _⟩ => Bool.noConfusion (h.symm.trans hl.1)

end BihLaw.Findings.Bih2352
