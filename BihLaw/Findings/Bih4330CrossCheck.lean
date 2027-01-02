import BihLaw.Defeasible

/-!
# BIH-4330, cross-check (MH-3961)

Second formalization, written from the claim and the articles' text only.

Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, čl. 106:
st. 4 "… pod okolnostima propisanim članom 101. Kantonalnog zakona, pravo na novčanu pomoć može ostvariti i otac djeteta
ukoliko nije u radnom odnosu, kao i nezaposleni hranitelj."; st. 5 "Korištenje prava hranitelja na novčanu pomoć iz stava
(1) ovog člana isključuje pravo na naknadu za izdržavanje hranjenika za period korištenja prava na novčanu pomoć."
Čl. 101, the circumstances: the mother has died, has left the child, or is prevented for justified reasons.

FBiH Zakon o hraniteljstvu čl. 34: st. 3 "Iznos mjesečne naknade za izdržavanje hranjenika za tradicionalno hraniteljstvo
iznosi najmanje 30% a za specijalizovano najmanje 50% od osnovice iz stava (2) ovog člana."; st. 5 "Naknada za izdržavanje
hranjenika obračunava se prvim danom smještaja i prestaje sa posljednjim danom smještaja hranjenika, a pri izračunu se
smatra da mjesec ima 30 dana." The base (st. 2) is the average net pay in the Federation in the year before.

The ministry of the canton always makes the payment (čl. 35 st. 3), whoever bears the cost in the end (st. 1, 2, 4). The
cantons had to bring their rules into line before the law began to apply (čl. 60), and the canton's own čl. 47 st. 2 gives
the carer this payment 'u skladu sa Zakonom o hraniteljstvu'.
-/

namespace BihLaw.Findings.Bih4330CrossCheck

/-- The two kinds of foster care čl. 34 st. 3 sets a minimum for. -/
inductive Care where
  | traditional
  | specialised
  deriving DecidableEq

/-- The least percentage of the base (čl. 34 st. 3). -/
def Care.percent : Care → Nat
  | .traditional => 30
  | .specialised => 50

/-- One calculation month of 30 days in the placement of an infant with a foster carer in the Canton. -/
structure Situation where
  /-- The centre placed the child by its decision and a contract of foster care is in force (čl. 2 a, e, i). -/
  placed : Bool
  care : Care
  /-- Average net pay in the Federation in the year before, in fening (čl. 34 st. 2). -/
  base : Nat
  /-- Days of the month (of 30) on which the child is in the placement. -/
  daysPlaced : Nat
  carerEmployed : Bool
  /-- The circumstances of cantonal čl. 101. -/
  motherDied : Bool
  motherLeftChild : Bool
  /-- The mother is prevented for a reason accepted as justified. -/
  motherPrevented : Bool
  monthsSinceBirth : Nat
  /-- The carer uses the cash aid of čl. 106 st. 1 for the whole month. -/
  carerUsesAid : Bool

def Situation.circumstances (s : Situation) : Prop :=
  s.motherDied = true ∨ s.motherLeftChild = true ∨ s.motherPrevented = true

def cantonSource : Source where
  jurisdiction := .canton "Zeničko-dobojski"
  rank := .law
  act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
  gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)"
  article := "čl. 106 st. 4, 5"

def fbihSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 19/17"
  article := "čl. 34 st. 3, 5"

/-- Federal duty. For each day of the placement the payment is due, at least the percentage of the base for the kind of
care, a month counted as 30 days. The conduct is the amount paid for the month, in fening. No article of the law takes the
payment away because the carer receives something else. -/
def maintenance : Norm Situation Nat where
  source := fbihSource
  scope := fun s => s.placed = true ∧ 0 < s.daysPlaced ∧ s.daysPlaced ≤ 30
  deontic := .duty fun s paid => s.care.percent * s.base * s.daysPlaced ≤ paid * 100 * 30

/-- Cantonal exclusion. Conditions: a foster carer with a placed child, not employed, the circumstances of čl. 101, within
twelve months of the birth (st. 1), who uses the aid. For that month nothing is paid for the child's maintenance. -/
def exclusion : Norm Situation Nat where
  source := cantonSource
  scope := fun s => s.placed = true ∧ s.carerEmployed = false ∧ s.circumstances ∧ s.monthsSinceBirth < 12 ∧
    s.carerUsesAid = true
  deontic := .duty fun _ paid => paid = 0

/-- An infant left by the mother, in ordinary foster care for the whole month with a carer without employment who uses the
cash aid. The base of 1.400 KM is an example: `collide_of` holds for every average pay above zero. -/
def witness : Situation where
  placed := true
  care := .traditional
  base := 140000
  daysPlaced := 30
  carerEmployed := false
  motherDied := false
  motherLeftChild := true
  motherPrevented := false
  monthsSinceBirth := 2
  carerUsesAid := true

theorem collide_of {s : Situation} (ha : exclusion.scope s) (hb : maintenance.scope s) (hbase : 0 < s.base) :
    Collide exclusion maintenance s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  intro paid ⟨h0, hmin⟩
  have hz : paid = 0 := h0
  have hm : s.care.percent * s.base * s.daysPlaced ≤ paid * 100 * 30 := hmin
  have hp : 0 < s.care.percent := by cases s.care <;> decide
  have : 0 < s.care.percent * s.base * s.daysPlaced := Nat.mul_pos (Nat.mul_pos hp hbase) hb.2.1
  rw [hz] at hm
  omega

theorem unsettled : ¬ Settled exclusion maintenance ∧ ¬ Settled maintenance exclusion :=
  unsettled_of_order_ne (by simp [exclusion, maintenance, fbihSource, cantonSource]) (fun h => h) (fun h => h)

/-- **The conflict.** For the witness's month the canton's law allows no maintenance payment and the federal law asks for
at least 420 KM. The laws are of different legal orders and neither gives way to the other in its text. -/
theorem conflict : GenuineConflict exclusion maintenance :=
  ⟨witness, collide_of ⟨rfl, rfl, Or.inr (Or.inl rfl), by decide, rfl⟩ ⟨rfl, by decide, by decide⟩ (by decide), unsettled⟩

/-! ## Controls -/

/-- A carer who does not use the aid: nothing collides. -/
theorem no_collision_without_aid {s : Situation} (h : s.carerUsesAid = false) : ¬ Collide exclusion maintenance s := by
  intro ⟨⟨⟨_, _, _, _, hu⟩, _⟩, _⟩
  rw [h] at hu
  cases hu

/-- The other reading: the cash aid stands in for the maintenance payment, so an aid at least as high meets the federal
minimum. The federal law has no such set-off. -/
def maintenanceMetByAid (aid : Nat) : Norm Situation Nat :=
  { maintenance with
    deontic := .duty fun s paid => s.care.percent * s.base * s.daysPlaced ≤ (paid + aid) * 100 * 30 }

/-- On that reading the aid of 1.000 KM (čl. 106 st. 1) removes the collision for the witness. -/
theorem no_collision_if_aid_counts : ¬ Collide exclusion (maintenanceMetByAid 100000) witness :=
  fun ⟨_, _, h⟩ => h 0 ⟨rfl, by decide⟩

end BihLaw.Findings.Bih4330CrossCheck
