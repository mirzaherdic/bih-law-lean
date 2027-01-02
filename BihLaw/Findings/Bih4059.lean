import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4059: a group stays in a place closed by an epidemic order (Kanton 10 Zakon o javnom redu i miru čl. 33): at most 600 KM (st. 3) vs at least 800 KM (st. 5 with st. 2)

Formalized in MH-3548, on the shape of BIH-2799 and BIH-2800.

**The law**: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23, with the correction 7/23 applied in `corpus/`.
* čl. 33 st. 2: 'Tko ne postupi po naredbi ili rješenju nadležnog tijela u svezi sa ograničenjem ili zabranom kretanja ili zadržavanja osoba na određenim javnim
  mjestima ili područjima, ili tko se ne udalji iz skupine koju je ovlaštena službena osoba upozorila da se raziđe, kaznit će se novčanom kaznom u iznosu od
  400,00 KM do 600,00 KM.'
* st. 3: 'Tko ne postupi po naredbi, odluci ili rješenju nadležnog tijela u svezi sa propisanim mjerama zaštite stanovništva od zaraznih bolesti kaznit će se
  novčanom kaznom u iznosu od 400,00 KM do 600,00 KM.'
* st. 5: 'Tko prekršaj iz stavka (2) ovog članka počini u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja
  identiteta, kaznit će se novčanom kaznom u iznosu od 800,00 do 1.200,00 KM.'
* st. 6, 7: a fine of their own, for the offence of st. 3, for a legal person or craftsman and for a responsible person.
* st. 8: the police control the carrying out of the orders 'iz stavaka (2) i (3)', named side by side.
* čl. 2 st. 1 tač. l: 'Grupa ljudi' are 'tri ili više osoba koje zajednički počine prekršaj'.

**The federal law**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25 ("ZP"). Čl. 19: with mitigating circumstances the fine may go below the least
one laid down, not below 30 KM (čl. 22 st. 4). Čl. 24 st. 1: where one or several acts are several misdemeanours, a fine is fixed for each. Čl. 40 st. 2, 41: no
fine under 16.

**One misdemeanour or two.** Read as one: each of the group breaks one command of one order by one act, staying in the place. Both paragraphs punish disobeying
an order of the authorities and differ only in which orders each reaches. An inference: `no_collision_if_two`.

**Specialis.** St. 5 is the special rule against st. 2. Against st. 3 the conditions cross: st. 3 also reaches epidemic orders that bar nobody from a place and a
person alone, st. 5 orders made for other reasons. They cross also if closures are compared apart from the other epidemic measures, since st. 3 has no group
(`conflict_if_closures_apart`). Nothing collides if st. 3 took every epidemic order out of st. 2, and so out of st. 5 (`not_genuine_if_epidemic_orders_out`).
For that: st. 4 and 5 give a group form to st. 1 and 2, and none to st. 3. Against it: st. 3 does not say so, and st. 8 names the orders of both side by side.

**What collides.** Two duties: no amount lies in both ranges. Without a group or mask nothing collides, since st. 2 and 3 have one range (`same_range_alone`).

**Left out.** A reprimand and a conditional sentence (ZP čl. 25, 27) are no fine; the witness gives no ground for the first, and the second still fixes the fine.
-/

namespace BihLaw.Findings.Bih4059

/-- As what the natural person broke the order. -/
inductive Role where
  | visitor
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost-obrt'. -/
  | craftsman
  /-- 'odgovorna osoba u pravnoj osobi'. -/
  | responsiblePerson
  deriving Repr, DecidableEq

/-- The form of the act that was not obeyed. -/
inductive Form where
  /-- 'naredba' -/
  | order
  /-- 'odluka' -/
  | decision
  /-- 'rješenje' -/
  | ruling
  deriving Repr, DecidableEq

/-- The act of an authority that was not obeyed. -/
structure Act where
  form : Form
  /-- Issued by the 'nadležno tijelo'. -/
  competent : Bool
  /-- It limits or bans movement or staying in certain public places or areas. -/
  barsPlace : Bool
  /-- It concerns prescribed measures to protect the population from infectious diseases. -/
  epidemicMeasure : Bool
  deriving Repr

