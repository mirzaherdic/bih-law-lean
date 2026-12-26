import BihLaw.Defeasible

/-!
# BIH-2350: refugee or stateless person expelled before the status was recognised: the expulsion does not affect naturalisation (FBiH citizenship rulebook 85/16 čl. 27 st. 3) vs no expulsion in force among the conditions the law keeps for them (FBiH Zakon o državljanstvu čl. 8 st. 1 tač. d with čl. 11 st. 1)

Formalized in MH-1771. The FBiH twin of BIH-2349. Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16, in force 5. 5. 2016); Pravilnik o postupku, dokaznim
sredstvima i načinu upisa državljanstva … (85/16, in force 29. 10. 2016, with 38/22 and 26/25).

* Law čl. 8 st. 1: 'Stranac … može steći državljanstvo Federacije naturalizacijom ako ispunjava sljedeće uvjete: … d) da mu nije izrečena mjera
  sigurnosti protjerivanja stranca iz Bosne i Hercegovine, odnosno Federacije ili zaštitna mjera udaljavanja stranca … i da je ova odluka još na snazi'.
* Law čl. 11 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo Federacije bez ispunjavanja uvjeta iz člana 8.
  stav (1) tač. b), c), f), i) i j) ovog zakona samo ako u statusu lica bez državljanstva ili izbjeglice ima neprekidan boravak … u trajanju pet
  godina prije podnošenja zahtjeva, s tim da u momentu podnošenja zahtjeva ima odobren boravak na teritoriji Federacije.'
* Rulebook čl. 27 st. 3: 'Rješenje o protjerivanju stranaca iz zemlje ili zaštitna mjera udaljavanja stranaca … koje je izdato strancu iz stava (1)
  ovog člana prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih razloga za lice bez državljanstva neće uticati na njegovu
  naturalizaciju.' St. 1: applicants 'na osnovu člana 11. Zakona'.

**Tač. d stays.** Čl. 11 frees from the points it names, and d is not one of them. The rulebook itself has the Ministry obtain, for these applicants
too, proof that no measure was imposed 'koja je još na snazi' (čl. 27 st. 2 tač. b with čl. 24 st. 3 tač. b).

**No way in for the state rulebook.** Tač. i, j and l of čl. 8 refer to 'odgovarajući propis Bosne i Hercegovine', which settled BIH-1942. Tač. d does
not, so the like rule of the state rulebook (7/14 čl. 7 st. 2) does not become part of the law's condition.

**Tač. d is read as it was meant**, no such measure in force. As printed nobody meets it (BIH-1950). The rulebook reads it so (čl. 24 st. 3 tač. b).

**Can such a measure still be in force?** Yes. Aliens law (88/15, 34/21, 63/23) čl. 105 st. 6: 'Period zabrane ulaska računa se od dana napuštanja BiH.'
Who never left has a ban that has not begun to run, however old it is. Čl. 110 st. 4 only puts off its execution until a negative decision on asylum is
enforceable, and čl. 108 st. 2 and 109 bar an execution contrary to the ban on return: they speak of the execution, not of the decision's
validity. No article of the aliens law or of the asylum law found by a search for expulsion and removal says that the grant of the status ends the
decision. If it did, nothing would collide (`no_collision_if_measure_ended`), and the rulebook would only state what follows from the law.

**Priority.** A bylaw against the law it executes; neither gives way in its text. Čl. 48 st. 1 of the law lets the minister regulate 'postupak, dokazna
sredstva' and other questions of citizenship 'utvrđeno ovim zakonom'; čl. 35 lets bylaws depart from the procedure law. Neither lets the rulebook take
away a condition of čl. 8.

Modelling choices.
* Conduct: whether the body passes over the measure. The other conditions, some of them open terms, are the same under both norms and are left out of
  both. The ground's own condition, five years in the status, is kept.
* Minor children of such persons (st. 2 of the law's article) are left out.
-/

namespace BihLaw.Findings.Bih2350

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
  /-- a stay in the Federation is granted when the request is made -/
  stayInFederation : Bool
  measure : Measure
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article }

/-- The case both norms govern: an application on the ground for refugees and stateless persons. -/
def OnTheGround (s : Applicant) : Prop := 5 ≤ s.yearsInStatus ∧ s.stayInFederation = true

/-- The law (quoted above), tač. d as it was meant. Conditions encoded: the ground for refugees and stateless persons; the measure is in force.
Conduct: whether the body passes over the measure. Compliant: it does not. -/
def noMeasureInForce : Norm Applicant Bool :=
  { source := law "čl. 8 st. 1 tač. d"
    enacted := 20160505
    scope := fun s => OnTheGround s ∧ s.measure.inForce = true
    deontic := .duty fun _ passesOver => passesOver = false }

/-- The rulebook (quoted above). Conditions encoded: an applicant on that ground; the measure was issued before the status was granted.
Allowed: the body passes over the measure. -/
def noEffect : Norm Applicant Bool :=
  { source := rulebook "čl. 27 st. 3"
    enacted := 20161029
    scope := fun s => OnTheGround s ∧ s.measure.beforeStatus = true
    deontic := .permission fun _ passesOver => passesOver = true }

/-- A foreigner overstayed a visa, was expelled with a ban on entry, asked for asylum before leaving, and was recognised as a refugee. They have lived
in Sarajevo as a refugee for five years and never left, so the ban has not begun to run and the decision still stands. -/
def witness : Applicant := ⟨.refugee, 5, true, ⟨true, true⟩⟩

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

end BihLaw.Findings.Bih2350
