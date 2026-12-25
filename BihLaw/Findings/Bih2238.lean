import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2238: buying and hiding a thing, negligent as to its criminal origin: a fine or up to three years (čl. 272 st. 5) vs a fine or up to six months (čl. 300 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1611.

The law: 'Ko novac ili drugu imovinu za koje zna da su pribavljeni učinjenjem krivičnog djela direktno ili indirektno primi, zamijeni,
drži, raspolaže njima, koristi u privrednom ili drugom poslovanju, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša
prikriti njihovu prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo, a takav novac ili imovinska korist su
pribavljeni učinjenjem krivičnog djela koje je propisano zakonom u Federaciji, bit će kažnjen kaznom zatvora od šest mjeseci do pet godina.'
(čl. 272 st. 1). 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju dobiveno prodajom ili zamjenom, kupi, primi u
zalog ili na drugi način pribavi, prikrije ili proda, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 300 st. 1).
'Ako je pri učinjenju krivičnog djela iz st. (1) i (2) ovog člana učinitelj postupio iz nehata u odnosu na okolnost da su novac ili imovinska
korist pribavljeni krivičnim djelom, bit će kažnjen novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 272 st. 5). 'Ko krivično djelo iz
stava 1. ovog člana učini ne znajući da je stvar pribavljena krivičnim djelom, iako je to po okolnostima slučaja mogao znati, kaznit će se
novčanom kaznom ili kaznom zatvora do šest mjeseci.' (čl. 300 st. 2).

Modelling choices.
* Situation: property obtained by an offence comes to a person who took no part in that offence (čl. 272 st. 2 has its own band), acts alone
  (st. 4) and gets nothing of large value (st. 3).
* Must every act of čl. 272 st. 1 serve to hide the property? Read so here: 'ili na drugi način prikrije' makes the acts listed before it ways
  of hiding, as the same words do in čl. 179, 218, 251 and 300 st. 1 itself ('kupi, primi u zalog ili na drugi način pribavi'). A buyer who only
  uses the thing falls under čl. 300 alone. But čl. 272 names the hiding of the property's 'lokaciju', and čl. 300 the one who 'prikrije' the
  thing: whoever buys a thing and hides it falls under both. On the wider reading (receipt is enough) the conflict is the same:
  `conflict_if_receipt_suffices`.
* Negligence: čl. 272 st. 5 'iz nehata' is conscious or unconscious negligence (čl. 38 st. 2, 3), the latter only of one who 'bio dužan i mogao' be
  aware; čl. 300 st. 2 asks that the person did not know and could have known. The act itself is intended in both; only the origin is not known.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person,
  the same thing, the same act, and the same harm (a thing got by an offence is kept from being traced and returned). The articles stand in different
  chapters (economy, property), but neither names a harm in this act that the other leaves out.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do); the conditions cross, so specialis does not order them either.
-/

namespace BihLaw.Findings.Bih2238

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
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Property obtained by an offence, in the hands of a person who took no part in it. -/
structure Case where
  /-- It is a thing ('stvar', čl. 300), not a claim or money on an account; čl. 272 takes any property. -/
  thing : Bool
  /-- The offence it comes from is laid down by a law in the Federation (čl. 272 st. 1). -/
  federationOffence : Bool
  /-- The person knows that it was obtained by an offence. -/
  knows : Bool
  /-- Conscious negligence as to the origin (čl. 38 st. 2): aware that it may be so, but lightly sure that it is not. -/
  consciousNegligence : Bool
  /-- By the circumstances and their own qualities the person ought to have been aware of the origin ('bio dužan', čl. 38 st. 3). -/
  oughtToKnow : Bool
  /-- By the circumstances the person could have known the origin ('mogao', čl. 38 st. 3; 'mogao znati', čl. 300 st. 2). -/
  couldKnow : Bool
  /-- The person buys it, takes it in pledge or otherwise acquires it (čl. 300); such a person also receives it (čl. 272). -/
  acquires : Bool
  /-- The person hides the thing itself ('prikrije', čl. 300 st. 1). -/
  hidesThing : Bool
  /-- By the receipt, the holding or another act the person hides or tries to hide its nature, origin, location, movement or a right to it
  (čl. 272 st. 1). -/
  hidesOriginOrLocation : Bool
  deriving Repr

