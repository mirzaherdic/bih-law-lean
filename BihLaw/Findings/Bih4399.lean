import BihLaw.Findings.Bih1792

/-!
# BIH-4399: a war invalid once sentenced for a serious offence against the constitutional order, as claimant of supplementary rights in Tuzlanski kanton: barred without a limit of time (čl. 50 tač. c) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-3754, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon ("KZ") čl. 117 to 121 and 125, quoted there; the common questions; the readings not taken).

**The cantonal law** (Cyrillic, Službene novine Tuzlanskog kantona 8/26). Čl. 50: 'Права према овом закону не могу остварити: … ц) лица која су осуђена правоснажном судском пресудом због извршења тежих кривичних дјела против уставног
поретка Босне и Херцеговине, уставног поретка Федерације Босне и Херцеговине, кривичних дјела против човјечности и међународног права и кривичних дјела против оружаних снага'. No time, no sentence, no rehabilitation. Čl. 53 st. 1: the city
or municipal service decides on the rights.

**The federal veterans' law must be passed first.** The cantonal rights are for a person whose status stands under it (čl. 3 st. 3) and end with the status (čl. 51 st. 1). That law (Zakon o pravima branilaca i članova njihovih porodica, 33/04,
56/05, 70/07, 9/10, 90/17) has the same bar (čl. 36 st. 1 tač. 3), and rights end on it (čl. 37 st. 1 tač. 2). So a convicted person usually has no cantonal right anyway, whatever čl. 50 says (`no_collision_without_restoration`). But its
čl. 37 st. 3 lifts the bar: 'Ratni vojni invalid kome su amnestijom ili pomilovanjem ukinute pravne posljedice osude, može ostvariti prava, prema ovom Zakonu, najranije od prvog dana narednog mjeseca poslije donošenja akta o amnestiji ili
pomilovanju.' The cantonal čl. 50 has no such words, and a pardon that ends only the consequences leaves the conviction (KZ čl. 123 st. 1 names the two apart). There čl. 50 tač. c decides alone. The witness is such a person.

**Is the bar a legal consequence of the conviction?** Yes, as for BIH-1792: a law closes a status or a right recognised by a decision of an authority (KZ čl. 118 st. 2 tač. c) because of a conviction. Čl. 37 st. 3 of the federal veterans' law
speaks of the same bar as 'pravne posljedice osude'. The result does not need it (`conflict_on_either_reading`): čl. 121 st. 1 leaves only security measures and legal consequences as limits.

**The open term.** 'Тежих кривичних дјела' is not defined. The theorem holds only if the offence of the witness is judged 'теже'. Espionage (KZ čl. 157 st. 1, 'od jedne do deset godina') stands in the chapter 'Krivična djela protiv ustavnog
poretka Federacije'; six years were imposed.

