import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1180, cross-check (MH-1237)

Second formalization, written without reading `BihLaw.Findings.Bih1180` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1237 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-predskolskom-odgoju-i-naobrazbi/`,
`corpus/canton-zapadnohercegovacki/zakon-o-ustanovama/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton čl. 34 st. 3: "Ravnatelja imenuje i razrješava osnivač dječjeg vrtića na prijedlog upravnog vijeća
  dječjeg vrtića." Čl. 35: the provisions "koje se odnose na način izbora i trajanje mandata upravnog vijeća i
  ravnatelja ne primjenjuju se na dječji vrtić koji je osnivala domaća pravna ili fizička osoba".
* State čl. 37 st. 1: "Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima
  ili propisima Republike Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i općim aktima
  predškolske ustanove." St. 4: "Direktora privatne predškolske ustanove imenuje osnivač."

**Readings.** 'Ravnatelj' and 'direktor', 'upravno vijeće' and 'upravni odbor' (state čl. 36 st. 1, "Organ
upravljanja") are the same office and body under two names; a 'dječji vrtić' is a 'predškolska ustanova' (state
čl. 19). What st. 1 leaves to cantonal laws is the procedure ('po postupku'), not who appoints: the sentence names
the appointing body itself, and st. 4 names the only other one. So it is no `yields` clause. A municipal
kindergarten is not a private one (state čl. 18 st. 3: private institutions are founded by persons).

**The canton's general law** (Zakon o ustanovama, čl. 37 st. 1: the governing board appoints "ako posebnim zakonom
… nije drukčije određeno"; čl. 39 st. 1 "ako zakonom nije drugačije određeno") gives way to čl. 34 st. 3.

**Not covered.** An acting director (čl. 34 st. 5 and 7): the state law has no rule on one.

**The state law binds the canton.** Čl. 3: the education authorities of the cantons "obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom"; čl. 51: the cantons must within six months "donijeti svoje
zakone i uskladiti ih s ovim zakonom". That is a duty to align, not a clause by which the unaligned cantonal
provision gives way, so neither norm `yields`. The laws belong to two legal orders: *specialis* and *posterior*
do not reach across.

**Dates.** The cantonal law entered into force on the eighth day after 16 June 1998 (čl. 53), the state law on
the day after 20 November 2007 (čl. 55).
-/

namespace BihLaw.Findings.Bih1180CrossCheck

open BihLaw

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Who founded the kindergarten (cantonal čl. 6 st. 1). Joint founding by a municipality and a domestic person
(čl. 6 st. 2) is left out of the type, for both norms alike: neither law says on which side of its public/private
line such a kindergarten falls. -/
inductive Founder where
  /-- "općine" -/
  | municipality
  /-- "domaće pravne i fizičke osobe": a private institution under state čl. 18 st. 3 -/
  | domesticPerson
  deriving DecidableEq

structure Situation where
  founder : Founder
  /-- a director is appointed, not an acting one ('vršitelj dužnosti', cantonal čl. 34 st. 5 and 7) -/
  appointingDirector : Bool

/-- The body that takes the decision on the appointment. -/
inductive Body where
  | founder
  | governingBoard
  deriving DecidableEq

structure Conduct where
  appointedBy : Body
  /-- the governing board has proposed the person -/
  boardProposed : Bool

/-- Cantonal čl. 35: not for a kindergarten founded by a domestic person. -/
def privatelyFounded : Exception Situation :=
  { source := cantonalLaw "čl. 35", holds := fun s => s.founder = .domesticPerson }

/-- State čl. 37 st. 4: in a private institution the founder appoints. -/
def privateInstitution : Exception Situation :=
  { source := stateLaw "čl. 37 st. 4", holds := fun s => s.founder = .domesticPerson }

/-- Cantonal čl. 34 st. 3: "Ravnatelja imenuje … osnivač dječjeg vrtića na prijedlog upravnog vijeća". -/
def cantonalAppointment : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 34 st. 3"
    enacted := 19980624
    scope := fun s => s.appointingDirector = true
    exceptions := [privatelyFounded]
    deontic := .duty fun _ c => c.appointedBy = .founder ∧ c.boardProposed = true }

/-- State čl. 37 st. 1: "Direktora predškolske ustanove imenuje upravni odbor". -/
def stateAppointment : Norm Situation Conduct :=
  { source := stateLaw "čl. 37 st. 1"
    enacted := 20071121
    scope := fun s => s.appointingDirector = true
    exceptions := [privateInstitution]
    deontic := .duty fun _ c => c.appointedBy = .governingBoard }

/-- A municipal kindergarten appoints its director. -/
def witness : Situation := { founder := .municipality, appointingDirector := true }

theorem unsettled : ¬ Settled cantonalAppointment stateAppointment ∧
    ¬ Settled stateAppointment cantonalAppointment :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a municipal kindergarten appoints a director (not an acting one). Neither exception for private
kindergartens holds. The canton has the founder decide on the board's proposal, the state law has the board
decide; one decision cannot be both. -/
theorem conflict : GenuineConflict cantonalAppointment stateAppointment := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [cantonalAppointment, List.mem_singleton] at he
    subst he
    simp [privatelyFounded, witness]
  · intro e he
    simp only [stateAppointment, List.mem_singleton] at he
    subst he
    simp [privateInstitution, witness]
  · intro c ⟨h, h'⟩
    have h1 : c.appointedBy = .founder := h.1
    have h2 : c.appointedBy = .governingBoard := h'
    rw [h1] at h2
    cases h2

/-- The control: nothing collides in a privately founded kindergarten, where both laws make their exception. -/
theorem no_collision_private (s : Situation) (h : s.founder = .domesticPerson) :
    ¬ Collide cantonalAppointment stateAppointment s :=
  not_collide_of_defeated_left ⟨privatelyFounded, by simp [cantonalAppointment], h⟩

end BihLaw.Findings.Bih1180CrossCheck
