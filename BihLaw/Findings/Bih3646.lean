import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3646: buying and hiding a thing, negligent as to its criminal origin: a fine or up to three years (čl. 265 st. 5) vs a fine or up to six months (čl. 294 st. 2)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with
both later acts applied in corpus/). Formalized in MH-2651. The FBiH twin is BIH-2238; the Brčko text was read on its own.

The law: 'Ko novac ili drugu imovinu za koju zna da su pribavljeni počinjenjem krivičnog djela, direktno ili indirektno primi, zamijeni, drži,
raspolaže njima, koristi u privrednom ili drugom poslovanju, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša prikriti
njihovu prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo …' (čl. 265 st. 1). 'Ako je pri učinjenju krivičnog djela iz
stavova 1 i 2 ovog člana učinilac postupio iz nehata u odnosu na okolnost da su novac ili imovinska korist pribavljeni krivičnim djelom, kaznit
će se novčanom kaznom ili kaznom zatvora do tri godine.' (st. 5). 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju
dobijeno prodajom ili zamjenom, kupi, primi u zalog ili na drugi način pribavi, prikrije ili proda …' (čl. 294 st. 1). 'Ko krivično djelo iz
stava 1 ovoga člana učini ne znajući da je stvar pribavljena krivičnim djelom, iako je to po okolnostima slučaja mogao znati, kaznit će se
novčanom kaznom ili kaznom zatvora do šest mjeseci.' (st. 2).

Modelling choices.
* Must every act of čl. 265 st. 1 serve to hide the property? Read so here: 'ili na drugi način prikrije' makes the acts listed before it ways
  of hiding, as the same words do in čl. 183, 186, 245, 294 and 309. A buyer who hides nothing then falls under čl. 294 alone, and the
  conditions cross. **The result turns on this reading.** If each act is enough by itself, čl. 294 st. 2 is the narrower rule and
  prevails (`settled_if_receipt_suffices`), save for a buyer who could have known without a duty to
  (`conflict_if_receipt_suffices_by_letter`). Čl. 265 lacks the FBiH condition that the first offence be laid down by a law of the Federation.
* The witness hides the thing, so it falls under čl. 265 on either reading.
* Conduct: the punishment the court determines for the act. A statutory range bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one range
  is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping ranges would not collide.
* Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one
  act is several. The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one: the
  same person, thing and act, and the same harm (a thing got by an offence is kept from being traced and returned).
  Were they two, each range would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 213, 264
  and 309 do); specialis: on the reading taken the conditions cross.
-/

namespace BihLaw.Findings.Bih3646

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A thing or other property obtained by an offence, in the hands of a person who took no part in it, not of large value (čl. 265 st. 2, 3). -/
structure Case where
  /-- It is a thing ('stvar', čl. 294 st. 1), or what was got for it; čl. 265 takes any property (čl. 2 st. 25). -/
  thing : Bool
  /-- The person knows that it was obtained by an offence. -/
  knows : Bool
  /-- Conscious negligence as to the origin (čl. 38 st. 2): aware that it may be so, but lightly sure that it is not. -/
  consciousNegligence : Bool
  /-- By the circumstances and their own qualities the person ought to have been aware of the origin ('bio dužan', čl. 38 st. 3). -/
  oughtToKnow : Bool
  /-- The person could have known the origin ('mogao', čl. 38 st. 3; 'mogao znati', čl. 294 st. 2). -/
  couldKnow : Bool
  /-- The person buys it, takes it in pledge, otherwise acquires it, or sells it (čl. 294 st. 1); for čl. 265 they receive it or dispose of it. -/
  acquiresOrSells : Bool
  /-- The person hides the thing itself ('prikrije', čl. 294 st. 1). -/
  hidesThing : Bool
  /-- By an act of čl. 265 st. 1 the person hides or tries to hide its nature, origin, location, movement or a right to it. -/
  hidesOriginOrLocation : Bool
  /-- Whoever hides the thing hides its location. -/
  hidingThingHidesPlace : hidesThing = true → hidesOriginOrLocation = true

/-- 'Iz nehata' as to the origin (čl. 38 st. 2 and 3), without knowing it. -/
def Negligent (s : Case) : Prop :=
  s.knows = false ∧ (s.consciousNegligence = true ∨ (s.oughtToKnow = true ∧ s.couldKnow = true))

