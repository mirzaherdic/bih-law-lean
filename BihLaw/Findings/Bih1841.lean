import BihLaw.Defeasible

/-!
# BIH-1841: birth of a stillborn child, or of one who dies in the maternity ward: entered where the child was born (FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 78 st. 2), and where the mother has her registered residence (FBiH Zakon o matičnim knjigama čl. 13 st. 1)

Formalized in MH-1345. A ministry's instruction against the law it is issued under: Uputstvo o načinu vođenja matičnih knjiga (Službene novine
Federacije BiH 51/13; tač. 78 st. 2 added by 6/15, published 28. 1. 2015, in force the next day) and Zakon o matičnim knjigama (ZMK;
37/12; čl. 13 replaced by 80/14, published 1. 10. 2014, in force the next day).

* Tač. 78 st. 2: 'Za dijete iz stava 1. ove tačke, kao i novorođeno dijete koje umre dok se nalazi u zdravstvenoj ustanovi (porodilištu), upis u
  matičnu knjigu rođenih i matičnu knjigu umrlih tog djeteta vrši matična služba općine i grada prema mjestu u kojem je dijete rođeno.' St. 1: a
  child born dead.
* ZMK čl. 13 st. 1: 'Upis rođenja djeteta u matičnu knjigu rođenih obavlja matičar službe za matične knjige općine i grada u kojoj majka djeteta
  ima prijavljeno prebivalište, a ako nema prijavljeno prebivalište, upis se obavlja u matičnoj službi općine i grada u kojima je dijete rođeno …'

**The law has no exception for these children.** Čl. 13 st. 2 extends st. 1 to births outside a health institution and in a vehicle; čl. 15 st. 1
has the institution report a birth 'živo ili mrtvo'. Other places are named for children of foreigners (čl. 13 st. 3), foundlings
(čl. 18), adoption (čl. 19) and naturalized persons (čl. 20). Čl. 7 st. 2 leaves exceptions from the residence rule to 'ovim zakonom'.

**One entry.** A birth is entered once: a second entry in another municipality is annulled (čl. 51 st. 2). So the conduct is the municipality
that makes the entry of the birth, and two different municipalities exclude each other.

**Priority.** The ranks differ and no clause of the law gives way to the instruction, so nothing settles the pair.

**Not claimed**: the entry of the death (ZMK čl. 27 st. 2), for the texts read do not settle whether a newborn has a registered residence.

Modelling choices. Municipalities and cities of the Federation are numbers. `motherResidence` is the mother's registered residence in the Federation;
a residence in Republika Srpska or Brčko, whose registers this law does not govern, is outside the model (`none` means no registered residence).
Foundlings, adoption and naturalization are left out of the situations.
-/

namespace BihLaw.Findings.Bih1841

open BihLaw

/-- What became of the child before the birth is entered. -/
inductive Fate where
  | stillborn
  /-- born alive and died while in the health institution (maternity ward) -/
  | diedInMaternityWard
  | alive
  deriving DecidableEq, Repr

/-- A birth in the Federation, to be entered in the register of births. -/
structure Birth where
  /-- municipality or city where the child was born -/
  birthplace : Nat
  /-- municipality or city of the mother's registered residence, if she has one -/
  motherResidence : Option Nat
  /-- the child of foreigners or refugees, under ZMK čl. 13 st. 3 -/
  ofForeigners : Bool
  fate : Fate
  deriving Repr

/-- The entry of the birth. -/
structure Entry where
  /-- municipality or city whose registry service makes it -/
  madeBy : Nat
  deriving Repr

/-- Tač. 78 st. 2 with st. 1 (quoted above). Condition encoded: stillborn, or died in the maternity ward. Compliant: the entry is made where the child
was born. -/
def whereBorn : Norm Birth Entry :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
        gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article := "čl. 78 st. 2" }
    enacted := 20150129
    scope := fun b => b.fate = .stillborn ∨ b.fate = .diedInMaternityWard
    deontic := .duty fun b e => e.madeBy = b.birthplace }

/-- ZMK čl. 13 st. 1 (quoted above). Condition encoded: not a child under st. 3. Compliant: the entry is made in the municipality of the mother's
registered residence or, if she has none, where the child was born. -/
def whereMotherResides : Norm Birth Entry :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
        gazette := "Službene novine Federacije BiH 37/12, 80/14", article := "čl. 13 st. 1" }
    enacted := 20141002
    scope := fun b => b.ofForeigners = false
    deontic := .duty fun b e => e.madeBy = b.motherResidence.getD b.birthplace }

/-- Born in Tuzla (1) to a mother whose registered residence is in Gračanica (2); the child dies in the maternity ward the next day. -/
def witness : Birth :=
  { birthplace := 1, motherResidence := some 2, ofForeigners := false, fate := .diedInMaternityWard }

/-- The two collide whenever such a child is born outside the municipality of the mother's registered residence. -/
theorem collide (b : Birth) (m : Nat) (hf : b.fate = .stillborn ∨ b.fate = .diedInMaternityWard) (hd : b.ofForeigners = false)
    (hm : b.motherResidence = some m) (hne : m ≠ b.birthplace) : Collide whereBorn whereMotherResides b := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, Norm.applies_of_no_exceptions rfl hd, ?_⟩
  intro e ⟨h1, h2⟩
  have h2' : e.madeBy = b.motherResidence.getD b.birthplace := h2
  rw [hm] at h2'
  exact hne (h2'.symm.trans h1)

/-- The witness in words: a woman with registered residence in Gračanica gives birth in Tuzla, and the child dies in the maternity ward the next day.
The law has the registrar in Gračanica enter the birth; the instruction has the registry service in Tuzla enter it. -/
theorem conflict : GenuineConflict whereBorn whereMotherResides :=
  ⟨witness, collide witness 2 (Or.inr rfl) rfl rfl (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: nothing collides when the mother resides where the child was born. -/
theorem apart_at_residence (b : Birth) (h : b.motherResidence = some b.birthplace) : ¬ Collide whereBorn whereMotherResides b :=
  fun ⟨_, _, hc⟩ => hc ⟨b.birthplace⟩ ⟨rfl, show b.birthplace = b.motherResidence.getD b.birthplace by rw [h]; rfl⟩

/-- Control: nothing collides when the mother has no registered residence. -/
theorem apart_without_residence (b : Birth) (h : b.motherResidence = none) : ¬ Collide whereBorn whereMotherResides b :=
  fun ⟨_, _, hc⟩ => hc ⟨b.birthplace⟩ ⟨rfl, show b.birthplace = b.motherResidence.getD b.birthplace by rw [h]; rfl⟩

end BihLaw.Findings.Bih1841
