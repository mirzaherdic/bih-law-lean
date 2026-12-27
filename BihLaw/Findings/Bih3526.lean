import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3526: buying and hiding a thing, negligent as to its criminal origin: money laundering, a fine or up to three years (čl. 263 st. 5) vs concealment, a fine or up to two years (čl. 236 st. 3)

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 to 78/26, all gazettes in `kzSource`; no official consolidated text, the text is composed in
corpus/rs/krivicni-zakonik-republike-srpske). Formalized in MH-2466.

The law: 'Ko novac ili drugu imovinu za koje zna da su pribavljeni izvršenjem krivičnog djela propisanog zakonima Republike Srpske primi, zamijeni, drži, raspolaže njima, koristi u
privrednom ili drugom poslovanju, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, raspolaganje, kretanje,
vlasništvo ili drugo pravo, kazniće se kaznom zatvora od jedne do pet godina i novčanom kaznom.' (čl. 263 st. 1). 'Ko stvar za koju zna da je pribavljena krivičnim djelom
ili ono što je za nju dobijeno prodajom ili zamjenom prikriva, protura, kupuje, prima u zalogu ili na drugi način pribavlja, kazniće se novčanom kaznom ili kaznom zatvora do
tri godine.' (čl. 236 st. 1).
'Ako je pri izvršenju krivičnog djela iz st. 1. i 2. ovog člana izvršilac postupao nehatno u odnosu na okolnost da su novac ili imovinska korist pribavljeni krivičnim djelom, kazniće
se novčanom kaznom ili kaznom zatvora do tri godine.' (čl. 263 st. 5). 'Ko djelo iz stava 1. ovog člana izvrši, a mogao je i bio dužan da zna da je stvar pribavljena krivičnim
djelom, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' (čl. 236 st. 3).

Modelling choices.
* Must every act of čl. 263 st. 1 serve to hide the property? Read so here, as for čl. 272 of the FBiH code (BIH-2237): 'ili na drugi način prikrije' makes the acts listed before it
  ways of hiding. A buyer who only uses the thing then falls under čl. 236 alone. But čl. 263 names the hiding of the property's 'lokaciju', and čl. 236 the one who 'prikriva' the
  thing: whoever buys a thing and hides it falls under both. On the wider reading (receipt is enough) the conflict is the same: `conflict_if_receipt_suffices`.
* Negligence: čl. 263 st. 5 'nehatno' is conscious or unconscious negligence (čl. 33), the latter only of one who 'bio dužan i mogao' be aware; čl. 236 st. 3 asks the same two of a
  person who did not know (one who knows falls under st. 1). The act itself is intended in both.
* The graver paragraphs. Čl. 236 st. 2 grades 'djelo iz stava 1', which needs knowledge; whether it reaches st. 3 is left open, and the witness (one buyer, a car worth 8,000 KM) meets none
  of its grounds, nor those of čl. 263 st. 3 and 4. They are stated here and not modelled: the situation is one person acting alone, with a thing of small value. Čl. 263 st. 5 covers
  st. 1 and 2 alike, so taking part in the first offence would change nothing there; the witness took no part.
* Conduct: the main punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission to choose within it, the other
  the duty to stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 53, 54) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
