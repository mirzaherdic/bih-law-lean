import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3645: buying and hiding a thing known to come from an offence: six months to five years (čl. 265 st. 1) vs a fine or up to three years (čl. 294 st. 1)

Krivični zakon Brčko distrikta Bosne i Hercegovine (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2648.

The law: 'Ko novac ili drugu imovinu za koju zna da su pribavljeni počinjenjem krivičnog djela, direktno ili indirektno primi, zamijeni, drži, raspolaže njima, koristi u privrednom ili drugom
poslovanju, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo, kaznit će se
kaznom zatvora u trajanju od šest mjeseci do pet godina.' (čl. 265 st. 1). 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju dobijeno prodajom ili zamjenom, kupi,
primi u zalog ili na drugi način pribavi, prikrije ili proda, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 294 st. 1).

Modelling choices.
* Must every act of čl. 265 st. 1 serve to hide the property? Read so: 'ili na drugi način prikrije' makes the acts listed before it ways of hiding. A buyer who only uses the thing then falls
  under čl. 294 alone, and the conditions cross. Čl. 265 names the hiding of the property's 'lokaciju', čl. 294 the one who 'prikrije' the thing: whoever buys a thing and hides it falls under both.
* This reading carries the result here more than in the FBiH twin BIH-2237. FBiH čl. 272 st. 1 asks for an offence laid down in the Federation, a condition FBiH čl. 300 lacks; Brčko čl. 265 has no
  such words. So if each act listed (mere receipt, holding) were enough for čl. 265, čl. 294 would be narrower as to the thing itself and prevail: `settled_if_each_act_suffices`. Only what was got for the
  thing, if čl. 265 did not cover it, would keep the conditions crossing (`conflict_if_each_act_suffices_compared_whole`).
* 'Imovina' is a class ('stvarima ili pravima', čl. 2 st. 25) and is compared whole. Compared for things alone the conditions still cross: `conflict_things_only`.
* A participant in the first offence, great value and an association (čl. 265 st. 2 to 4) have their own ranges and are exceptions.
* Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month.
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti
  kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the sentence of `conflict` is above a ceiling.
