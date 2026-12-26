import BihLaw.Defeasible

/-!
# BIH-3122: a child living abroad whose parents were naturalised: acquires citizenship (Zakon o državljanstvu RS čl. 15 st. 1 tač. a, v) vs only with approved residence in BiH (Zakon o državljanstvu BiH čl. 11 st. 1)

Formalized in MH-2164. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14).

* RL čl. 15 st. 1: 'Dijete mlađe od 18 godina stiče državljanstvo Republike Srpske: a) ako su oba roditelja stekla državljanstvo Republike Srpske prirođenjem ili b) ako dijete
  ima odobren privremeni ili stalni boravak na teritoriji Republike Srpske, a jedan je roditelj stekao državljanstvo Republike Srpske prirođenjem ili v) ako je samo jedan roditelj
  stekao državljanstvo Republike Srpske prirođenjem, dok je drugi bez državljanstva ili nepoznatog državljanstva, a dijete je stalno nastanjeno u inostranstvu.' St. 2: a child
  of 14 must consent. Only tač. b asks for residence, so tač. a does not. 'Stiče', not 'može steći' as in čl. 11 and 12: the ministry has no choice.
* SL čl. 11 st. 1: 'Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije državljanstvo BiH naturalizacijom ako ono ima odobren
  privremeni ili stalni boravak na teritoriji Bosne i Hercegovine.' St. 2: a parent applies; a child over 14 consents.
* RL čl. 2 st. 1 and SL čl. 2 st. 1: a citizen of Republika Srpska is a citizen of BiH, so granting the one grants the other.

**Is residence a condition or only one way to a right?** SL čl. 5: the citizenship of BiH is acquired 'u skladu sa odredbama ovog zakona'. SL čl. 31 st. 2 leaves decisions under
čl. 11 to the entities, and čl. 32 st. 2 has the state ministry send them back where 'nisu ispunjeni uslovi iz čl. … 11.'. So the authority may grant only where a ground of SL
is met. The other reading, a right on residence with no word on the other children: `no_collision_if_only_a_right`.

**The other grounds of SL** (čl. 9, 10, 12 to 15, treaty; by descent čl. 6) are the field `otherGround`, an alternative in what SL requires. The witness has none: she is
ten (čl. 9 st. 1 a), unmarried (čl. 10), a citizen of China and no refugee, her parents neither (čl. 12), not of an emigrant family (čl. 13), and China has no such treaty in the corpus.
The witness of tač. v: the naturalised parent did not come under čl. 12 st. 1, else čl. 12 st. 2 would apply; that too asks for refugee status or approved temporary residence.
The evidence rulebook (86/14 čl. 2) speaks of proof of residence in general; it is a bylaw and adds no condition to tač. a.