Not claimed: convictions under the code of BiH; the family members of tač. d; the federal bar against KZ (one legal order, the veterans' law is the later).

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4399

open BihLaw Bih1792

/-- The offence of the conviction. -/
inductive Offence where
  /-- KZ čl. 157 st. 1. -/
  | espionage
  /-- another offence against the constitutional order, humanity and international law, or the armed forces -/
  | otherListed
  | notListed
  deriving Repr, DecidableEq

/-- A convicted war invalid who claims a cantonal supplementary right. `person.eligible`: the conditions of that right itself are met. -/
structure Claimant where
  person : Case
  offence : Offence
  /-- a decision under federal rules recognises the person as a war invalid (cantonal čl. 3 st. 3) and the status stands (čl. 51 st. 1) -/
  statusStands : Bool
  /-- an amnesty or a pardon ended the legal consequences, so the rights of the federal veterans' law are open again (its čl. 37 st. 3) -/
  restored : Bool
  deriving Repr

/-- The conditions outside čl. 50: the status, and for an offence of the list the restoration of the federal rights. -/
def OtherwiseEntitled (c : Claimant) : Prop := c.statusStands = true ∧ (c.offence ≠ .notListed → c.restored = true)

/-- KZ čl. 121 st. 1 with čl. 119 st. 2 (`Bih1792.rehabilitationUnder`), read on claimants who meet every other condition of the right. Allowed: granting it. -/
def mayAcquire (r : Reading) : Norm Claimant Decision :=
  { source := (rehabilitationUnder r).source
    enacted := (rehabilitationUnder r).enacted
    scope := fun c => (rehabilitationUnder r).scope c.person ∧ OtherwiseEntitled c
    exceptions := (rehabilitationUnder r).exceptions.map fun e => { source := e.source, holds := fun c => e.holds c.person }
    deontic := .permission fun _ d => d = .accept }

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о допунским правима бранилаца и чланова њихових породица"
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 50 st. 1 tač. c" }

/-- 'Serious' in čl. 50 tač. c. -/
def serious : OpenTerm Claimant :=
  { term := "тежих кривичних дјела против уставног поретка Босне и Херцеговине, уставног поретка Федерације Босне и Херцеговине"
    source := cantonalSource
    decidedBy := "the city or municipal service that decides on the right (čl. 53 st. 1), under review on appeal and by a court"
    why := "neither the cantonal law nor the federal veterans' law says which of these offences are serious" }

/-- Cantonal čl. 50 tač. c (quoted above). Conditions: a final conviction, not deleted (KZ čl. 125 st. 7), for an offence of the list that is serious. Compliant: the right is not granted. -/
def cl50c : Norm Claimant Decision :=
  { source := cantonalSource
    scope := fun c => (Convicted c.person.sanction ∧ ¬ c.person.Deleted ∧ c.offence ≠ .notListed) ∧ serious.Holds c
    deontic := .duty fun _ d => d = .shutOut }

/-- Six years for espionage, served eleven years ago; a pardon ended the legal consequences and the federal rights are open again. -/
def witness : Claimant := ⟨afterPrison .veteransRights, .espionage, true, true⟩

/-- Whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) (h : Determined [serious] witness) :
    GenuineConflict (mayAcquire ⟨isConsequence, true⟩) cl50c := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, rfl, fun _ => rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨⟨by simp [Convicted, witness, afterPrison], afterPrison_not_deleted .veteransRights, fun h => Offence.noConfusion h⟩, h _ (List.Mem.head _)⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro e he
  simp only [mayAcquire, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- The witness in words: a war invalid was sentenced to six years of prison for espionage and served the sentence eleven years ago, with no later conviction. A pardon ended the legal consequences of the conviction and did not delete it, so
the rights of the federal veterans' law are open again. The person claims a cantonal supplementary right. The conviction is deleted only after 15 years, so čl. 50 tač. c bars them; under KZ čl. 119 st. 2 every ban from the conviction is over and
čl. 121 st. 1 lets them acquire every right. -/
theorem conflict (h : Determined [serious] witness) : GenuineConflict (mayAcquire taken) cl50c :=
  conflict_on_either_reading true h

/-! ## Controls -/

/-- Without an amnesty or a pardon the federal veterans' law already closes the rights the cantonal ones are added to: nothing collides. -/
theorem no_collision_without_restoration (r : Reading) (c : Claimant) (h : c.restored = false) : ¬ Collide (mayAcquire r) cl50c c :=
  fun hc => Bool.noConfusion (h.symm.trans (hc.1.1.2.2 hc.2.1.1.1.2.2))

/-- Within ten years after prison the bar is a legal consequence KZ allows, unless it was ended. -/
theorem no_collision_within_ten_years (c : Claimant) (ht : ∀ t, c.person.monthsSince = some t → t ≤ 120)
    (hcourt : c.person.consequenceEndedByCourt = false) : ¬ Collide (mayAcquire taken) cl50c c :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun c => (byConsequence taken).holds c.person }
    (by simp [mayAcquire, rehabilitationUnder]) ⟨rfl, hf.1.1.2.1, ht, hb.1.1.2.1, hcourt⟩

/-- If KZ did not speak to conditions set by cantonal laws, nothing would collide. -/
theorem no_collision_if_not_addressed (b : Bool) (c : Claimant) : ¬ Collide (mayAcquire ⟨b, false⟩) cl50c c :=
  fun hc => Bool.false_ne_true hc.1.1.1.1

end BihLaw.Findings.Bih4399
