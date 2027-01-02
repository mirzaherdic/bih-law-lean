import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3246: an SBK police officer with a final security obstacle: the police commissioner may declare the officer surplus (ZPS čl. 68 st. 1 c, st. 2) vs a surplus only from reorganisation or less work (KU čl. 14 st. 1)

Formalized in MH-2240. The reverse of BIH-2415 (Unsko-sanski kanton), where the agreement has the third case and the law excludes it.

Zakon o policijskim službenicima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24; amendments
applied in `corpus/`, not an official consolidation; "ZPS"), čl. 68 as 7/24 čl. 17 wrote it, in force from 15. 6. 2024:
* st. 1: 'Prekobrojnost policijskih službenika nastaje u slučajevima: a) smanjenja opsega posla policijskoga tijela; b) preustroja policijskoga tijela; c) ako je konačnom
  odlukom mjerodavnoga tijela utvrđeno postojanje sigurnosne smetnje za pristup tajnim podatcima sukladno zakonu koji uređuje oblast zaštite tajnih podataka.'
* st. 2: 'Policijski komesar može rješenjem proglasiti policijskoga službenika prekobrojnim u slučajevima iz stavka (1) ovoga članka samo onda kada taj policijski službenik ne
  može biti interno premješten prema članku 64. ovoga Zakona.'
* čl. 122 st. 1 tač. m builds on it: the employment ends on such a decision 'a nakon što rješenje o prekobrojnosti postane konačno'.
* čl. 97: 'Zakon o radu Federacije … te kolektivni ugovori … primjenjuju se na policijske službenike i kadete ako nije drugačije određeno ovim zakonom.'

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog
kantona 7/25; "KU"):
* čl. 14 st. 1: 'Višak policijskih službenika može se pojaviti isključivo u slučaju preustroja ili smanjenja opsega posla policijskog tijela.'
* čl. 6: rights and duties 'u vezi s pitanjem prijema, raspoređivanja i prestanka rada ostvarit će se u skladu sa Zakonom o policijskim službenicima Srednjobosanskog kantona,
  ovim Ugovorom i drugim pravnim propisima'.

Readings the proof rests on.
* 'Višak' and 'prekobrojnost' are one thing: KU čl. 14 st. 2 sends to the same čl. 64 ZPS for the internal transfer, and ZPS čl. 92 st. 1 and 132 tač. d call the surplus of čl. 68 'višak'.
* 'Može se pojaviti isključivo' forbids declaring an officer surplus on another ground. Read as a description of the surplus KU čl. 14 regulates, which leaves another surplus to the law, it
  forbids nothing in this case (`no_collision_if_descriptive`).
* KU čl. 6 names the law and the agreement side by side; it does not put čl. 14 behind the law. Read as giving way it settles the pair for the law (`settled_if_yields`).

Priority (`docs/method/conflicts--pay-and-collective-agreements.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law. Its clause for the more favourable right (KU čl. 5 st. 3)
  stands in the lower act and settles nothing against a law.
* ZPS čl. 97 names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes what the law regulates out of the agreement,
  nothing collides (`not_genuine_if_excluded`).

Time: KU applies from 1. 5. 2025 (čl. 80) for one year and 90 days more (čl. 74), to 29. 7. 2026. The collision holds on any day of that time and does not rest on the extension in 8/26 (BIH-3249).

Modelling choices.
* Situation: an officer of the canton while KU applies, what the final decision says, whether the police body is reorganised or has less work, whether an internal transfer is possible.
* The two other grounds are common to both texts.
-/

namespace BihLaw.Findings.Bih3246

open BihLaw

/-- A police officer of Srednjobosanski kanton while the agreement applies. -/
structure Officer where
  /-- a final decision found a security obstacle to access to secret data -/
  finalObstacle : Bool
  /-- 'preustroj policijskoga tijela' -/
  reorganisation : Bool
  /-- 'smanjenje opsega posla policijskoga tijela' -/
  lessWork : Bool
  /-- the officer can be transferred internally (ZPS čl. 64) -/
  internalTransferPossible : Bool
  deriving DecidableEq, Repr

/-- What the police commissioner does. -/
structure Act where
  declaresSurplus : Bool
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Kantona Središnja Bosna"

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := lawAct,
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

/-- ZPS čl. 68 st. 1 and 2 (quoted above).

Conditions: one of the three cases of st. 1; no internal transfer possible. Allowed: declaring the officer surplus. -/
def lawSurplus : Norm Officer Act :=
  { source := zpsSource "čl. 68 st. 1 tač. c, st. 2"
    enacted := 20240615
    scope := fun o => (o.lessWork = true ∨ o.reorganisation = true ∨ o.finalObstacle = true) ∧ o.internalTransferPossible = false
    deontic := .permission fun _ a => a.declaresSurplus = true }

/-- KU čl. 14 st. 1 (quoted above).

Conditions: neither a reorganisation nor less work. Compliant: the officer is not declared surplus. -/
def agreementOnly : Norm Officer Act :=
  { source := kuSource "čl. 14 st. 1"
    enacted := 20250501
    scope := fun o => o.reorganisation = false ∧ o.lessWork = false
    deontic := .duty fun _ a => a.declaresSurplus = false }

/-- A final obstacle; no reorganisation, no less work, no internal transfer. -/
def witness : Officer :=
  { finalObstacle := true, reorganisation := false, lessWork := false, internalTransferPossible := false }

/-- An officer with a final security obstacle who cannot be transferred internally, in a police body that is not reorganised and has no less work: the law lets the commissioner declare the
officer surplus, the agreement lets a surplus arise 'isključivo' in the two other cases. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict lawSurplus agreementOnly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true⟩, rfl, fun hc => Bool.noConfusion hc⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in a reorganisation or with less work both texts let the officer be declared surplus. -/
theorem no_collision_common_grounds (o : Officer) (h : o.reorganisation = true ∨ o.lessWork = true) :
    ¬ Collide lawSurplus agreementOnly o := by
  intro hc
  obtain ⟨h₁, h₂⟩ := hc.2.1.1
  rcases h with h | h
  · exact Bool.noConfusion (h₁.symm.trans h)
  · exact Bool.noConfusion (h₂.symm.trans h)

/-- Control, the other reading of 'isključivo': čl. 14 describes the surplus it regulates and leaves the one for a security obstacle to the law. -/
def agreementDescriptive : Norm Officer Act :=
  { agreementOnly with scope := fun o => o.reorganisation = false ∧ o.lessWork = false ∧ o.finalObstacle = false }

theorem no_collision_if_descriptive (o : Officer) : ¬ Collide lawSurplus agreementDescriptive o := by
  intro hc
  obtain ⟨h₁, h₂, h₃⟩ := hc.2.1.1
  rcases hc.1.1.1 with h | h | h
  · exact Bool.noConfusion (h₂.symm.trans h)
  · exact Bool.noConfusion (h₁.symm.trans h)
  · exact Bool.noConfusion (h₃.symm.trans h)

/-- Control, the other reading of KU čl. 6: čl. 14 gives way to the police officials law. -/
def agreementYields : Norm Officer Act :=
  { agreementOnly with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled lawSurplus agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control, the other reading of ZPS čl. 97: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Officer Act :=
  { agreementOnly with exceptions := [{ source := zpsSource "čl. 97", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict lawSurplus agreementExcluded :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih3246
