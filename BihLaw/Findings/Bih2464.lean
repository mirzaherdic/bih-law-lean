import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2464 (rejected): private use of entrusted means and working time by staff of the Indirect Taxation Authority: a light breach (rulebook čl. 19 tač. l) and conduct contrary to the law (Zakon o Upravi za indirektno oporezivanje čl. 58 st. 2 tač. o)

Formalized in MH-1851. P = the rulebook (Službeni glasnik BiH 6/20), ZU = the law on the Authority (89/05).

* P čl. 19: 'Lakšom povredom službene dužnosti smatra se: … l) korištenje povjerenih sredstava i radnog vremena u privatne svrhe'.
* ZU čl. 36 st. 1: the employee has the duty to 'c) poštuje radno vrijeme i da ga koristi za izvršavanje svojih službenih dužnosti' and 'f) … tu
  imovinu i opremu ne koristi u privatne svrhe'. St. 2: a breach 'ima za posljedicu disciplinsku odgovornost', of no stated class.
* ZU čl. 58 st. 1: 'Lakše povrede službene dužnosti utvrđuju se Pravilnikom iz člana 57. ovog zakona.' St. 2: 'Teže povrede službene dužnosti su:
  … d) neopravdani izostanak s posla u trajanju dužem od dva dana u mjesecu; … o) drugo ponašanje suprotno odredbama ovog zakona.'

**Why the pair is settled.** Tač. o names no conduct of its own; it is the residual item. Čl. 36 st. 1 makes nearly every duty of the staff a duty under this
law. Taken to the letter, tač. o would make every breach of them serious: an absence of one day too, though tač. d starts the serious ones above two days
(`literal_swallows_threshold`), and the light breaches that st. 1 has the rulebook lay down would have no case left under čl. 36. So st. 1 is read as what it
says: the light breaches are for the rulebook, and tač. o gives way to it where the rulebook names the conduct (`yields`). This differs from the points that
name the conduct themselves, such as tač. b (BIH-2463).
-/

/-!
The rulebook's own čl. 20 tač. b ('neovlašteno korištenje povjerenih sredstava', serious) is a pair inside the rulebook, where čl. 19 tač. l is the special
rule (MH-1848); it is not decided here.
-/

namespace BihLaw.Findings.Bih2464

open BihLaw

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

def authorityLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- Conduct of an employee, by their own fault. -/
structure Conduct where
  /-- entrusted means used for private purposes (ZU čl. 36 st. 1 tač. f) -/
  privateMeans : Bool
  /-- working time used for private purposes (against ZU čl. 36 st. 1 tač. c) -/
  privateTime : Bool
  /-- days of unjustified absence in the month (also against ZU čl. 36 st. 1 tač. c) -/
  daysAbsent : Nat

/-- The class of the breach. -/
inductive Class where
  | light | serious
  deriving DecidableEq

/-- Contrary to ZU čl. 36 st. 1 tač. c or f. -/
def ContraryToLaw (c : Conduct) : Prop := c.privateMeans = true ∨ c.privateTime = true ∨ 0 < c.daysAbsent

/-- P čl. 19 tač. l (quoted above). The list joins means and working time by 'i'; either is taken to be enough, the wider reading and so the one with
the most collisions. -/
def lightPrivateUse : Norm Conduct Class :=
  { source := rulebook "čl. 19 tač. l"
    enacted := 20200205
    scope := fun c => c.privateMeans = true ∨ c.privateTime = true
    deontic := .duty fun _ k => k = .light }

/-- ZU čl. 58 st. 2 tač. o to the letter. `deferring`: with st. 1 of the same article, which leaves the light breaches to the rulebook. -/
def otherConduct (deferring : Bool) : Norm Conduct Class :=
  { source := authorityLaw "čl. 58 st. 2 tač. o"
    enacted := 20051224
    scope := ContraryToLaw
    yields := fun src => deferring = true ∧ src.act = (rulebook "").act
    deontic := .duty fun _ k => k = .serious }

/-- An official's private trip in the Authority's car during working time: the two class it differently. -/
theorem collide (d : Bool) : Collide lightPrivateUse (otherConduct d) ⟨true, true, 0⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    fun _ h => Class.noConfusion (h.1.symm.trans h.2)⟩

/-- ZU čl. 58 st. 1 leaves the light breaches to the rulebook: its class prevails and there is no defect. -/
theorem settled : Settled lightPrivateUse (otherConduct true) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior => exact hp.2 ⟨rfl, rfl⟩
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

theorem not_genuine : ¬ GenuineConflict lightPrivateUse (otherConduct true) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The reading not taken: without st. 1 the pair would be a genuine conflict. -/
theorem literal_reading_collides : GenuineConflict lightPrivateUse (otherConduct false) :=
  ⟨⟨true, true, 0⟩, collide false, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => Bool.noConfusion h.1)⟩

/-- Why it is not taken: to the letter tač. o makes any absence serious, also one that tač. d ('dužem od dva dana') leaves out. -/
theorem literal_swallows_threshold : ∃ c : Conduct, 0 < c.daysAbsent ∧ ¬ 2 < c.daysAbsent ∧ (otherConduct false).applies c :=
  ⟨⟨false, false, 1⟩, by decide, by decide, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr (by decide)))⟩

end BihLaw.Findings.Bih2464
