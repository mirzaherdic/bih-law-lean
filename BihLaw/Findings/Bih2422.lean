import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2422: coefficient of a Bosansko-podrinjski police officer doing the work of a post for the next higher rank: that of the higher rank (decree čl. 7 st. 5) vs that of the rank held (FBiH čl. 31 st. 2)

Formalized in MH-1833, in line with the certified twins BIH-1271 (Tuzlanski kanton) and BIH-1434 (Kanton 10).

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"):
* čl. 7 st. 5: 'Izuzetno od stava (1) ovog člana, osnovnu plaću policijskog službenika koji po osnovu naredbe policijskog komesara … odnosno internog
  premještaja obavlja poslove radnog mjesta za koje je potreban neposredno viši čin u odnosu na čin koji mu je dodijeljen, čini osnovica i bod iz
  člana 6. ove Uredbe pomnožena sa vrijednosti koeficijenta platnog razreda u koji je razvrstan neposredno viši čin.'
* čl. 8: ten ranks, each with its coefficient (6,95 to 2,70).

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: pay, coefficients and pay grades of the officers of the cantonal ministries 'utvrdit će se kantonalnim propisom koji će … biti usklađen
  sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona'. St. 2: 'Koeficijenti i platni razredi iz stava 1. ovog člana vezuju se za čin koji ima policijski
  službenik.'
* čl. 7 st. 1: 'Plaća policijskog službenika veže se uz njegov čin.'

**The reading of čl. 31 st. 2.** As in the twins, it names the rank whose coefficient an officer gets: the one the officer *has*. The decree uses the same
contrast ('čin koji mu je dodijeljen' against 'neposredno viši čin'); that the *table* goes by rank already follows from st. 1 with čl. 9.
`compatible_if_table_only` shows that on the other reading nothing collides. St. 2 is a rule of its own and does not depend on what 'usklađen' in st. 1
asks (the open term of BIH-2420 and BIH-2421).

**The difference in pay.** The canton's Zakon o policijskim službenicima (čl. 71 st. 5, 72 st. 3) lets such an officer keep 'svoj čin, plaću' and gives 'pravo na
razliku plaće'. That difference can be paid beside the officer's own salary without touching the coefficient. The decree does not do so: it makes the higher
coefficient a factor of the basic salary itself.

Modelling choices.
* Situation: a police officer of the canton, the rank held, the rank needed for the post whose work is done, and the ground for doing it.
* Conduct: the rank by whose coefficient the basic salary is calculated. `coefficient_strict` shows that another rank is always another coefficient.
* 'Izuzetno od stava (1) ovog člana' is an exception to the canton's own rule and carves nothing out of the federal law, which has none for such work.
* Čl. 7 st. 6 (the head of a sector who exercises the commissioner's powers) is the same shape and is left out.
* Whether the 'frame of principles' of U-36/11 leaves room for a narrow temporary exception is not decided here; st. 2 has no words that leave any.
-/

namespace BihLaw.Findings.Bih2422

open BihLaw

/-- The ten ranks of decree čl. 2 st. 2 and 8, lowest first. -/
inductive PoliceRank where
  | policajac
  | starijiPolicajac
  | narednik
  | starijiNarednik
  | mladjiInspektor
  | inspektor
  | visiInspektor
  | samostalniInspektor
  | glavniInspektor
  | generalniInspektor
  deriving DecidableEq, Repr

/-- The order of the ranks (decree čl. 2 st. 2, 3 st. 1, 8). -/
def PoliceRank.level : PoliceRank → Nat
  | .policajac => 1
  | .starijiPolicajac => 2
  | .narednik => 3
  | .starijiNarednik => 4
  | .mladjiInspektor => 5
  | .inspektor => 6
  | .visiInspektor => 7
  | .samostalniInspektor => 8
  | .glavniInspektor => 9
  | .generalniInspektor => 10

/-- The coefficients of decree čl. 8 in hundredths; FBiH čl. 9 has the same for these ranks. -/
def PoliceRank.coefficient : PoliceRank → Nat
  | .policajac => 270
  | .starijiPolicajac => 290
  | .narednik => 310
  | .starijiNarednik => 330
  | .mladjiInspektor => 360
  | .inspektor => 400
  | .visiInspektor => 430
  | .samostalniInspektor => 490
  | .glavniInspektor => 590
  | .generalniInspektor => 695

/-- Why the officer does the work of the post. -/
inductive Assignment where
  /-- the regular post -/
  | regular
  /-- 'po osnovu naredbe policijskog komesara' -/
  | commissionersOrder
  /-- 'internog premještaja' -/
  | internalTransfer
  deriving DecidableEq, Repr

/-- A police officer of the canton at work. -/
structure Officer where
  /-- 'čin koji mu je dodijeljen', 'čin koji ima policijski službenik' -/
  holds : PoliceRank
  /-- the rank needed for the post whose work the officer does -/
  post : PoliceRank
  assignment : Assignment
  deriving Repr

/-- Decree čl. 7 st. 5 (quoted above).

Conditions encoded: the work is done on the commissioner's order or by internal transfer; the post needs the rank directly above the one held. Compliant:
the basic salary is calculated with the coefficient of that higher rank. -/
def cantonal : Norm Officer PoliceRank :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
                act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article := "čl. 7 st. 5" }
    enacted := 20220716
    scope := fun o => o.assignment ≠ .regular ∧ o.post.level = o.holds.level + 1
    deontic := .duty fun o r => r = o.post }