**Priority.** Different legal orders, and no clause by which a rule of RL gives way. SL čl. 1 st. 2 ('Zakoni o državljanstvu koje donose entiteti moraju biti u
skladu sa Ustavom Bosne i Hercegovine i ovim zakonom') says what the entity law must be; it does not settle the clash.
-/

namespace BihLaw.Findings.Bih3122

inductive OtherParent where
  /-- Also naturalised in Republika Srpska. -/
  | naturalised
  /-- Without citizenship or of unknown citizenship. -/
  | stateless
  | otherForeigner
  deriving DecidableEq, Repr

/-- A foreign child, one parent of whom acquired the citizenship of Republika Srpska, and so of BiH, by naturalisation. An application is filed for the child. -/
structure Child where
  age : Nat
  otherParent : OtherParent
  /-- The child consents (needed from 14 on). -/
  consents : Bool
  /-- The child has approved temporary or permanent residence in BiH. -/
  residesInBiH : Bool
  /-- The child is permanently settled abroad. -/
  settledAbroad : Bool
  /-- The child meets the conditions of another ground of SL. -/
  otherGround : Bool
  deriving Repr

inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- RS law on citizenship ("RL"). -/
def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- RL čl. 15 st. 1 tač. a with st. 2. Conditions: under 18; both parents naturalised; consent from 14 on. Compliant: granted. -/
def bothParentsNorm : Norm Child Outcome :=
  { source := rsSource "čl. 15 st. 1 tač. a"
    scope := fun s => s.age < 18 ∧ s.otherParent = .naturalised ∧ (14 ≤ s.age → s.consents = true)
    deontic := .duty fun _ c => c = .granted }

/-- RL čl. 15 st. 1 tač. v with st. 2. Conditions: under 18; only one parent naturalised, the other stateless or of unknown citizenship; the child settled abroad; consent
from 14 on. Compliant: granted. -/
def settledAbroadNorm : Norm Child Outcome :=
  { source := rsSource "čl. 15 st. 1 tač. v"
    scope := fun s => s.age < 18 ∧ s.otherParent = .stateless ∧ s.settledAbroad = true ∧ (14 ≤ s.age → s.consents = true)
    deontic := .duty fun _ c => c = .granted }

/-- SL čl. 11 st. 1 with čl. 5 and 32 st. 2. Conditions: a foreign child under 18, a parent of whom acquired citizenship (the type). Compliant: granted only if the child
has approved residence in BiH, or meets another ground of SL. -/
def stateNorm : Norm Child Outcome :=
  { source := stateSource "čl. 11 st. 1"
    scope := fun s => s.age < 18
    deontic := .duty fun s c => c = .granted → s.residesInBiH = true ∨ s.otherGround = true }

/-- The reading not taken: SL čl. 11 st. 1 only gives a right to the child with residence. -/
def stateRight : Norm Child Outcome :=
  { source := stateSource "čl. 11 st. 1"
    scope := fun s => s.age < 18 ∧ s.residesInBiH = true
    deontic := .permission fun _ c => c = .granted }

def witness : Child :=
  { age := 10, otherParent := .naturalised, consents := false, residesInBiH := false, settledAbroad := true, otherGround := false }

theorem clash {s : Child} (hr : s.residesInBiH = false) (ho : s.otherGround = false) (c : Outcome) :
    ¬ (c = .granted ∧ (c = .granted → s.residesInBiH = true ∨ s.otherGround = true)) := by
  intro ⟨h1, h2⟩
  have h := h2 h1
  simp [hr, ho] at h

/-- The witness in words: a couple from China was naturalised in Banja Luka; their ten-year-old daughter, a citizen of China, lives in China with her grandmother and has no
permit to stay in BiH. By RL she acquires the citizenship because both parents were naturalised; by SL it may not be granted without residence. -/
theorem conflict : GenuineConflict bothParentsNorm stateNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl (show 10 < 18 by decide), clash rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Tač. v: the same child, where the other parent is without citizenship. -/
theorem conflict_settled_abroad : GenuineConflict settledAbroadNorm stateNorm :=
  ⟨{ witness with otherParent := .stateless },
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl (show 10 < 18 by decide), clash rfl rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: a child with approved residence in BiH, or with another ground, may be granted citizenship under both laws. -/
theorem no_collision_if_ground (s : Child) (h : s.residesInBiH = true ∨ s.otherGround = true) :
    ¬ Collide bothParentsNorm stateNorm s ∧ ¬ Collide settledAbroadNorm stateNorm s :=
  ⟨fun hc => hc.2.2 .granted ⟨rfl, fun _ => h⟩, fun hc => hc.2.2 .granted ⟨rfl, fun _ => h⟩⟩

/-- Control, the reading not taken: if SL only gives a right to children with residence and forbids nothing for the others, nothing collides. -/
theorem no_collision_if_only_a_right (s : Child) : ¬ Collide stateRight bothParentsNorm s ∧ ¬ Collide stateRight settledAbroadNorm s := by
  constructor <;> exact fun ⟨_, _, _, hp, hn⟩ => hn hp

end BihLaw.Findings.Bih3122
