import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3985: police measures in a higher education institution in Unsko-sanski kanton to prevent an offence that has not begun: allowed without approval (Okvirni zakon o visokom obrazovanju čl. 23 st. 3) vs entry forbidden without approval or a court order, save for an offence under way (Zakon o visokom obrazovanju na području Unsko-sanskog kantona čl. 9 st. 2, 3)

Formalized in MH-3215. The reverse of BIH-3984: here the canton is the stricter one.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 23 st. 3 (cited by position):
'Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti neophodne mjere, s tim da se
o preduzetim radnjama odmah obavijesti uprava univerziteta, odnosno visoke škole.' It is the exception to st. 2, which denies 'policija i
drugi organi za gonjenje i sprečavanje krivičnih djela' access without approval.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24), čl. 9:
* st. 2: 'Bez odobrenja rektora univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica koje su oni posebno
  ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela ne smiju ući u objekte i prostore visokoškolskih
  ustanova, osim u slučaju kada imaju validan sudski nalog.'
* st. 3: 'Izuzetno od stava (2) ovog člana, u slučaju krivičnog djela koje je u toku, policija i drugi organi gonjenja mogu preduzeti
  neophodne mjere, …'

**When is nothing 'u toku'?** FBiH Krivični zakon čl. 339 punishes the preparation of any offence punishable by three years of prison or more, and
čl. 28 st. 1 the attempt of such an offence. Someone who waits armed for a victim, or has got tools for a theft (čl. 286 st. 1: up to three
years), may already be committing an offence. So the witness is an intended damage to property (čl. 293 st. 1: up to six
months; st. 2: up to one year), whose preparation and attempt are not punishable, and the person has not yet come.

Modelling choices.
* Situation: the police would enter an institution in the canton. Conduct: they enter to take the measure (`Bool`).
* Framework st. 3 is a permission: 'mogu se preduzeti neophodne mjere', for the bodies st. 2 shuts out, without approval. If it only took the
  case out of the framework's own ban and left it to the canton, nothing would collide: `no_collision_if_only_exception`.
* 'Neophodne mjere' is an `OpenTerm`: the theorem supposes that the entry is found necessary.
* The cantonal st. 3 is an `Exception` of the ban for every offence under way ('neophodne mjere' dropped: this only narrows the ban). If 'u toku'
  took in an offence about to be committed, nothing would collide: `no_collision_if_imminent_is_under_way`.
* Theological institutions are outside the framework law (čl. 65 st. 1): an `Exception` of its norm.
* Framework čl. 63 st. 1 orders the cantonal laws to be harmonised with it; no clause of either act makes one norm yield (cantonal čl. 1 st. 2
  states conformity only, as in the certified BIH-0280). Two legal orders: `unsettled_of_order_ne`. Whether the State could bind the cantons
  in higher education is not decided here.
-/

namespace BihLaw.Findings.Bih3985

/-- How far the offence the police deal with has come. -/
inductive Stage where
  /-- It is intended; nothing punishable has begun. -/
  | intended
  /-- It is being committed (a punishable attempt or preparation included). -/
  | underWay
  /-- It is over. -/
  | completed
  deriving Repr, DecidableEq

/-- The police would enter a higher education institution in the canton. -/
structure Entry where
  /-- The rector, the college director or a person they authorised approved the entry. -/
  approval : Bool
  /-- The dean of the unit or a person authorised by the dean approved it. -/
  deanApproval : Bool
  /-- The police have a valid court order. -/
  courtOrder : Bool
  /-- How far the offence has come. -/
  stage : Stage
  /-- The police mean to prevent the offence or to stop it. -/
  aimPreventOrStop : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 23 st. 3: 'neophodne mjere'. -/
def necessaryMeasures : OpenTerm Entry :=
  { term := "neophodne mjere"
    source := frameworkSource "čl. 23 st. 3"
    decidedBy := "the police taking the measures, reviewed by the courts"
    why := "the law does not say which measures are necessary" }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Entry :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun e => e.theological = true }

/-- Framework čl. 23 st. 3 (quoted above).

