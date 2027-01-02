import BihLaw.Patterns.Numeric

/-!
# BIH-2850: fine on a registered legal person that does not report a harmful organism: 4.000 to 80.000 KM (čl. 84 st. 1 tač. h) vs 2.500 KM on the spot (čl. 85 st. 1 tač. a)

Formalized in MH-2012. State Zakon o zaštiti zdravlja bilja (Službeni glasnik BiH 23/03):
* čl. 84 st. 1 tač. h: 'Novčanom kaznom u iznosu od 4.000 KM do 80.000 KM kaznit će se pravno lice, ako: … ponaša se suprotno članu 22. stav 1.'
* čl. 22 st. 1 tač. e: 'Lica koja su obavezna upisati se u registar, između ostalog, moraju: … bez odgađanja obavijestiti nadležnog inspektora o svakoj neobičnoj pojavi i pojavi štetnih organizama, simptoma …'
* čl. 85 st. 1 tač. a: 'Pravno lice kažnjava se novčanom kaznom od 2.500 KM, koja će biti određena na licu mjesta ako: … ponaša se suprotno … članu 6. st. 1., 2. i4.'
* čl. 6 st. 2: 'Vlasnici moraju odmah obavijestiti nadležnog inspektora … o svim novim i iznenadnim pojavama štetnih organizama s listi I. A i II. A.' Čl. 3 tač. 21: an owner is whoever holds, grows, processes, sells or otherwise uses the plants.

**The fine on the spot is a penalty of its own, not a way of collecting the other.** Čl. 85 says 'kažnjava se novčanom kaznom od 2.500 KM' and fixes its amount; it lists its own misdemeanours, and no provision is named in both
čl. 84 and čl. 85; čl. 81 tač. 17 has the inspector fix such fines 'za slučajeve određene ovim zakonom'. So the inspector is not given a choice of the cheaper way for a misdemeanour of čl. 84. An inference from the lists; the same is said of
the veterinary law in `BihLaw/Findings/Bih2853.lean`. Otherwise nothing collides (`no_collision_if_each_binds_its_own`).

**One misdemeanour.** One omission of one person about one outbreak breaks one duty, to tell the inspector at once, which the law states twice. Čl. 21 of the state Zakon o prekršajima, which fixes a fine for each of several misdemeanours, then has
nothing to join (`docs/method/conflicts--fines-and-penalties.md`, "Two fine ranges for one act"). The same control shows what follows if they are two.

**Registered persons stay under čl. 6.** Čl. 22 lists what they must do 'između ostalog', and čl. 6 leaves no owner out. If čl. 22 took them out of čl. 6, nothing would collide (`no_collision_if_registered_left_out`).

**Priority.** One act. Čl. 84 with 22 is narrower by the person, čl. 85 with 6 by the organism (new and sudden outbreaks of Lista I. A and II. A only): the conditions cross. 'Pojava štetnih organizama' in čl. 22 is a class and is compared
whole. Were only the listed organisms compared, čl. 84 would be special and prevail (`settled_if_listed_alone`).

The situation is an offender without mitigating circumstances: the misdemeanour law the court applies (state Zakon o prekršajima čl. 8 st. 2) may let a fine go below the lowest amount.
-/

namespace BihLaw.Findings.Bih2850

open BihLaw BihLaw.Patterns

/-- A legal person did not tell the inspector of an organism on its plants; no mitigating circumstances. -/
structure Omission where
  /-- owner of the plants in the sense of čl. 3 tač. 21 -/
  owner : Bool
  /-- bound to be in the register (čl. 19 st. 2) -/
  registered : Bool
  /-- the organism is on Lista I. A or II. A -/
  listed : Bool
  /-- the outbreak is new and sudden -/
  newAndSudden : Bool
  deriving DecidableEq, Repr

abbrev Fine := Qty .fening

def zzzb (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti zdravlja bilja", gazette := "Službeni glasnik BiH 23/03", article }

/-- 'od 4.000 KM do 80.000 KM', both ends included. -/
def range : Band .fening := { lower := .atLeast (km 4000), upper := .atMost (km 80000) }

/-- Čl. 84 st. 1 tač. h with čl. 22 st. 1 tač. e (quoted above). Conditions: a legal person bound to be in the register did not report a harmful organism, of any kind. Compliant: a fine in the range. -/
def fine84 : Norm Omission Fine :=
  { source := zzzb "čl. 84 st. 1 tač. h"
    scope := fun s => s.registered = true
    deontic := .duty fun _ c => range.Contains c }

/-- Čl. 85 st. 1 tač. a with čl. 6 st. 2 (quoted above). Conditions: a legal person, owner, did not report a new and sudden outbreak of a listed organism. Compliant: a fine of exactly 2.500 KM. -/
def fine85 : Norm Omission Fine :=
  { source := zzzb "čl. 85 st. 1 tač. a"
    scope := fun s => s.owner = true ∧ s.listed = true ∧ s.newAndSudden = true
    deontic := .duty fun _ c => c = km 2500 }

/-- A nursery, a registered company, says nothing of a sudden outbreak of an organism of Lista I. A on its plants. -/
def witness : Omission := { owner := true, registered := true, listed := true, newAndSudden := true }

theorem fixed_outside_range : ¬ range.Contains (km 2500) := by decide

theorem collide : Collide fine84 fine85 witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ h => fixed_outside_range (h.2 ▸ h.1)⟩

/-- The witness in words: a nursery, a company bound to be in the register, grows the plants it owns and keeps silent about a sudden outbreak of an organism of Lista I. A. By čl. 84 its fine is at least 4.000 KM, by čl. 85 it is 2.500 KM.
No amount is both. A registered person silent about an organism on no list falls under čl. 84 alone, an owner who need not register under čl. 85 alone. -/
theorem conflict : GenuineConflict fine84 fine85 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with listed := false }) rfl (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := { witness with registered := false }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The article a fine is fixed under. -/
inductive Under where
  | art84
  | art85
  deriving DecidableEq, Repr

structure Fixing where
  under : Under
  amount : Fine
  deriving DecidableEq, Repr

/-- Each article bounds only the fine fixed under it: there are two misdemeanours, or the inspector chooses between two ways. -/
def own84 : Norm Omission Fixing :=
  { source := fine84.source, scope := fine84.scope, deontic := .duty fun _ c => c.under = .art84 → range.Contains c.amount }

def own85 : Norm Omission Fixing :=
  { source := fine85.source, scope := fine85.scope, deontic := .duty fun _ c => c.under = .art85 → c.amount = km 2500 }

theorem no_collision_if_each_binds_its_own (s : Omission) : ¬ Collide own84 own85 s :=
  fun hc => hc.2.2 ⟨.art85, km 2500⟩ ⟨fun h => Under.noConfusion h, fun _ => rfl⟩

/-- Čl. 85 kept to owners who need not register. -/
def fine85Unregistered : Norm Omission Fine :=
  { fine85 with scope := fun s => fine85.scope s ∧ s.registered = false }

theorem no_collision_if_registered_left_out (s : Omission) : ¬ Collide fine84 fine85Unregistered s :=
  fun hc => Bool.noConfusion (hc.1.1.symm.trans hc.2.1.1.2)

/-- Čl. 84 compared only for the owner's new and sudden outbreaks of listed organisms. -/
def fine84Listed : Norm Omission Fine :=
  { fine84 with scope := fun s => fine84.scope s ∧ fine85.scope s }

theorem settled_if_listed_alone : Settled fine84Listed fine85 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with registered := false }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2850