/-- FBiH čl. 31 st. 2 (quoted above).

Conditions encoded: a police officer of a cantonal ministry (the situation type). Compliant: the coefficient is that of the rank the officer holds. -/
def federal : Norm Officer PoliceRank :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 45/10", article := "čl. 31 st. 2" }
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun o r => r = o.holds }

/-- The reading not taken: st. 2 asks only that the table of coefficients go by rank, which any rank's coefficient of čl. 8 meets. -/
def federalTableOnly : Norm Officer PoliceRank :=
  { federal with deontic := .duty fun _ _ => True }

/-- An inspektor ordered to do the work of a post for a viši inspektor. -/
def witness : Officer := { holds := .inspektor, post := .visiInspektor, assignment := .commissionersOrder }

/-- The two collide for every officer under čl. 7 st. 5, whatever the ranks. -/
theorem collide_always (o : Officer) (h : cantonal.scope o) : Collide cantonal federal o := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro r ⟨h₁, h₂⟩
  have e : o.post = o.holds := Eq.trans (Eq.symm h₁) h₂
  have hl : o.post.level = o.holds.level + 1 := h.2
  rw [e] at hl
  omega

/-- The inspektor falls under čl. 7 st. 5 (order, next higher rank) and, as an officer of a cantonal ministry, under čl. 31 st. 2. The decree orders the
coefficient of a viši inspektor (4,30), the federal law that of the rank held (4,00). -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_always witness ⟨by decide, by decide⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A higher rank always has a higher coefficient: the two rules never lead to the same amount for such an officer. -/
theorem coefficient_strict (a b : PoliceRank) (h : a.level < b.level) : a.coefficient < b.coefficient := by
  revert h
  cases a <;> cases b <;> decide

/-- Control: an officer on the work of the own rank is outside čl. 7 st. 5. -/
theorem no_collision_own_rank (r : PoliceRank) (a : Assignment) : ¬ Collide cantonal federal { holds := r, post := r, assignment := a } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  have h' : r.level = r.level + 1 := h
  omega

/-- On the reading not taken nothing collides. -/
theorem compatible_if_table_only (o : Officer) : ¬ Collide cantonal federalTableOnly o :=
  fun ⟨_, _, h⟩ => h o.post ⟨rfl, trivial⟩

end BihLaw.Findings.Bih2422