/-- Čl. 265 st. 5 with st. 1, quoted above. Conditions encoded: an act of st. 1 that serves to hide, negligence as to the origin. The court may
impose a fine or up to three years. -/
def laundering : Norm Case Punishment :=
  { source := kzSource "čl. 265 st. 1, 5"
    scope := fun s => Negligent s ∧ s.hidesOriginOrLocation = true
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- Čl. 294 st. 2 with st. 1, quoted above. Conditions encoded: a thing, an act of st. 1, the origin not known though it could have been. The
court must stay with a fine or up to six months. -/
def concealment : Norm Case Punishment :=
  { source := kzSource "čl. 294 st. 1, 2"
    scope := fun s => s.thing = true ∧ (s.knows = false ∧ s.couldKnow = true) ∧ (s.acquiresOrSells = true ∨ s.hidesThing = true)
    deontic := .duty fun _ p => fineOrPrisonTo 6 p }

/-- Witness: a stolen bicycle, bought cheaply and hidden in a shed. -/
def witness : Case :=
  { thing := true, knows := false, consciousNegligence := true, oughtToKnow := true, couldKnow := true,
    acquiresOrSells := true, hidesThing := true, hidesOriginOrLocation := true, hidingThingHidesPlace := fun _ => rfl }

/-- A claim got by fraud, moved from account to account: čl. 265 only. -/
def movedClaim : Case := { witness with thing := false, acquiresOrSells := false, hidesThing := false, hidingThingHidesPlace := fun _ => rfl }

/-- A buyer who rides the bicycle openly: čl. 294 only, on the reading taken. -/
def openBuyer : Case :=
  { witness with hidesThing := false, hidesOriginOrLocation := false, hidingThingHidesPlace := fun h => Bool.noConfusion h }

theorem collide : Collide laundering concealment witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, .inl rfl⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, .inl rfl⟩,
    .prison 12, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a person buys a bicycle at a price that makes them wonder, tells themselves that it is surely not stolen, and keeps it
out of sight in a shed. Negligent as to the origin, they hide the location of property got by a theft (čl. 265 st. 5 with st. 1), and they buy
and hide a thing got by an offence without knowing it though they could have (čl. 294 st. 2). One year of prison is within the first range and
above the second. One act, no clause on priority, and, on the reading taken, each article has cases the other lacks. -/
theorem conflict : GenuineConflict laundering concealment :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨⟨rfl, .inl rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := openBuyer) ⟨rfl, ⟨rfl, rfl⟩, .inl rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading not taken: each act of čl. 265 st. 1 is enough, whether or not it hides anything -/

/-- Čl. 265 st. 5 if receiving or disposing of the property were enough. -/
def launderingByReceipt : Norm Case Punishment :=
  { laundering with scope := fun s => Negligent s ∧ (s.acquiresOrSells = true ∨ s.hidesOriginOrLocation = true) }

/-- Čl. 294 st. 2 if 'mogao znati' meant negligence in the sense of čl. 38. -/
def concealmentByNegligence : Norm Case Punishment :=
  { concealment with scope := fun s => concealment.scope s ∧ Negligent s }

/-- Then čl. 294 st. 2 is the special offence (things only) and prevails with its lower range: no genuine conflict. The FBiH article keeps the
conditions crossing here by its words 'koje je propisano zakonom u Federaciji'; čl. 265 has no such words. -/
theorem settled_if_receipt_suffices : Settled concealmentByNegligence launderingByReceipt :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => ⟨h.2, h.1.2.2.elim .inl (fun h => .inr (t.hidingThingHidesPlace h))⟩, movedClaim, ⟨⟨rfl, .inl rfl⟩, .inr rfl⟩,
      fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A buyer who could have known the origin but had no duty to think of it. -/
def noDutyToKnow : Case := { witness with consciousNegligence := false, oughtToKnow := false }

/-- With 'mogao znati' taken by its letter (no duty to know), only that buyer keeps the conditions crossing on the wider reading. -/
theorem conflict_if_receipt_suffices_by_letter : GenuineConflict launderingByReceipt concealment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, .inl rfl⟩, .inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, .inl rfl⟩,
      .prison 12, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨⟨rfl, .inl rfl⟩, .inr rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := noDutyToKnow) ⟨rfl, ⟨rfl, rfl⟩, .inl rfl⟩
        (fun h => h.1.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 265 st. 5. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The range of čl. 265 st. 5, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := laundering.source
    scope := laundering.scope
    exceptions := laundering.exceptions
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The range of čl. 294 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := concealment.source
    scope := concealment.scope
    exceptions := concealment.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 6 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3646
