import BihLaw.Defeasible

/-!
# BIH-1737: death on a journey or of a traffic accident, at a place nobody knows: register of the place where the body was found (FBiH Zakon o matičnim knjigama čl. 27 st. 3) vs register of the place of burial (čl. 27 st. 4)

Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14; 80/14 applied in the corpus, st. 3 and 4 unchanged by it).
Formalized in MH-1271.

* Čl. 27 st. 3: 'Ako se ne zna gdje je smrt nastupila činjenica smrti upisat će se u matičnu knjigu umrlih koja se vodi za mjesto gdje je
  nađeno tijelo umrlog lica.'
* Čl. 27 st. 4: 'Činjenica smrti koja je nastupila u saobraćajnom sredstvu u toku prijevoza kao i smrt koja je nastupila zbog saobraćajne
  nezgode, upisuje se u matičnu knjigu umrlih koja se vodi za mjesto gdje se umrli sahranjuje.'

**One entry.** A death is entered in one register of deaths: čl. 51 annuls every later entry of the same person, in one municipality or in
several. So the conduct is the place whose register takes the entry.

**Which places.** The registers of this law are kept for places in the Federation (čl. 1, 7, 8). Both paragraphs are read so (BIH-1736), and
places are settlements in the Federation; a body found or buried elsewhere is outside this model, for both norms alike.

**Priority.** One act, no clause of one paragraph about the other. The conditions cross: the place of death is often unknown without any
traffic, and most deaths on a journey or in an accident happen at a known place. The same holds when the two cases of st. 4 are taken one by one
(`unsettled_transport`, `unsettled_accident`). The ministry's instruction (51/13, tač. 113a st. 2 b, c) repeats both rules and does not
join them.

**The doubt on 'gdje'.** For a death in a vehicle one may say that the place is known: the vehicle. The registers are kept by settlement
(čl. 8 st. 1), so 'gdje' asks for the settlement, and that is not known. The finding does not rest on this: under the narrower reading
(`conflict_if_vehicle_is_a_place`) an accident victim who walked off and was found dead elsewhere still falls under both.

**The reading not taken** (`apart_if_exception`): were st. 4 an exception to st. 3, nothing would collide. The text does not say so.
-/

namespace BihLaw.Findings.Bih1737

open BihLaw

/-- A settlement in the Federation, by number. -/
abbrev Place := Nat

/-- A death whose body was found and buried in the Federation. -/
structure Death where
  /-- in a means of transport during the journey -/
  inTransport : Bool
  /-- because of a traffic accident -/
  ofAccident : Bool
  /-- it is known where death came -/
  placeKnown : Bool
  foundAt : Place
  buriedAt : Place
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Čl. 27 st. 3 (quoted above). Condition encoded: it is not known where death came. Compliant: the entry in the register of the place where
the body was found. -/
def foundRegister : Norm Death Place :=
  { source := src "čl. 27 st. 3"
    scope := fun d => d.placeKnown = false
    deontic := .duty fun d c => c = d.foundAt }

/-- Čl. 27 st. 4 (quoted above). Conditions encoded: death in a means of transport on the way, or because of a traffic accident. Compliant:
the entry in the register of the place of burial. -/
def burialRegister : Norm Death Place :=
  { source := src "čl. 27 st. 4"
    scope := fun d => d.inTransport = true ∨ d.ofAccident = true
    deontic := .duty fun d c => c = d.buriedAt }

/-- Found dead in the night bus on arrival in Sarajevo (1), buried in Zenica (2). -/
def passenger : Death :=
  { inTransport := true, ofAccident := false, placeKnown := false, foundAt := 1, buriedAt := 2 }

/-- Hit by a car, walked off, found dead two days later in another municipality (1), buried at home (2). -/
def accidentVictim : Death :=
  { inTransport := false, ofAccident := true, placeKnown := false, foundAt := 1, buriedAt := 2 }

/-- An ordinary death at an unknown place: only st. 3. -/
def noTraffic : Death := { passenger with inTransport := false }

theorem unsettled : ¬ Settled foundRegister burialRegister ∧ ¬ Settled burialRegister foundRegister :=
  unsettled_within_act_of_incomparable rfl
    (fun h => (h.1 noTraffic rfl).elim (fun e => Bool.noConfusion e) (fun e => Bool.noConfusion e))
    (fun h => Bool.noConfusion (h.1 { passenger with placeKnown := true } (Or.inl rfl)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a passenger is found dead when the night bus reaches Sarajevo; nobody knows where on the way death came; the
burial is in Zenica. St. 3 has the death entered in the register for Sarajevo, st. 4 in the register for Zenica, and it is entered once. The
conditions of the paragraphs cross, so no rule decides. -/
theorem conflict : GenuineConflict foundRegister burialRegister :=
  ⟨passenger,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled⟩

/-- St. 4 for deaths on a journey only. -/
def transportOnly : Norm Death Place := { burialRegister with scope := fun d => d.inTransport = true }

/-- St. 4 for deaths of an accident only. -/
def accidentOnly : Norm Death Place := { burialRegister with scope := fun d => d.ofAccident = true }

/-- Taken alone, the case of the journey crosses st. 3 too. -/
theorem unsettled_transport : ¬ Settled foundRegister transportOnly ∧ ¬ Settled transportOnly foundRegister :=
  unsettled_within_act_of_incomparable rfl
    (fun h => Bool.noConfusion (h.1 noTraffic rfl))
    (fun h => Bool.noConfusion (h.1 { passenger with placeKnown := true } rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So does the case of the accident. -/
theorem unsettled_accident : ¬ Settled foundRegister accidentOnly ∧ ¬ Settled accidentOnly foundRegister :=
  unsettled_within_act_of_incomparable rfl
    (fun h => Bool.noConfusion (h.1 noTraffic rfl))
    (fun h => Bool.noConfusion (h.1 { accidentVictim with placeKnown := true } rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 3 where a death in a vehicle counts as a death at a known place. -/
def foundRegisterNarrow : Norm Death Place :=
  { foundRegister with scope := fun d => d.placeKnown = false ∧ d.inTransport = false }

/-- The conflict stands under that reading, for the accident victim. -/
theorem conflict_if_vehicle_is_a_place : GenuineConflict foundRegisterNarrow burialRegister :=
  ⟨accidentVictim,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl),
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (fun h => (h.1 noTraffic ⟨rfl, rfl⟩).elim (fun e => Bool.noConfusion e) (fun e => Bool.noConfusion e))
      (fun h => Bool.noConfusion (h.1 passenger (Or.inl rfl)).2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 3 under the reading **not** taken: st. 4 takes its cases out of it. -/
def foundRegisterExcepted : Norm Death Place :=
  { foundRegister with exceptions := [{ source := src "čl. 27 st. 4", holds := burialRegister.scope }] }

theorem apart_if_exception (d : Death) : ¬ Collide foundRegisterExcepted burialRegister d :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1

/-- Control: a person found and buried in one place is entered there under both paragraphs. -/
theorem apart_if_same_place (d : Death) (h : d.foundAt = d.buriedAt) : ¬ Collide foundRegister burialRegister d :=
  fun ⟨_, _, hc⟩ => hc d.foundAt ⟨rfl, h⟩

end BihLaw.Findings.Bih1737