/-- čl. 272 st. 5, quoted above. Conditions encoded: an act of st. 1, on property from an offence laid down in the Federation, with negligence as to the origin. The court may
impose any punishment of the band. -/
def laundering : Norm Case Punishment :=
  { source := kzSource "čl. 272 st. 5"
    scope := fun s => s.federationOffence = true ∧ ((s.consciousNegligence = true ∨ (s.oughtToKnow = true ∧ s.couldKnow = true)) ∧ s.knows = false) ∧ s.hidesOriginOrLocation = true
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- čl. 300 st. 2, quoted above. Conditions encoded: a thing, an act of st. 1, the origin not known though it could have been.
Selling it is left out of the situation. The court must stay within the band. -/
def concealment : Norm Case Punishment :=
  { source := kzSource "čl. 300 st. 2"
    scope := fun s => s.thing = true ∧ (s.knows = false ∧ s.couldKnow = true) ∧ (s.acquires = true ∨ s.hidesThing = true)
    deontic := .duty fun _ p => fineOrPrisonTo 6 p }

/-- Witness: a bicycle stolen in Sarajevo, bought and hidden in a shed. -/
def witness : Case :=
  { thing := true, federationOffence := true, knows := false, consciousNegligence := true, oughtToKnow := true, couldKnow := true,
    acquires := true, hidesThing := true, hidesOriginOrLocation := true }

/-- A claim got by fraud, moved from account to account: čl. 272 only. -/
def movedClaim : Case := { witness with thing := false, acquires := false, hidesThing := false }

/-- A thing stolen abroad, contrary to the law of another country only: čl. 300 only. -/
def foreignOffence : Case := { witness with federationOffence := false }

theorem collide : Collide laundering concealment witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨Or.inl rfl, rfl⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl⟩,
    .prison 12, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a person buys a stolen bicycle at a price that makes them wonder, tells themselves that it is surely all right, and still keeps it out of sight in a shed. Negligent as to the origin, they hide the location of property got by a theft (čl. 272 st. 5), and they buy
and hide a thing got by an offence (čl. 300 st. 2). One year of prison is within the first band and above the second, which ends at six months. One act, no clause on
priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict laundering concealment :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, ⟨Or.inl rfl, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := foreignOffence) ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 272 read wider: receiving the property is enough, whether or not it is hidden. -/
def launderingByReceipt : Norm Case Punishment :=
  { laundering with
    scope := fun s => s.federationOffence = true ∧ ((s.consciousNegligence = true ∨ (s.oughtToKnow = true ∧ s.couldKnow = true)) ∧ s.knows = false) ∧ (s.acquires = true ∨ s.hidesOriginOrLocation = true) }

/-- A buyer who hides nothing. -/
def openBuyer : Case := { witness with hidesThing := false, hidesOriginOrLocation := false }

/-- On the wider reading the conflict stands, and already for a buyer who hides nothing. -/
theorem conflict_if_receipt_suffices : GenuineConflict launderingByReceipt concealment :=
  ⟨openBuyer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨Or.inl rfl, rfl⟩, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl⟩,
      .prison 12, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, ⟨Or.inl rfl, rfl⟩, Or.inr rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := foreignOffence) ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading taken a buyer who hides nothing falls under čl. 300 only. -/
theorem open_buyer_only_concealment : ¬ laundering.applies openBuyer ∧ concealment.applies openBuyer :=
  ⟨fun h => Bool.noConfusion h.1.2.2, Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, Or.inl rfl⟩⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 272 st. 5. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 272 st. 5, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := laundering.source
    scope := laundering.scope
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The band of čl. 300 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := concealment.source
    scope := concealment.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 6 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2238