* One offence described twice, or two (čl. 54 st. 1)? The act has no test. Read as one (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, act, thing and harm (the thing
  is kept from being traced and returned); the chapters differ (economy, property), but neither article names a harm in this act that the other leaves out.
  Were they two, each range would bound its own sentence and nothing would collide: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3645

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- What one person does with property that has to do with an offence. -/
structure Case where
  /-- It is a thing ('stvar', čl. 294), not a claim or another right. -/
  thing : Bool
  /-- It was itself obtained by an offence. -/
  fromOffence : Bool
  /-- It was got by selling or exchanging a thing obtained by an offence (čl. 294 st. 1). -/
  gotForSuchThing : Bool
  /-- The person knows of that origin. -/
  knows : Bool
  /-- 'kupi, primi u zalog ili na drugi način pribavi' (čl. 294); such a person also receives it (čl. 265). -/
  acquires : Bool
  /-- 'prikrije' the thing (čl. 294). -/
  hidesThing : Bool
  /-- 'proda' (čl. 294); such a person also disposes of it (čl. 265). -/
  sells : Bool
  /-- 'drži', 'koristi' (čl. 265 only). -/
  holdsOrUses : Bool
  /-- By any of these acts or otherwise the person hides or tries to hide its nature, origin, location, movement or a right to it (čl. 265). -/
  hidesOrigin : Bool
  /-- The person took part in the offence it comes from, it is of great value, or several people joined for such acts (čl. 265 st. 2 to 4). -/
  graverForm : Bool

/-- čl. 265 st. 1, quoted above. Conditions encoded: property obtained by an offence, known to be such, and an act that hides or tries to hide it; the graver forms are exceptions. The court may
impose any punishment of the range. -/
def laundering : Norm Case Punishment :=
  { source := kzSource "čl. 265 st. 1"
    scope := fun s => s.fromOffence = true ∧ s.knows = true ∧ s.hidesOrigin = true
    exceptions := [{ source := kzSource "čl. 265 st. 2, 3, 4", holds := fun s => s.graverForm = true }]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- čl. 294 st. 1, quoted above. Conditions encoded: a thing known to be obtained by an offence, or what was got for it, that is acquired, hidden or sold. The court must stay within the range. -/
def concealment : Norm Case Punishment :=
  { source := kzSource "čl. 294 st. 1"
    scope := fun s => s.thing = true ∧ s.knows = true ∧ (s.fromOffence = true ∨ s.gotForSuchThing = true) ∧
      (s.acquires = true ∨ s.hidesThing = true ∨ s.sells = true)
    deontic := .duty fun _ p => fineOrPrisonTo 36 p }

/-- Witness: a stolen bicycle, bought and hidden in a shed. -/
def witness : Case :=
  { thing := true, fromOffence := true, gotForSuchThing := false, knows := true, acquires := true, hidesThing := true, sells := false, holdsOrUses := true, hidesOrigin := true, graverForm := false }

/-- A claim got by fraud, moved from account to account: čl. 265 only. -/
def movedClaim : Case := { witness with thing := false, acquires := false, hidesThing := false }

/-- A buyer who hides nothing: čl. 294 only. -/
def openBuyer : Case := { witness with hidesThing := false, hidesOrigin := false }

/-- Someone who neither acquires nor hides a stolen car, but uses it in their business under false papers that hide its owner: čl. 265 only, although it is a thing. -/
def falsePapers : Case := { witness with acquires := false, hidesThing := false }

theorem concealment_not_narrower {n : Norm Case Punishment} (h : ¬ n.scope openBuyer) : ¬ MoreSpecific concealment n :=
  not_moreSpecific_of (t := openBuyer) ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩ h

/-- The witness in words: a person buys a bicycle they know to be stolen and hides it in a shed. Knowing the origin, they hide the location of property got by a theft (čl. 265 st. 1), and they buy
and hide a thing got by an offence (čl. 294 st. 1). Four years of prison is within the first range and above the second, which ends at three years. Each article has cases the other lacks. -/
theorem conflict : GenuineConflict laundering concealment :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, by simp [laundering, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (concealment_not_narrower fun h => Bool.noConfusion h.2.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 265 st. 1, compared for things only. -/
def launderingOfThings : Norm Case Punishment :=
  { laundering with scope := fun s => laundering.scope s ∧ s.thing = true }

/-- Compared for things only the conditions still cross. -/
theorem conflict_things_only : GenuineConflict launderingOfThings concealment :=
  ⟨witness,
    ⟨⟨⟨⟨rfl, rfl, rfl⟩, rfl⟩, by simp [launderingOfThings, laundering, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := falsePapers) ⟨⟨rfl, rfl, rfl⟩, rfl⟩
        (fun h => h.2.2.2.elim (fun h => Bool.noConfusion h) (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h))))
      (concealment_not_narrower fun h => Bool.noConfusion h.1.2.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other way round: čl. 294 st. 1 allows a fine, which čl. 265 st. 1 does not (without mitigation; čl. 51 st. 1 tač. e keeps it to prison even then). -/
def concealmentMay : Norm Case Punishment := { concealment with deontic := .permission fun _ p => fineOrPrisonTo 36 p }
def launderingMust : Norm Case Punishment := { laundering with deontic := .duty fun _ p => prisonFromTo 6 60 p }

theorem conflict_fine : GenuineConflict concealmentMay launderingMust :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩,
      ⟨⟨rfl, rfl, rfl⟩, by simp [launderingMust, laundering, witness]⟩,
      .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := openBuyer) ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The wider reading of čl. 265 st. 1: each act listed is enough, hiding or not -/

def launderingByAnyAct : Norm Case Punishment :=
  { laundering with
    scope := fun s => s.fromOffence = true ∧ s.knows = true ∧
      (s.acquires = true ∨ s.hidesThing = true ∨ s.sells = true ∨ s.holdsOrUses = true ∨ s.hidesOrigin = true) }

/-- čl. 294 st. 1, only its alternative of the thing itself obtained by an offence. -/
def concealmentOfTheThing : Norm Case Punishment :=
  { concealment with
    scope := fun s => s.thing = true ∧ s.knows = true ∧ s.fromOffence = true ∧ (s.acquires = true ∨ s.hidesThing = true ∨ s.sells = true) }

/-- Not taken: on the wider reading čl. 294 st. 1 is, as to the thing itself, the narrower rule and prevails. -/
theorem settled_if_each_act_suffices : Settled concealmentOfTheThing launderingByAnyAct :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.1, h.2.1, h.2.2.2.elim Or.inl (fun h => Or.inr (h.elim Or.inl (fun h => Or.inr (Or.inl h))))⟩,
      movedClaim, ⟨rfl, rfl, Or.inr (Or.inr (Or.inr (Or.inr rfl)))⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Money got by selling a stolen thing, received by someone who knows it: čl. 294 st. 1; under čl. 265 only if such money too is 'pribavljen počinjenjem krivičnog djela'. -/
def proceeds : Case := { openBuyer with fromOffence := false, gotForSuchThing := true }

/-- On the wider reading with čl. 294 st. 1 compared whole, and čl. 265 taken not to reach what was got for the thing, the conflict stands, already for a buyer who hides nothing. -/
theorem conflict_if_each_act_suffices_compared_whole : GenuineConflict launderingByAnyAct concealment :=
  ⟨openBuyer,
    ⟨⟨⟨rfl, rfl, Or.inl rfl⟩, by simp [launderingByAnyAct, laundering, openBuyer, witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, Or.inl rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, rfl, Or.inr (Or.inr (Or.inr (Or.inr rfl)))⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := proceeds) ⟨rfl, rfl, Or.inr rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true laundering) (ifTwo false concealment) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3645
