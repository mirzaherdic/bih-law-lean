import BihLaw.Defeasible

/-!
# BIH-2056: part of the specialist training of masters of pharmacy in industry and agency laboratories (FBiH Pravilnik o specijalizacijama 75/20 čl. 3 st. 4) vs training at faculties and authorised health institutions (FBiH Zakon o zdravstvenoj zaštiti čl. 155 st. 1)

* Rulebook (75/20, 99/21, 53/26, 84/26) čl. 3 st. 4: 'Izuzetno od stava (1) ovog člana, dio programa specijalizantskog, odnosno subspecijalizantskog staža
  za magistre farmacije može se obavljati i u farmaceutskoj industriji, prehrambenoj industriji, laboratorijama za ispitivanje lijekova pri agencijama
  za lijekove i medicinska sredstva, …'. St. 5, 6: conditions of premises, equipment and staff; čl. 7 st. 4, 9 st. 4: the minister authorises them.
* Law (46/10, 75/13) čl. 155 st. 1: 'Specijalizacije i subspecijalizacije mogu se obavljati na fakultetima zdravstvenog usmjerenja i ovlašćenim
  zdravstvenim ustanovama.' St. 2: the minister's rulebook sets 'uslove za zdravstvene ustanove i fakultete zdravstvenog usmjerenja u kojima se obavlja
  specijalizantski, odnosno subspecijalizantski staž, kao i postupak njihove verifikacije', and 'uslove za obavljanje … staža u inostranstvu'.

Formalized in MH-1487.

**The law's list as the only places.** The law does not say 'samo'. The list is read as complete because (1) it admits health institutions only when
'ovlašćene', which would mean nothing if training could also be done in places it does not name; (2) st. 2 speaks of the institutions and faculties 'u kojima
se obavlja' the training and empowers the minister to set conditions and verify those two only; (3) where training elsewhere counts, the law says so
itself: abroad (čl. 155 st. 2, 158) and postgraduate study (čl. 156). The rulebook opens a third kind of place and calls it an exception, but only from its own st. 1.

**A part of the programme.** The law speaks of the 'staž' done in these places, not of its greater part, and the rulebook itself has an institution that
carries out a part authorised like one that carries out the whole (čl. 3 st. 2, 9 st. 1). If the law only named who runs the whole programme and left
the place of a part to the 'način obavljanja' (čl. 155 st. 2), nothing would collide (`no_collision_wholeOnly`).

**Training abroad** is an exception to the law's list (čl. 155 st. 2, 158).

**Priority.** A bylaw against its law: the law prevails, which does not settle the pair (`law_prevails`, `unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih2056

open BihLaw

inductive Place where
  | faculty
  | healthInstitution
  /-- pharmaceutical or food industry -/
  | industry
  /-- a laboratory named in čl. 3 st. 4 that is no health institution -/
  | laboratory
  deriving DecidableEq, Repr

/-- A training post for which the minister's authorisation is asked. -/
structure Post where
  place : Place
  /-- the trainee is a master of pharmacy -/
  pharmacist : Bool
  /-- only a part of the programme is to be done there -/
  partOnly : Bool
  /-- the conditions of the rulebook for such a place are met and established (čl. 3, 7, 8) -/
  conditionsMet : Bool
  abroad : Bool
  deriving Repr

inductive Reading where
  /-- As written: the places of the training, of each part of it. -/
  | asWritten
  /-- Only the place where the whole programme is run. -/
  | wholeOnly
  deriving DecidableEq, Repr

def rulebookSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article := "čl. 3 st. 4" }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti", gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 3 st. 4 with st. 5, 6 and čl. 9 st. 4. Conditions: a master of pharmacy; a part of the programme; industry or a laboratory; its conditions
met; in the Federation. The conduct is whether the training is authorised and done there. -/
def industryAllowed : Norm Post Bool :=
  { source := rulebookSrc
    enacted := 20201027
    scope := fun p => p.pharmacist = true ∧ p.partOnly = true ∧ (p.place = .industry ∨ p.place = .laboratory) ∧ p.conditionsMet = true ∧ p.abroad = false
    deontic := .permission fun _ done => done = true }

/-- Law čl. 155 st. 2, fourth indent, and čl. 158: training abroad has its own conditions. -/
def trainingAbroad : Exception Post :=
  { source := lawSrc "čl. 155 st. 2", holds := fun p => p.abroad = true }

/-- Law čl. 155 st. 1. Every training post (on `.wholeOnly`, only one for the whole programme). Compliant: training is done there only if the place is a faculty
or an authorised health institution. -/
def onlyListedPlaces (r : Reading) : Norm Post Bool :=
  { source := lawSrc "čl. 155 st. 1"
    enacted := 20100810
    scope := fun p => r = .wholeOnly → p.partOnly = false
    exceptions := [trainingAbroad]
    deontic := .duty fun p done => done = true → p.place = .faculty ∨ p.place = .healthInstitution }

/-- A drug factory in the Federation that meets the rulebook's conditions, for a part of the training in pharmaceutical technology. -/
def witness : Post := { place := .industry, pharmacist := true, partOnly := true, conditionsMet := true, abroad := false }

theorem law_applies : (onlyListedPlaces .asWritten).applies witness := by
  refine ⟨fun h => Reading.noConfusion h, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

/-- **BIH-2056.** A master of pharmacy does a part of the specialist training in a drug factory the minister has authorised. The rulebook allows it; the
law has the training done at faculties and authorised health institutions, and the factory is neither. -/
theorem conflict : GenuineConflict industryAllowed (onlyListedPlaces .asWritten) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, rfl, rfl⟩, law_applies, true, rfl,
      fun h => (h rfl).elim (fun h => Place.noConfusion h) (fun h => Place.noConfusion h)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply there. -/
theorem law_prevails : Prevails (onlyListedPlaces .asWritten) industryAllowed witness :=
  (superior_beats_posterior (a := onlyListedPlaces .asWritten) (b := industryAllowed) rfl (by decide) (fun h => h) (fun h => h)
    law_applies (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, rfl, rfl⟩)).2

/-- Control: if the law only named the places of the whole programme, the two would never meet. -/
theorem no_collision_wholeOnly (p : Post) : ¬ Collide industryAllowed (onlyListedPlaces .wholeOnly) p :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.2.1.symm.trans (hb.1 rfl))

end BihLaw.Findings.Bih2056