/-- A misdemeanour court dealing with a natural person. -/
structure Situation where
  role : Role
  age : Nat
  act : Act
  /-- The person did not obey the act. -/
  disobeyed : Bool
  /-- The person did not leave a group an official had told to disperse (st. 2, second case). -/
  stayedInDispersedGroup : Bool
  /-- How many persons committed the offence together, this one included. -/
  together : Nat
  /-- Masked to hide the identity. -/
  masked : Bool
  atFault : Bool
  /-- The conditions of ZP čl. 19 for a milder fine are met. -/
  mitigated : Bool
  deriving Repr

/-- A fine in KM within a range; with mitigation (ZP čl. 19) also below it, from 30 KM. -/
def Within (lo hi : Nat) (mitigated : Bool) (fine : Nat) : Prop :=
  (lo ≤ fine ∧ fine ≤ hi) ∨ (mitigated = true ∧ 30 ≤ fine ∧ fine ≤ hi)

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- The offence of st. 2 (quoted above), by a person who may be fined. -/
def st2Scope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧
    ((s.act.competent = true ∧ (s.act.form = .order ∨ s.act.form = .ruling) ∧ s.act.barsPlace = true ∧ s.disobeyed = true) ∨
      s.stayedInDispersedGroup = true)

/-- The offence of st. 3 (quoted above), by a person who may be fined. -/
def epidemicScope (s : Situation) : Prop :=
  16 ≤ s.age ∧ s.atFault = true ∧ s.act.competent = true ∧ s.act.epidemicMeasure = true ∧ s.disobeyed = true

/-- St. 5: in a group of three or more (čl. 2 st. 1 tač. l), or masked. -/
def graver (s : Situation) : Prop := 3 ≤ s.together ∨ s.masked = true

/-- St. 6 and 7: a fine of their own for craftsmen and responsible persons. -/
def ownFine : Exception Situation :=
  { source := lawSource "čl. 33 st. 6, 7"
    holds := fun s => s.role = .craftsman ∨ s.role = .responsiblePerson }

/-- St. 3: 400 to 600 KM. -/
def epidemic : Norm Situation Nat :=
  { source := lawSource "čl. 33 st. 3"
    scope := epidemicScope
    exceptions := [ownFine]
    deontic := .duty fun s fine => Within 400 600 s.mitigated fine }

/-- St. 5 with st. 2: 800 to 1.200 KM. -/
def inGroup : Norm Situation Nat :=
  { source := lawSource "čl. 33 st. 5, st. 2"
    scope := fun s => st2Scope s ∧ graver s
    deontic := .duty fun s fine => Within 800 1200 s.mitigated fine }

/-- The competent authority closes the town park by an order against an epidemic; four adult friends meet and stay there, and one of them is before the court. -/
def park : Situation :=
  { role := .visitor, age := 30, act := { form := .order, competent := true, barsPlace := true, epidemicMeasure := true },
    disobeyed := true, stayedInDispersedGroup := false, together := 4, masked := false, atFault := true, mitigated := false }

/-- Four persons on a bridge closed because it may fall: st. 5 alone. -/
def bridge : Situation :=
  { park with act := { form := .order, competent := true, barsPlace := true, epidemicMeasure := false } }

/-- One person alone in the closed park: st. 3 and st. 2, not st. 5. -/
def alone : Situation := { park with together := 1 }

theorem park_epidemic : epidemic.applies park := by
  refine ⟨⟨by decide, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => simp [ownFine, park]
  | tail _ h => cases h

theorem park_inGroup : inGroup.applies park :=
  Norm.applies_of_no_exceptions rfl ⟨⟨by decide, rfl, Or.inl ⟨rfl, Or.inl rfl, rfl, rfl⟩⟩, Or.inl (by decide)⟩

/-- Without mitigation no fine lies in both ranges. -/
theorem no_shared_fine (fine : Nat) : ¬ (Within 400 600 false fine ∧ Within 800 1200 false fine) := by
  intro ⟨h₁, h₂⟩
  simp [Within] at h₁ h₂
  omega

theorem collide : Collide epidemic inGroup park := ⟨park_epidemic, park_inGroup, no_shared_fine⟩

theorem alone_not_graver : ¬ graver alone := by simp [graver, alone, park]

theorem epidemic_not_narrower : ¬ MoreSpecific epidemic inGroup :=
  not_moreSpecific_of (t := alone) ⟨by decide, rfl, rfl, rfl, rfl⟩ (fun h => alone_not_graver h.2)

