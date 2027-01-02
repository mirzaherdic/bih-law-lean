import BihLaw.Defeasible

/-!
# BIH-4450: a newborn of uninsured parents in Kanton 10, insured from the request or from birth

* N: Kanton 10, Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi (10/25, 2/26). Čl. 9 st. 1, under the
  heading '(Početak i prestanak prava)': 'Za korisnike prava, koji ispunjavaju uvjete za ostvarivanjem prava iz ovog naputka, pravo se ostvaruje od dana
  podnošenja zahtjeva, odnosno pokretanja postupka po službenoj dužnosti.' Čl. 1 item 2: 'djeca predškolskog uzrasta do početka redovitog školovanja'.
* ZZO: FBiH Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11, 36/18, 61/22). Čl. 19 item 13a: insured are 'djeca od rođenja, kao i djeca za vrijeme
  redovnog školovanja …, koja su državljani Bosne i Hercegovine sa prebivalištem na teritoriji Federacije, a nisu zdravstveno osigurana kao članovi porodice
  osiguranika'. Čl. 86 st. 1 item 7a: the canton's body for social and child protection owes the contribution 'za djecu od rođenja do polaska u osnovnu školu
  koja nisu osigurana po drugom osnovu'.

**The first day.** The ZZO makes the child an insured person 'od rođenja' and has the canton pay from then on. Even if the words only mark the age group, a
child belongs to the group on the day of birth, and the law asks for no request. N starts the right on a later day.

**Readings no words decide.** N's 'pravo se ostvaruje' may speak of using the right and not of the day the insurance begins: ZZO čl. 53 st. 1 has the same verb
('Pravo … može ostvarivati samo lice kome je utvrđeno svojstvo osiguranog lica'). Then the child is insured from birth and uses the insurance from the request
(`apart_if_only_exercise`). Against it stand the heading ('Početak') and the contribution, which N has paid only for users 'kojima je priznato pravo' (čl. 13
st. 1). Or the ZZO may say who is insured and leave the first day open (`apart_if_first_day_open`).

**Priority.** Two legal orders; neither text gives way.
-/

namespace BihLaw.Findings.Bih4450

open BihLaw

/-- A child not yet at school. Days are counted from the birth (day 0). -/
structure Child where
  citizenOfBiH : Bool
  residentInFederation : Bool
  /-- Insured as a member of an insured person's family, or otherwise. -/
  insuredOtherwise : Bool
  /-- The day of the request, or of the start of the procedure ex officio. -/
  requestDay : Nat
  deriving Repr

/-- The days set for the child. -/
structure Cover where
  /-- The first day on which the child is insured and the contribution is owed. -/
  insuredFrom : Nat
  /-- The first day on which the insurance can be used. -/
  usedFrom : Nat
  deriving Repr

/-- N čl. 9 st. 1 with čl. 1 item 2 and 4 st. 2 (quoted above). Conditions: a preschool child with no other insurance who meets the conditions. Compliant: the
insurance starts on the day of the request. -/
def fromRequest : Norm Child Cover :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw
        act := "Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi u Hercegbosanskoj županiji"
        gazette := "Narodne novine Hercegbosanske županije 10/25, 2/26", article := "čl. 9 st. 1" }
    enacted := 20251127
    scope := fun c => c.residentInFederation = true ∧ c.insuredOtherwise = false
    deontic := .duty fun c k => k.insuredFrom = c.requestDay }

/-- ZZO čl. 19 item 13a with čl. 86 st. 1 item 7a (quoted above). Conditions: a citizen of BiH resident in the Federation and not insured otherwise. Compliant:
the child is insured from birth. -/
def fromBirth : Norm Child Cover :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 19 tač. 13a, čl. 86 st. 1 tač. 7a" }
    scope := fun c => c.citizenOfBiH = true ∧ c.residentInFederation = true ∧ c.insuredOtherwise = false
    deontic := .duty fun _ k => k.insuredFrom = 0 }

theorem unsettled : ¬ Settled fromRequest fromBirth ∧ ¬ Settled fromBirth fromRequest :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The two collide for every child under both whose request comes after the day of birth. -/
theorem collide {c : Child} (ha : fromRequest.scope c) (hb : fromBirth.scope c) (hl : 0 < c.requestDay) : Collide fromRequest fromBirth c :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ ⟨h1, h2⟩ => Nat.ne_of_gt hl (h1.symm.trans h2)⟩

/-- A child, citizen of BiH and resident in Livno, is born on 1 March and treated in hospital; the uninsured parents file the request on 20 March. -/
def witness : Child := { citizenOfBiH := true, residentInFederation := true, insuredOtherwise := false, requestDay := 19 }

/-- N insures the child from 20 March, the ZZO from 1 March. -/
theorem conflict : GenuineConflict fromRequest fromBirth :=
  ⟨witness, collide ⟨rfl, rfl⟩ ⟨rfl, rfl, rfl⟩ (by decide), unsettled⟩

/-! ## Other readings and controls -/

/-- N čl. 9 st. 1 if it spoke only of the day from which the right is used. -/
def useFromRequest : Norm Child Cover :=
  { fromRequest with deontic := .duty fun c k => k.usedFrom = c.requestDay }

/-- Then a child insured from birth who uses the insurance from the request honours both. -/
theorem apart_if_only_exercise (c : Child) : ¬ Collide useFromRequest fromBirth c :=
  fun ⟨_, _, h⟩ => h { insuredFrom := 0, usedFrom := c.requestDay } ⟨rfl, rfl⟩

/-- The ZZO if it said who is insured and left the first day to lower rules. -/
def firstDayOpen : Norm Child Cover :=
  { fromBirth with deontic := .duty fun _ _ => True }

/-- Then nothing collides. -/
theorem apart_if_first_day_open (c : Child) : ¬ Collide fromRequest firstDayOpen c :=
  fun ⟨_, _, h⟩ => h { insuredFrom := c.requestDay, usedFrom := c.requestDay } ⟨rfl, trivial⟩

/-- Control: a request on the day of birth. -/
theorem apart_if_requested_at_birth (c : Child) (h0 : c.requestDay = 0) : ¬ Collide fromRequest fromBirth c :=
  fun ⟨_, _, h⟩ => h { insuredFrom := 0, usedFrom := 0 } ⟨h0.symm, rfl⟩

end BihLaw.Findings.Bih4450