Conditions encoded: the aim of preventing an offence or stopping it; the offence not over; the measure necessary (open term). Exception:
čl. 65 st. 1. Allowed: entering to take the measure, with or without approval. -/
def frameworkPrevention : Norm Entry Bool :=
  { source := frameworkSource "čl. 23 st. 3"
    scope := fun e => e.aimPreventOrStop = true ∧ e.stage ≠ .completed ∧ necessaryMeasures.Holds e
    exceptions := [theologicalInstitution]
    deontic := .permission fun _ c => c = true }

/-- Framework čl. 23 st. 2 with st. 3 as nothing but its exception (the reading not taken): a ban, and no rule for the excepted case. -/
def frameworkBanOnly : Norm Entry Bool :=
  { source := frameworkSource "čl. 23 st. 2"
    scope := fun e => e.approval = false
    exceptions :=
      [{ source := frameworkSource "čl. 23 st. 3", holds := fun e => e.aimPreventOrStop = true ∧ e.stage ≠ .completed },
        theologicalInstitution]
    deontic := .duty fun _ c => c = false }

/-- USK čl. 9 st. 3: 'Izuzetno od stava (2) ovog člana, u slučaju krivičnog djela koje je u toku'. -/
def offenceUnderWay : Exception Entry :=
  { source := uskSource "čl. 9 st. 3", holds := fun e => e.stage = .underWay }

/-- USK čl. 9 st. 2 (quoted above).

Conditions encoded: the police; no approval of the rector, the dean, the director or a person they authorised; no valid court order.
Exception: st. 3. Compliant: no entry. -/
def uskBan : Norm Entry Bool :=
  { source := uskSource "čl. 9 st. 2"
    scope := fun e => e.approval = false ∧ e.deanApproval = false ∧ e.courtOrder = false
    exceptions := [offenceUnderWay]
    deontic := .duty fun _ c => c = false }

/-- USK čl. 9 st. 3 read as covering an offence about to be committed too (the reading not taken). -/
def underWayOrImminent : Exception Entry :=
  { source := uskSource "čl. 9 st. 3", holds := fun e => e.stage ≠ .completed }

/-- Witness: the police learn that a man means to break the windows and benches of a faculty in Bihać that evening. He has not come yet and has done nothing
punishable. The police want to wait for him inside; nobody who could approve can be reached, and there is no court order. -/
def witness : Entry :=
  { approval := false, deanApproval := false, courtOrder := false, stage := .intended, aimPreventOrStop := true, theological := false }

/-- If the entry is found necessary, the framework law lets the police in to prevent the offence, and the cantonal law forbids it: no approval, no
court order, and no offence under way. Two legal orders and no clause by which one norm yields: genuine. -/
theorem conflict (h : Determined [necessaryMeasures] witness) : GenuineConflict frameworkPrevention uskBan :=
  ⟨witness,
    ⟨⟨⟨rfl, by decide, h _ (List.mem_singleton.mpr rfl)⟩, by simp [frameworkPrevention, theologicalInstitution, witness]⟩,
      ⟨⟨rfl, rfl, rfl⟩, by simp [uskBan, offenceUnderWay, witness]⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if framework st. 3 gives the police nothing and only ends the framework's own ban, staying out honours both laws everywhere. -/
theorem no_collision_if_only_exception (e : Entry) : ¬ Collide frameworkBanOnly uskBan e :=
  fun ⟨_, _, h⟩ => h false ⟨rfl, rfl⟩

/-- Control: if 'u toku' took in an offence about to be committed, nothing would collide in any situation. -/
theorem no_collision_if_imminent_is_under_way (e : Entry) :
    ¬ Collide frameworkPrevention { uskBan with exceptions := [underWayOrImminent] } e :=
  fun ⟨⟨⟨_, hs, _⟩, _⟩, ⟨_, hall⟩, _⟩ => hall underWayOrImminent (List.mem_singleton.mpr rfl) hs

/-- Control: an offence under way opens the building under the cantonal law too. -/
theorem no_collision_under_way {e : Entry} (hs : e.stage = .underWay) : ¬ Collide frameworkPrevention uskBan e :=
  fun ⟨_, ⟨_, hall⟩, _⟩ => hall offenceUnderWay (List.mem_singleton.mpr rfl) hs

/-- Control: with a court order the cantonal ban does not apply. -/
theorem no_collision_with_order {e : Entry} (ho : e.courtOrder = true) : ¬ Collide frameworkPrevention uskBan e :=
  fun ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩ => Bool.noConfusion (ho.symm.trans h)

end BihLaw.Findings.Bih3985
