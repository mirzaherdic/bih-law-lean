import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1271: coefficient of a Tuzlanski police officer temporarily assigned to a post of a higher rank: that of the higher rank (TK čl. 8 st. 6) vs that of the rank held (FBiH čl. 31 st. 2)

Formalized in MH-976.

Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Službene novine Tuzlanskog kantona 16/22, 8/26; "TK"):
* čl. 8 st. 6: 'Izuzetno, ukoliko je policijski službenik privremeno raspoređen na radno mjesto za koje je propisan viši čin od onog
  koji policijski službenik ima, osnovna plaća tog policijskog službenika, za taj period se određuje tako što se osnovica za obračun
  plaće iz člana 6. ovog zakona pomnoži sa koeficijentom propisanim za čin i radno mjesto na koje je policijski službenik privremeno
  raspoređen.'
* čl. 10: ten ranks, each with its coefficient (6,95 to 2,70).

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: pay, coefficients and pay grades of the officers of the cantonal ministries 'utvrdit će se kantonalnim propisom koji
  će … biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona'. St. 2: 'Koeficijenti i platni razredi iz stava 1. ovog člana
  vezuju se za čin koji ima policijski službenik.'
* čl. 7 st. 1: 'Plaća policijskog službenika veže se uz njegov čin.'

**The reading of čl. 31 st. 2.** It is read as naming the rank whose coefficient an officer gets: the one the officer *has*.
* 'koji ima policijski službenik' speaks of the officer's own rank. TK čl. 8 st. 6 uses the same words for the rank held, against the
  rank of the post ('viši čin od onog koji policijski službenik ima').
* That the *table* goes by rank already follows from st. 1 with čl. 9; read as saying only that, st. 2 would add nothing.
* The federal law on police officers (27/05, 70/08, 44/11, 13/18) does the same where post and rank part: an officer assigned to a post
  of a lower rank 'zadržava svoj čin, plaću' (čl. 67 st. 4). It knows no assignment to a higher rank, and each post is to match the
  officer's rank (čl. 69 st. 6), so 'prema radnom mjestu i odgovarajućem platnom razredu' (FBiH pay law čl. 6 st. 2) names no other.
`compatible_if_table_only` shows that on the other reading (only the table must go by rank) nothing collides.

Modelling choices.
* Situation: a police officer of the canton with the rank held, the rank prescribed for the post, and whether the officer is there by
  temporary assignment. The officer keeps the rank held (TK Zakon o policijskim službenicima, 7/22, 17/23, 10/26, čl. 73 st. 5:
  'задржава свој чин, плату …, те разлике плате за радно мјесто за које је прописан виши чин'). That paragraph gives the
  difference in pay beside the officer's own salary, so the canton could pay it without touching the coefficient; the pay law does not.
* Conduct: the rank by whose coefficient the canton has the basic salary calculated. `coefficient_strict` shows that another rank
  is always another coefficient, so the amounts differ too.
* 'Izuzetno' in čl. 8 st. 6 is an exception to the canton's own rule (čl. 8 st. 1, 9 st. 1, 10); it cannot carve anything out of the
  federal law, which has no such exception for the canton. Two legal orders, no clause yields (`unsettled_of_order_ne`).
* Čl. 31 to 35 were upheld as a frame of principles (Constitutional Court of FBiH, U-36/11, as `corpus/` reports it). Whether that
  leaves room for a narrow temporary exception is not decided here; st. 2 itself has no words that leave any.
-/

namespace BihLaw.Findings.Bih1271

open BihLaw

/-- The ten ranks of TK čl. 10, lowest first. -/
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

/-- The order of the ranks (TK čl. 10; Zakon o policijskim službenicima TK čl. 75 st. 3). -/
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

/-- The coefficients of TK čl. 10 in hundredths; FBiH čl. 9 has the same for these ranks. -/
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

/-- A police officer of Tuzlanski kanton at work on a post. -/
structure Officer where
  /-- 'čin koji ima policijski službenik' -/
  holds : PoliceRank
  /-- the rank prescribed for the post -/
  post : PoliceRank
  /-- 'privremeno raspoređen' to that post -/
  temporary : Bool
  deriving Repr

/-- TK čl. 8 st. 6 (quoted above).

Conditions encoded: a temporary assignment; the post's prescribed rank is higher than the rank held. Compliant: the basic salary is
calculated with the coefficient of the post's rank. -/
def cantonal : Norm Officer PoliceRank :=
  { source :=
      { jurisdiction := .canton "Tuzlanski", rank := .law,
        act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
        gazette := "Službene novine Tuzlanskog kantona 16/22, 8/26", article := "čl. 8 st. 6" }
    enacted := 20220916
    scope := fun o => o.temporary = true ∧ o.holds.level < o.post.level
    deontic := .duty fun o r => r = o.post }

/-- FBiH čl. 31 st. 2 (quoted above).

Conditions encoded: a police officer of a cantonal ministry (the situation type). Compliant: the coefficient is that of the rank the
officer holds. -/
def federal : Norm Officer PoliceRank :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/10", article := "čl. 31 st. 2" }
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun o r => r = o.holds }

/-- The reading not taken: st. 2 asks only that the table of coefficients go by rank, which any rank's coefficient of čl. 10 meets. -/
def federalTableOnly : Norm Officer PoliceRank :=
  { federal with deontic := .duty fun _ _ => True }

/-- An inspektor temporarily assigned to a post for which the rank of viši inspektor is prescribed. -/
def witness : Officer := { holds := .inspektor, post := .visiInspektor, temporary := true }

/-- The two collide for every officer on such an assignment, whatever the ranks. -/
theorem collide_always (o : Officer) (ht : o.temporary = true) (hr : o.holds.level < o.post.level) :
    Collide cantonal federal o := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨ht, hr⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro r ⟨h₁, h₂⟩
  have e : o.post = o.holds := Eq.trans (Eq.symm h₁) h₂
  rw [e] at hr
  exact Nat.lt_irrefl _ hr

/-- The inspektor falls under čl. 8 st. 6 (temporary, higher rank) and, as an officer of a cantonal ministry, under čl. 31 st. 2. The
cantonal law orders the coefficient of a viši inspektor (4,30), the federal law that of the rank held (4,00). -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_always witness rfl (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A higher rank always has a higher coefficient: the two laws never lead to the same amount for such an officer. -/
theorem coefficient_strict (a b : PoliceRank) (h : a.level < b.level) : a.coefficient < b.coefficient := by
  revert h
  cases a <;> cases b <;> decide

/-- Control: an officer on a post of the rank held is outside čl. 8 st. 6. -/
theorem no_collision_own_rank (r : PoliceRank) (t : Bool) :
    ¬ Collide cantonal federal { holds := r, post := r, temporary := t } :=
  fun ⟨⟨⟨_, h⟩, _⟩, _⟩ => Nat.lt_irrefl _ h

/-- On the reading not taken nothing collides. -/
theorem compatible_if_table_only (o : Officer) : ¬ Collide cantonal federalTableOnly o :=
  fun ⟨_, _, h⟩ => h o.post ⟨rfl, trivial⟩

end BihLaw.Findings.Bih1271
