import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3486: an official who by abuse of position ill-treats a person: six months to five years (čl. 149 st. 3) vs a fine or up to three years (čl. 329). Rejected: čl. 329 is special

Krivični zakonik Republike Srpske (64/17 with every amendment to 78/26 applied in `corpus/`; no official consolidated text). Formalized in MH-2465.

The law: 'Ko zlostavlja drugog ili prema njemu postupa na način kojim se vrijeđa ljudsko dostojanstvo, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' (čl. 149 st. 1).
'Ako djelo iz st. 1. i 2. ovog člana učini službeno lice u vršenju službe, kazniće se za djelo iz stava 1. ovog člana kaznom zatvora od šest mjeseci do pet godina, …' (st. 3).
'Službeno lice koje u vršenju službe, zloupotrebom svog položaja ili ovlaštenja drugog grubo zlostavlja, zastrašuje, tjelesno povrijedi ili uopšte prema njemu postupa na način kojim se
vrijeđa ljudsko dostojanstvo, kazniće se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 329).

Modelling choices.
* **Abuse is a condition of its own.** Čl. 329 asks for both 'u vršenju službe' and 'zloupotrebom svog položaja ili ovlaštenja'. The code uses the two phrases apart: 'u vršenju službe' alone
  in čl. 145 st. 5, 149 st. 3 and 155 st. 3, 'zloupotrebom službenog položaja ili ovlaštenja' alone in čl. 139 st. 3, 140 st. 2 and 143 st. 2. So an official who in service strikes a colleague in a
  quarrel, using no power of the office, falls under čl. 149 st. 3 alone. If every ill-treatment in service were an abuse, nothing would order the two: `conflict_if_always_abuse`.
* **'Ili uopšte … postupa na način kojim se vrijeđa ljudsko dostojanstvo'** closes the list with the class its members belong to; the heading ('Povreda ljudskog dostojanstva …') says the same.
  So intimidation and bodily injury count there as degrading treatment, and every case of čl. 329 is a case of čl. 149 st. 1. Read as acts of their own, degrading or not, they would make the
  conditions cross: `conflict_if_acts_stand_alone`.
* **St. 3 is no offence of its own**: it grades 'djelo iz st. 1'. Čl. 329, narrower than that offence, displaces the whole article (the test of BIH-2261).
* That an official who abuses the office then risks less than one who does not is odd, but a matter for the legislator; čl. 329 is still graver than st. 1 for anyone (up to two years).
* Whether treatment insults human dignity is for the court: an open term. The result does not depend on it.
* Conduct: the punishment determined for the act. One band is the permission to choose within it, the other the duty to stay within it, as in BIH-0096 (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* Prison is at least three months (čl. 46 st. 1). Mitigation (čl. 53, 54) lowers floors and never lifts a ceiling: the witness sentence is above one.
* Priority: one act, so posterior orders nothing; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3486

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- An official, in the exercise of their service, treats another person in some way. -/
structure Case where
  /-- By abuse of position or powers (čl. 329). -/
  abuse : Bool
  /-- Ill-treats the other (čl. 149 st. 1). -/
  illTreats : Bool
  /-- The ill-treatment is gross (čl. 329). -/
  gross : Bool
  intimidates : Bool
  injures : Bool

/-- The treatment insults human dignity (čl. 149 st. 1, čl. 329). -/
def degrading : OpenTerm Case :=
  { term := "na način kojim se vrijeđa ljudsko dostojanstvo", source := kzSource "čl. 149 st. 1", decidedBy := "the criminal court",
    why := "the code gives no test of what insults human dignity" }

/-- Čl. 149 st. 3 with st. 1, quoted above: the official ill-treats another or treats them in a degrading way. The court may impose six months to five years. -/
def illTreatment149 : Norm Case Punishment :=
  { source := kzSource "čl. 149 st. 1, 3"
    scope := fun s => s.illTreats = true ∨ degrading.Holds s
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 329, quoted above: by abuse of position or powers, gross ill-treatment or, generally, degrading treatment (intimidation and injury among it). The court must stay within three years. -/
def dignity329 : Norm Case Punishment :=
  { source := kzSource "čl. 329"
    scope := fun s => s.abuse = true ∧ ((s.illTreats = true ∧ s.gross = true) ∨ degrading.Holds s)
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- A police officer on duty uses the power over a detained person to ill-treat them grossly. -/
def witness : Case := { abuse := true, illTreats := true, gross := true, intimidates := false, injures := false }

/-- An official on duty ill-treats a colleague in a quarrel, without using position or powers: čl. 149 st. 3 only. -/
def quarrel : Case := { witness with abuse := false }

/-- The bands do collide for the witness: four years are allowed by čl. 149 st. 3 and above the ceiling of čl. 329. -/
theorem collide : Collide illTreatment149 dignity329 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩,
    .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Every case of čl. 329 is a case of čl. 149 st. 3, and the quarrel falls under the latter alone: čl. 329 is the special rule and prevails. -/
theorem settled : Settled dignity329 illTreatment149 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.elim (fun g => Or.inl g.1) Or.inr, quarrel, Or.inl rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict illTreatment149 dignity329 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The readings not taken -/

/-- Čl. 329 if every ill-treatment in service were an abuse of position, and 'grubo' added nothing. -/
def dignity329NoExtra : Norm Case Punishment :=
  { dignity329 with scope := fun s => s.illTreats = true ∨ degrading.Holds s }

/-- Then the two articles have the same conditions and nothing orders them. -/
theorem conflict_if_always_abuse : GenuineConflict illTreatment149 dignity329NoExtra :=
  ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl (Or.inl rfl), collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 329 with intimidation and bodily injury as acts of their own, whether or not they are degrading. -/
def dignity329Acts : Norm Case Punishment :=
  { dignity329 with scope := fun s => s.abuse = true ∧
      ((s.illTreats = true ∧ s.gross = true) ∨ s.intimidates = true ∨ s.injures = true ∨ degrading.Holds s) }

/-- An official abuses the position to intimidate someone. -/
def threat : Case := { abuse := true, illTreats := false, gross := false, intimidates := true, injures := false }

/-- Then, if some intimidation is not degrading, the conditions cross and the conflict is genuine. -/
theorem conflict_if_acts_stand_alone (h : ¬ degrading.Holds threat) : GenuineConflict illTreatment149 dignity329Acts :=
  ⟨witness, ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := quarrel) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := threat) ⟨rfl, Or.inr (Or.inl rfl)⟩ (fun g => g.elim (fun e => Bool.noConfusion e) h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true illTreatment149) (ifTwo false dignity329) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3486
