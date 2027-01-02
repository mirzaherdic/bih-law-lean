import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2878: a laboratory the Federal Ministry has chosen carries out the special control of a veterinary medicine: it does so (FBiH Zakon o lijekovima koji se upotrebljavaju u veterinarstvu čl. 33 st. 2) vs reserved for the Office and the competent bodies (state Zakon o veterinarstvu u BiH čl. 52 st. 2)

Formalized in MH-2015. "ZLV": Zakon o lijekovima koji se upotrebljavaju u veterinarstvu (Službene novine Federacije BiH 15/98, 70/08). "ZVS": Zakon o veterinarstvu u Bosni i Hercegovini (Službeni glasnik BiH 34/02).

* ZLV čl. 33 st. 2: 'Posebnu kontrolu iz člana 32. st. 2. i 3. ovog zakona i vanrednu kontrolu iz stava 1. ovog člana obavljaju pravna lica koje odredi Ministarstvo.' Čl. 32 st. 2: the first batch of a new medicine, and every batch
  with antibiotics, hormones, sera, vaccines; st. 3: imported medicines; st. 4: not magistral ones.
* ZVS čl. 52 st. 2: 'Veterinarske djelatnosti, koje obavlja isključivo Ured, nadležni organi entiteta i Brčko Distrikta i za njih se koncesija prema ovom zakonu ne može dodijeliti, djelatnosti su iz člana 51. tač. … 15., …'
* ZVS čl. 51 tač. 15: 'kontrola efikasnosti i štetnosti lijekova'.

**The readings `conflict` rests on.**
1. The special control is a 'kontrola efikasnosti i štetnosti'. ZLV čl. 1 regulates 'ispitivanje i kontrola lijekova … naročito u pogledu kvaliteta, djelovanja i neškodljivosti', and čl. 31 defines control as checking the conditions of the law, among them
   composition, harmlessness and effect (čl. 8 st. 1 tač. 1). Both laws tell control from testing (ZLV part III and part V; ZVS čl. 51 tač. 14 'laboratorijska i klinička ispitivanja', not reserved, and tač. 15). So it is not tač. 14. An inference; were it
   about quality alone, nothing would collide (`no_collision_if_quality_only`). Čl. 32 st. 5 and 33 st. 1 do speak of quality: that is the main objection.
2. A laboratory chosen by the Ministry is not itself the 'nadležni organ'. 'Isključivo' keeps out everybody else, and the only way ZVS gives to pass the authority's powers on is čl. 77 st. 3: to the head of a national veterinary institute (NVI) below it. An
   institute with such a power is an exception (BIH-2852); the witness is another laboratory. If the Ministry were taken to control **through** whomever it chooses, nothing would collide (`no_collision_if_acts_for_ministry`). ZVS knows the
   'ovlaštena laboratorija' the entity body authorises (čl. 3 tač. 27, čl. 53), which speaks for that reading, but names it at no reserved activity.

**What collides.** ZLV has the chosen person do the control ('obavljaju'), ZVS forbids it that activity: two duties (`conflict`).

**Priority.** ZLV is older, its amendment 70/08 left čl. 33 alone, and čl. 64 promises alignment with a state law: an order to the legislator, no clause on which norm applies. Two legal orders: nothing settles the pair.
-/

namespace BihLaw.Findings.Bih2878

inductive Body where
  /-- The Office, or a competent body of an entity or of Brčko. -/
  | authority
  /-- A national veterinary institute. -/
  | institute
  /-- Any other legal person, such as a private or a university laboratory. -/
  | laboratory
  deriving DecidableEq, Repr

structure Case where
  body : Body
  /-- The Federal Ministry has chosen it for the control (ZLV čl. 33 st. 2). -/
  chosen : Bool
  /-- A first batch, a batch of a kind named in čl. 32 st. 2, or an imported medicine (st. 3). -/
  specialControlDue : Bool
  /-- A magistral medicine (ZLV čl. 32 st. 4). -/
  magistral : Bool
  /-- The control is about effect and harm, not about quality alone (ZVS čl. 51 tač. 15). -/
  effectAndHarm : Bool
  /-- The authority has passed its power on to the head of the institute below it (ZVS čl. 57 st. 1, čl. 77 st. 3). -/
  givenPower : Bool
  deriving DecidableEq, Repr

/-- Whether this body carries out the control. -/
abbrev Controls := Bool

def zlv (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lijekovima koji se upotrebljavaju u veterinarstvu", gazette := "Službene novine Federacije BiH 15/98, 70/08", article }

def zvs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article }

/-- ZLV čl. 33 st. 2 with čl. 32 st. 2, 3 (quoted above). Conditions encoded: a control that is due, a person the Ministry has chosen. Exception: magistral medicines. -/
def chosenControls : Norm Case Controls :=
  { source := zlv "čl. 33 st. 2"
    scope := fun s => s.specialControlDue = true ∧ s.chosen = true
    exceptions := [{ source := zlv "čl. 32 st. 4", holds := fun s => s.magistral = true }]
    deontic := .duty fun _ c => c = true }

/-- ZVS čl. 52 st. 2 with čl. 51 tač. 15 (quoted above). Conditions encoded: the reserved activity, a body that is no authority. Exception: an institute on a given power. -/
def reserved : Norm Case Controls :=
  { source := zvs "čl. 52 st. 2"
    enacted := 20021130
    scope := fun s => s.effectAndHarm = true ∧ s.body ≠ .authority
    exceptions := [{ source := zvs "čl. 57 st. 1, čl. 77 st. 3", holds := fun s => s.body = .institute ∧ s.givenPower = true }]
    deontic := .duty fun _ c => c = false }

/-- The Federal Ministry has chosen a university laboratory to control the first batch of a new vaccine, its effect and harmlessness included. -/
def witness : Case :=
  { body := .laboratory, chosen := true, specialControlDue := true, magistral := false, effectAndHarm := true, givenPower := false }

theorem both_apply : chosenControls.applies witness ∧ reserved.applies witness := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, fun e => Body.noConfusion e⟩, ?_⟩⟩ <;> simp [chosenControls, reserved, witness]

/-- By the FBiH law the laboratory carries out the control; by the state law only the Office and the competent bodies may. -/
theorem conflict : GenuineConflict chosenControls reserved :=
  ⟨witness, ⟨both_apply.1, both_apply.2, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: an institute that acts on a power given under ZVS čl. 77 st. 3 breaks nothing. -/
theorem no_collision_for_empowered_institute (s : Case) (h : s.body = .institute ∧ s.givenPower = true) : ¬ Collide chosenControls reserved s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) h

/-- Control: a control of quality alone is not reserved. -/
theorem no_collision_if_quality_only (s : Case) (h : s.effectAndHarm = false) : ¬ Collide chosenControls reserved s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

/-- The reading not taken: whoever the Ministry chooses does the Ministry's own control. -/
def reservedWithChosen : Norm Case Controls :=
  { reserved with exceptions := { source := zlv "čl. 33 st. 2", holds := fun s => s.chosen = true } :: reserved.exceptions }

theorem no_collision_if_acts_for_ministry (s : Case) : ¬ Collide chosenControls reservedWithChosen s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1.2

end BihLaw.Findings.Bih2878
