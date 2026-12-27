import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3532: recruiting a child for prostitution for gain: čl. 169 st. 1 against trafficking in children (RS čl. 146 st. 1): not genuine, čl. 180 governs the child

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2464.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* The finding was filed on the ground that the code has no offence of its own for inducing a child to prostitution. It has one: čl. 180, in the words of čl. 169.
* So čl. 169 does not govern the case at all (`child_offence_prevails`, `not_genuine`). The bands that meet are those of čl. 146 and čl. 180: `BihLaw.Findings.Bih3828`.
-/

namespace BihLaw.Findings.Bih3532

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- One person's act against another. -/
structure Case where
  /-- The victim is under eighteen (čl. 123 st. 1 tač. 7). -/
  child : Bool
  /-- The offender knew it, or was aware of it as possible and agreed to it (intent, čl. 32). -/
  intendsAge : Bool
  /-- The offender did not know it but had to and could know ('morao i mogao znati', čl. 180 st. 1). -/
  shouldHaveKnown : Bool
  /-- The offender recruits, transports, hands over, keeps, … the victim for exploitation (čl. 146 st. 1). -/
  recruits : Bool
  /-- The offender induces, incites or lures the victim to sexual services, enables handing it over for them, or takes part in organising or running
  them (čl. 169 st. 1, čl. 180 st. 1, in the same words). -/
  prostitutes : Bool
  /-- 'radi zarade ili druge koristi' (both). -/
  gain : Bool

/-- Conduct: the prison sentence fixed for the act, in months. The fine is left out: it divides nothing (čl. 44 st. 5). -/
abbrev Months := Nat

/-- Čl. 146 st. 1: 'Ko vrbuje, preveze, … drži ili prihvati dijete radi iskorištavanja ili eksploatacije … prostitucije ili drugih oblika seksualnog iskorištavanja, …
kazniće se kaznom zatvora od pet do dvadeset godina.' Intent also as to the age (čl. 35 st. 2). The graver forms are left out. -/
def trafficking : Norm Case Months :=
  { source := kzSource "čl. 146 st. 1"
    scope := fun s => s.child = true ∧ s.recruits = true ∧ s.intendsAge = true
    deontic := .permission fun _ m => 60 ≤ m ∧ m ≤ 240 }

/-- Čl. 180 st. 1: 'Ko, radi zarade ili druge koristi, dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na drugi način omogući njegovu
predaju drugome radi pružanja seksualnih usluga, ili na bilo koji način učestvuje u organizovanju ili vođenju pružanja seksualnih usluga, a znao je ili je
morao i mogao znati da se radi o djetetu, kazniće se kaznom zatvora od jedne do osam godina i novčanom kaznom.' -/
def procuringOfChild : Norm Case Months :=
  { source := kzSource "čl. 180 st. 1"
    scope := fun s => (s.gain = true ∧ s.prostitutes = true) ∧ s.child = true ∧ (s.intendsAge = true ∨ s.shouldHaveKnown = true)
    deontic := .duty fun _ m => 12 ≤ m ∧ m ≤ 96 }

/-- Čl. 169 st. 1 by its words alone: 'Ko radi zarade ili druge koristi navodi, podstiče ili namamljuje drugoga na pružanje seksualnih usluga …, kazniće se kaznom
zatvora od šest mjeseci do pet godina i novčanom kaznom.' -/
def procuringLiteral : Norm Case Months :=
  { source := kzSource "čl. 169 st. 1"
    scope := fun s => s.gain = true ∧ s.prostitutes = true
    deontic := .duty fun _ m => 6 ≤ m ∧ m ≤ 60 }

/-- Someone recruits a girl of sixteen, whose age they know, for sexual services, to earn from them. -/
def witness : Case :=
  { child := true, intendsAge := true, shouldHaveKnown := false, recruits := true, prostitutes := true, gain := true }

def adult : Case := { witness with child := false }

/-- Čl. 180 describes the act of čl. 169 in the same words and adds only the child and the fault as to the age: it is strictly narrower and prevails. -/
theorem child_offence_prevails : Settled procuringOfChild procuringLiteral :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, adult, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 169 st. 1 with the special offence of čl. 180 as its exception. -/
def procuring : Norm Case Months :=
  { procuringLiteral with exceptions := [{ source := kzSource "čl. 180 st. 1", holds := procuringOfChild.scope }] }

/-- Every case of čl. 146 that would fall under čl. 169 falls under čl. 180, so čl. 146 and čl. 169 never govern one act. -/
theorem no_collision (s : Case) : ¬ Collide trafficking procuring s := by
  intro ⟨h₁, h₂, _⟩
  exact h₂.2 _ (List.mem_singleton.2 rfl) ⟨h₂.1, h₁.1.1, Or.inl h₁.1.2.2⟩

/-- The finding as filed is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict trafficking procuring :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- Control: the words of čl. 146 and čl. 169 alone collide. What removes the collision is čl. 180, which the search missed. -/
theorem literal_collision : Collide trafficking procuringLiteral witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    120, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

end BihLaw.Findings.Bih3532
