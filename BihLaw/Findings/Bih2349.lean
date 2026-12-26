import BihLaw.Defeasible

/-!
# BIH-2349: refugee or stateless person expelled before the status was recognised: the expulsion does not affect naturalisation (state evidence rulebook 7/14 čl. 7 st. 2) vs no expulsion in force among the conditions the law keeps for them (Zakon o državljanstvu BiH čl. 9 st. 1 tač. d with čl. 12 st. 1)

Formalized in MH-1771. Zakon o državljanstvu Bosne i Hercegovine (official consolidated text 22/16); Pravilnik o preciziranju dokaza … (7/14).

* Law čl. 9 st. 1: 'Stranac … može steći državljanstvo naturalizacijom ako ispunjava slijedeće uslove: … d) da mu nije izrečena mjera sigurnosti
  protjerivanja stranaca iz zemlje ili zaštitna mjera udaljivanja stranaca sa teritorije Bosne i Hercegovine … i da je ova odluka još uvijek na snazi'.
* Law čl. 12 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo BiH, bez ispunjavanja uslova iz člana 9. stav
  (1) tač. b), c), f), i) i j), samo ako u statusu lica bez državljanstva ili izbjeglice ima neprekidan boravak … u trajanju od pet godina'.
* Rulebook čl. 7 st. 2: 'Rješenje o protjerivanju stranaca iz zemlje ili zaštitna mjera udaljavanja stranaca sa teritorije BiH, koje je izdato
  strancu iz stava (1), prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih razloga za lice bez državljanstva, neće
  uticati na njegovu naturalizaciju.' St. 1: 'Stranac koji je podnio zahtjev … u smislu odredaba člana 11a. (izbjeglice i apatridi)', now čl. 12.

**Tač. d stays.** Čl. 12 frees from the points it names, and d is not one of them (the same reading as in BIH-2317).

**Tač. d is read as it was meant**, no such measure in force. As printed nobody meets it (BIH-2321), and then the body could naturalise nobody.

**Can such a measure still be in force?** Yes. Aliens law (88/15, 34/21, 63/23) čl. 105 st. 6: 'Period zabrane ulaska računa se od dana napuštanja BiH.'
Who never left has a ban that has not begun to run, however old it is. Čl. 110 st. 4 only puts off its execution until a negative decision on asylum is
enforceable, and čl. 108 st. 2 and 109 bar an execution contrary to the ban on return: they speak of the execution, not of the decision's
validity. No article of the aliens law or of the asylum law found by a search for expulsion and removal says that the grant of the status ends the
decision. If it did, nothing would collide (`no_collision_if_measure_ended`), and the rulebook would only state what follows from the law.

**Priority.** A bylaw against the law it executes; neither gives way in its text. Čl. 49 of the law has the Ministry specify 'dokazi o ispunjavanju
uslova za naturalizaciju iz čl. 9., 10., 12. i 14.'. This rule is about no proof: it takes a condition away.

Modelling choices.
* Conduct: whether the body passes over the measure. The other conditions, some of them open terms, are the same under both norms and are left out of
  both. The ground's own condition, five years in the status, is kept.
* Minor children of such persons (st. 2 of the law's article) are left out.
-/

namespace BihLaw.Findings.Bih2349

open BihLaw

/-- The status on which the applicant relies. -/
inductive Status where
  | refugee
  | stateless
  deriving DecidableEq, Repr

/-- An expulsion or removal imposed on the applicant. -/
structure Measure where
  /-- issued before the refugee status, or the humanitarian stay of a stateless person, was granted -/
  beforeStatus : Bool
  /-- the decision is still in force -/
  inForce : Bool
  deriving DecidableEq, Repr

/-- An applicant who is a refugee or a stateless person, and on whom one such measure was imposed. -/
structure Applicant where
  status : Status
  /-- years of unbroken stay in BiH in that status before the request -/
  yearsInStatus : Nat
  measure : Measure
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom",
    gazette := "Službeni glasnik BiH 7/14", article }

/-- The case both norms govern: an application on the ground for refugees and stateless persons. -/
def OnTheGround (s : Applicant) : Prop := 5 ≤ s.yearsInStatus

/-- The law (quoted above), tač. d as it was meant. Conditions encoded: the ground for refugees and stateless persons; the measure is in force.
Conduct: whether the body passes over the measure. Compliant: it does not. -/
def noMeasureInForce : Norm Applicant Bool :=
  { source := law "čl. 9 st. 1 tač. d"
    scope := fun s => OnTheGround s ∧ s.measure.inForce = true
    deontic := .duty fun _ passesOver => passesOver = false }

/-- The rulebook (quoted above). Conditions encoded: an applicant on that ground; the measure was issued before the status was granted.
Allowed: the body passes over the measure. -/
def noEffect : Norm Applicant Bool :=
  { source := rulebook "čl. 7 st. 2"
    scope := fun s => OnTheGround s ∧ s.measure.beforeStatus = true
    deontic := .permission fun _ passesOver => passesOver = true }

/-- A foreigner overstayed a visa, was expelled with a ban on entry, asked for asylum before leaving, and was recognised as a refugee. They have lived
in BiH as a refugee for five years and never left, so the ban has not begun to run and the decision still stands. -/
def witness : Applicant := ⟨.refugee, 5, ⟨true, true⟩⟩

/-- `witness`: the rulebook says that the expulsion has no effect on the naturalisation; the law keeps 'no measure in force' among the conditions. -/
theorem conflict : GenuineConflict noEffect noMeasureInForce :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by unfold OnTheGround; decide, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by unfold OnTheGround; decide, rfl⟩, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a measure no longer in force, because it was lifted, ran out, or ended with the grant of the status, bars nothing under the law. -/
theorem no_collision_if_measure_ended (s : Applicant) (h : s.measure.inForce = false) : ¬ Collide noEffect noMeasureInForce s :=
  fun ⟨_, hl, _⟩ => Bool.noConfusion (h.symm.trans hl.1.2)

/-- Control: nor does the rulebook pass over a measure issued after the status was granted. -/
theorem no_collision_if_measure_later (s : Applicant) (h : s.measure.beforeStatus = false) : ¬ Collide noEffect noMeasureInForce s :=
  fun ⟨hr, _, _⟩ => Bool.noConfusion (h.symm.trans hr.1.2)

end BihLaw.Findings.Bih2349