* One offence described twice, or two? Čl. 56 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act is several. The test is in
  `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one: the same person, the same thing, the same act and the same harm (a thing got
  by an offence is kept from being traced and returned). The articles stand in different chapters (economy, property), but neither names a harm in this act that the other
  leaves out. An inference, not a clause. Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence; the conditions cross (čl. 263: also money, rights and
  other property, but only from offences laid down by the laws of Republika Srpska; čl. 236: only things, but from any offence), so specialis does not order them either.
-/

namespace BihLaw.Findings.Bih3526

/-- Conduct: the main punishment determined for the act. A fine added to a prison sentence (čl. 263 st. 1; čl. 44 st. 5) is left out: it does not change whether the prison sentence is within a band. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months; a fine alone is not enough. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Property obtained by an offence comes into the hands of a person. -/
structure Case where
  /-- It is a thing ('stvar') or what was got for it by sale or exchange (čl. 236), not a claim or money on an account; čl. 263 takes any property. -/
  thing : Bool
  /-- The offence it comes from is laid down by the laws of Republika Srpska (čl. 263 st. 1). -/
  srpskaOffence : Bool
  /-- The person knows that it was obtained by an offence. -/
  knows : Bool
  /-- Conscious negligence as to the origin (čl. 33 st. 2): aware that it may be so, but lightly sure that it is not. -/
  consciousNegligence : Bool
  /-- By the circumstances and their own qualities the person was bound to be aware of the origin ('bio dužan', čl. 33 st. 3, čl. 236 st. 3). -/
  oughtToKnow : Bool
  /-- By the circumstances and their own qualities the person could be aware of the origin ('mogao', the same). -/
  couldKnow : Bool
  /-- The person buys it, takes it in pledge or otherwise acquires it (čl. 236); such a person also receives it (čl. 263). -/
  acquires : Bool
  /-- The person hides the thing itself or passes it on ('prikriva, protura', čl. 236 st. 1). -/
  hidesOrPasses : Bool
  /-- By the receipt, the holding or another act the person hides or tries to hide its nature, origin, location, movement or a right to it (čl. 263 st. 1). -/
  hidesOriginOrLocation : Bool
  deriving Repr

/-- čl. 263 st. 5, quoted above. Conditions encoded: property from an offence laid down by the laws of Republika Srpska, negligence as to that origin, and an act that hides or tries to hide it. The court may
impose any punishment of the band. -/
def laundering : Norm Case Punishment :=
  { source := kzSource "čl. 263 st. 5"
    scope := fun s => s.srpskaOffence = true ∧ (s.knows = false ∧ (s.consciousNegligence = true ∨ (s.oughtToKnow = true ∧ s.couldKnow = true))) ∧ s.hidesOriginOrLocation = true
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- čl. 236 st. 3, quoted above. Conditions encoded: a thing from any offence, the origin not known though the person could and should have known it, hidden, passed on, bought or otherwise acquired.
The court must stay within the band. -/
def concealment : Norm Case Punishment :=
  { source := kzSource "čl. 236 st. 3"
    scope := fun s => s.thing = true ∧ (s.knows = false ∧ s.couldKnow = true ∧ s.oughtToKnow = true) ∧ (s.acquires = true ∨ s.hidesOrPasses = true)
    deontic := .duty fun _ p => fineOrPrisonTo 24 p }

/-- Čl. 263 read wider: receiving the property is enough, whether or not it is hidden. -/
def launderingByReceipt : Norm Case Punishment :=
  { laundering with
    scope := fun s => s.srpskaOffence = true ∧ (s.knows = false ∧ (s.consciousNegligence = true ∨ (s.oughtToKnow = true ∧ s.couldKnow = true))) ∧ (s.acquires = true ∨ s.hidesOriginOrLocation = true) }

/-- Witness: a car stolen in Banja Luka, bought and hidden in a garage. -/
def witness : Case :=
  { thing := true, srpskaOffence := true, knows := false, consciousNegligence := false, oughtToKnow := true, couldKnow := true, acquires := true, hidesOrPasses := true, hidesOriginOrLocation := true }

/-- A claim got by fraud, moved from account to account: čl. 263 only. -/
def movedClaim : Case := { witness with thing := false, acquires := false, hidesOrPasses := false }

/-- A thing stolen abroad, contrary to the law of another country only: čl. 236 only. -/
def foreignOffence : Case := { witness with srpskaOffence := false }

/-- A buyer who hides nothing. -/
def openBuyer : Case := { witness with hidesOrPasses := false, hidesOriginOrLocation := false }

theorem collide : Collide laundering concealment witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩,
    .prison 30, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a person buys a car in the street for a fraction of its price, does not think of a theft though they should and could have, and keeps it out of sight in a garage. Negligent as to the origin, they hide the location of property got by a theft (čl. 263 st. 5), and they buy and hide a
thing got by an offence (čl. 236 st. 3). Two and a half years of prison are within the first band and above the second, which ends at two years. One act, no clause on priority, and each article
has cases the other lacks. -/
theorem conflict : GenuineConflict laundering concealment :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := foreignOffence) ⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the wider reading the conflict stands, and already for a buyer who hides nothing. -/
theorem conflict_if_receipt_suffices : GenuineConflict launderingByReceipt concealment :=
  ⟨openBuyer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩,
      .prison 30, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := movedClaim) ⟨rfl, ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, Or.inr rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := foreignOffence) ⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading taken a buyer who hides nothing falls under čl. 236 only. -/
theorem open_buyer_only_concealment : ¬ laundering.applies openBuyer ∧ concealment.applies openBuyer :=
  ⟨fun h => Bool.noConfusion h.1.2.2, Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩⟩

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih
djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 263 st. 5. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 263 st. 5, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := laundering.source, scope := laundering.scope, exceptions := laundering.exceptions
    deontic := .permission fun _ f => f.first = true ∧ fineOrPrisonTo 36 f.punishment }

/-- The band of čl. 236 st. 3, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := concealment.source, scope := concealment.scope, exceptions := concealment.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 24 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3526