theorem inGroup_not_narrower : ¬ MoreSpecific inGroup epidemic :=
  not_moreSpecific_of (t := bridge) ⟨⟨by decide, rfl, Or.inl ⟨rfl, Or.inl rfl, rfl, rfl⟩⟩, Or.inl (by decide)⟩ (fun h => Bool.noConfusion h.2.2.2.1)

/-- The witness in words: the competent authority closes the town park by an order because of an epidemic, and four adults stay there together, without mitigating
circumstances. The order is about an epidemic measure, so each is fined at most 600 KM (st. 3); it bars people from a public place and is broken in a group, so each
is fined at least 800 KM (st. 5 with st. 2). -/
theorem conflict : GenuineConflict epidemic inGroup :=
  ⟨park, collide,
    unsettled_within_act_of_incomparable rfl epidemic_not_narrower inGroup_not_narrower
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With mitigation (ZP čl. 19) 500 KM honours both: the witness needs to be without it. -/
theorem shared_fine_if_mitigated : Within 400 600 true 500 ∧ Within 800 1200 true 500 :=
  ⟨Or.inl (by decide), Or.inr (by decide)⟩

/-- St. 2 by itself: 400 to 600 KM. -/
def basic : Norm Situation Nat :=
  { source := lawSource "čl. 33 st. 2"
    scope := st2Scope
    deontic := .duty fun s fine => Within 400 600 s.mitigated fine }

/-- Outside a group and without a mask the two paragraphs ask for the same: nothing collides. -/
theorem same_range_alone (s : Situation) : ¬ Collide epidemic basic s :=
  fun ⟨_, _, h⟩ => h 400 ⟨Or.inl (by decide), Or.inl (by decide)⟩

/-! ## The other readings -/

/-- Closures taken apart from the other epidemic measures, as a rule of their own. -/
def closures : Norm Situation Nat :=
  { epidemic with scope := fun s => epidemicScope s ∧ s.act.barsPlace = true }

/-- Also then the conditions cross, because st. 3 covers a person alone. -/
theorem conflict_if_closures_apart : GenuineConflict closures inGroup :=
  ⟨park, ⟨⟨⟨park_epidemic.1, rfl⟩, park_epidemic.2⟩, park_inGroup, no_shared_fine⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := alone) ⟨⟨by decide, rfl, rfl, rfl, rfl⟩, rfl⟩ (fun h => alone_not_graver h.2))
      (not_moreSpecific_of (t := bridge) ⟨⟨by decide, rfl, Or.inl ⟨rfl, Or.inl rfl, rfl, rfl⟩⟩, Or.inl (by decide)⟩
        (fun h => Bool.noConfusion h.1.2.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- St. 5 if st. 3 took the breach of every epidemic order out of st. 2, to which st. 5 refers. -/
def inGroupWithoutEpidemic : Norm Situation Nat :=
  { inGroup with exceptions := [{ source := lawSource "čl. 33 st. 3", holds := epidemicScope }] }

/-- Then nothing collides. -/
theorem not_genuine_if_epidemic_orders_out : ¬ GenuineConflict epidemic inGroupWithoutEpidemic :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.Mem.head _) h.1.1

/-- The misdemeanour a fine is fixed for, if there are two (ZP čl. 24 st. 1). -/
inductive Misdemeanour where
  | epidemic
  | inGroup
  deriving Repr, DecidableEq

/-- A fine fixed for each of two misdemeanours, in KM. -/
abbrev Fixing := Misdemeanour → Nat

def epidemicIfTwo : Norm Situation Fixing :=
  { source := epidemic.source, scope := epidemic.scope, exceptions := epidemic.exceptions
    deontic := .duty fun s f => Within 400 600 s.mitigated (f .epidemic) }

def inGroupIfTwo : Norm Situation Fixing :=
  { source := inGroup.source, scope := inGroup.scope
    deontic := .duty fun s f => Within 800 1200 s.mitigated (f .inGroup) }

/-- If they are two misdemeanours, each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two (s : Situation) : ¬ Collide epidemicIfTwo inGroupIfTwo s :=
  fun ⟨_, _, h⟩ => h (fun m => match m with | .epidemic => 400 | .inGroup => 800) ⟨Or.inl (by decide), Or.inl (by decide)⟩

end BihLaw.Findings.Bih4059
