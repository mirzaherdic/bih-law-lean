import BihLaw.Defeasible

/-!
# BIH-3911: where an application for registration is filed: with any registration court (state Okvirni zakon čl. 7 st. 4) vs with the Agency (RS Zakon o registraciji poslovnih subjekata čl. 6 st. 1, čl. 7 st. 1)

Formalized in MH-2600.

**The state framework law** ("OZ"):
* čl. 7 st. 4: 'Prijava za registraciju subjekta upisa može se predati bilo kojem registarskom sudu, nezavisno od sjedišta subjekta upisa.' A court without jurisdiction sends it to the competent one of its own motion.
* čl. 17 st. 1: 'Postupak po prijemu prijave za registraciju bit će uređen propisima entiteta i Brčko Distrikta, poštujući odredbe iz člana 7. stava 4. ovog zakona.'
* čl. 3 tač. b: a registration court is a court ('svaki sud koji je nadležan za poslove registracije i kao takav označen zakonom entiteta i Brčko Distrikta').

**The RS registration law** ("Reg"):
* čl. 6 st. 1: 'Postupak registracije pokreće se podnošenjem prijave Agenciji ili njenim organizacionim jedinicama, nezavisno od sjedišta subjekta upisa.' Čl. 7 st. 1: 'Prijava se podnosi Agenciji neposredno, poštom ili elektronskim putem.'
* čl. 2 tač. v and d: registration courts are the courts under the law on courts; the Agency (Agencija za posredničke, informatičke i finansijske usluge) runs the one-stop service. So the Agency is no registration court. Čl. 9 st. 1: it passes the application to the court.
* No article lets an application be filed with a court or has a court pass one to the Agency.

**Is Reg a duty?** 'Prijava se podnosi Agenciji' is the present tense in which these laws write duties, and time runs from the Agency's receipt (čl. 7 st. 2). There is no 'only': read as one way beside others, nothing collides (`no_collision_if_one_way_among_others`). The text
names no other way, and electronic filing goes through the same system (čl. 6 st. 3).

**Priority.** Two legal orders; neither law yields. OZ čl. 17 st. 1 leaves the procedure to the entities and holds back exactly this point.
-/

namespace BihLaw.Findings.Bih3911

open BihLaw

/-- An application for registration. -/
structure Application where
  /-- the subject is a business subject in the sense of OZ čl. 3 tač. f and must be entered -/
  businessSubject : Bool
  /-- the subject has its seat in Republika Srpska and is entered in its register -/
  seatInRs : Bool
  deriving Repr

/-- Where the applicant hands the application in. -/
inductive Place where
  | competentCourt
  | otherRegistrationCourt
  | agency
  deriving DecidableEq, Repr

/-- OZ čl. 7 st. 4 (quoted above). Condition: a business subject's application. Allowed: handing it in at any registration court. -/
def anyCourt : Norm Application Place :=
  { source := { jurisdiction := .state, rank := .law, act := "Okvirni zakon o registraciji poslovnih subjekata u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 42/04", article := "čl. 7 st. 4" }
    scope := fun s => s.businessSubject = true
    deontic := .permission fun _ p => p = .competentCourt ∨ p = .otherRegistrationCourt }

/-- Reg čl. 6 st. 1 with čl. 7 st. 1 (quoted above). Condition: an application for the register of Republika Srpska. Compliant: it is filed with the Agency. -/
def withAgency : Norm Application Place :=
  { source := { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
                gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26", article := "čl. 6 st. 1, čl. 7 st. 1" }
    scope := fun s => s.seatInRs = true
    deontic := .duty fun _ p => p = .agency }

/-- The founding of a company with its seat in Republika Srpska. -/
def witness : Application := ⟨true, true⟩

/-- Witness: a founder of a company with its seat in Republika Srpska hands the application to the competent registration court. OZ čl. 7 st. 4 allows it. Under Reg the application must go to the Agency, and the procedure has not begun. -/
theorem conflict : GenuineConflict anyCourt withAgency :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .competentCourt, Or.inl rfl, fun h => Place.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Every registration court is closed to the applicant, not only one without jurisdiction. -/
theorem every_court_closed (s : Application) (p : Place) (h : p = .competentCourt ∨ p = .otherRegistrationCourt) :
    ∀ f, withAgency.deontic = .duty f → ¬ f s p := by
  intro f hf hc
  cases hf
  have hc : p = .agency := hc
  subst hc
  exact h.elim (fun h => Place.noConfusion h) (fun h => Place.noConfusion h)

/-! ## Controls -/

/-- A subject with its seat elsewhere: the RS law does not govern. -/
theorem no_collision_if_seat_elsewhere (s : Application) (h : s.seatInRs = false) : ¬ Collide anyCourt withAgency s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- Reg read as opening one way of filing and closing no other. -/
def oneWay : Norm Application Place := { withAgency with deontic := .permission fun _ p => p = .agency }

theorem no_collision_if_one_way_among_others (s : Application) : ¬ Collide anyCourt oneWay s := fun h => h.2.2

end BihLaw.Findings.Bih3911
