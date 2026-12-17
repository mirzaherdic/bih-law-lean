import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0182, cross-check (MH-442)

Second formalization, written without reading `BihLaw.Findings.Bih0182` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-svojstva-osiguranog-lica-vodjenju-podataka-u-maticnoj-evidenciji-i-izgledu-sadrzaju-i-postupku-izdavanja-i-upotrebe-elektronske-zdravstvene-kartice/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 26 as 93/22 enacted it):

* čl. 14 st. 1–2 (st. 1 as 67/26 čl. 2 worded it): "Osiguranik je fizičko lice za koje je propisom kojim
  se uređuje oblast doprinosa propisana mjesečna obaveza uplaćivanja doprinosa …"; "Osigurano lice je
  osiguranik, te član porodice ili član porodičnog domaćinstva osiguranika, kao i drugo lice kojem se,
  u skladu sa ovim zakonom, obezbjeđuje pravo na zdravstvenu zaštitu …".
* čl. 26 st. 1: the Fund issues the card to a person "kojem je utvrđeno svojstvo osiguranog lica".
* čl. 26 st. 4: "Troškove izdavanja zdravstvene kartice snosi osiguranik, u slučaju izdavanja
  zdravstvene kartice za osiguranika, i u slučaju izdavanja zdravstvene kartice za osigurano lice."
* čl. 26 st. 5 delegates the procedure of issuing the card to the rulebook, not the cost; čl. 106 names
  "izdavanja/zamjene zdravstvene kartice iz člana 26.".

**The bylaw.** Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној
евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице
(Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25), under ZZO čl. 26 st. 5:

* čl. 2 st. 2: "Осигурано лице је осигураник, те члан породице или члан породичног домаћинства
  осигураника, као и друго лице …" (as the law).
* čl. 26 st. 2: "Трошкове израде нове картице након поништавања оштећене, украдене или изгубљене картице
  или у случају промјене личних података сноси осигурано лице или његов законски заступник."
* čl. 26 st. 3 calls the costs of st. 2 costs of "издавања здравствене картице".

**The collision.** The adult spouse of an osiguranik, insured as the osiguranik's family member and with
no legal representative, loses the card; it is cancelled and the Fund makes a new one. The law has
the osiguranik bear the cost (the card is issued "za osigurano lice"); the bylaw has the insured
spouse (or a legal representative the spouse does not have) bear it. One cost borne by one person:
no conduct honours both. A bylaw against its law, neither yielding: genuine (`conflict`); the law is
applied (`law_prevails`).

**Readings.**

* ZZO st. 4 covers every card the Fund issues, the new card after cancellation included (st. 4 draws no
  line, čl. 106 counts "zamjena" under čl. 26, the bylaw's st. 3 calls st. 2's costs costs of issuing).
* "snosi X" puts the cost on X; the conduct is the one person who bears it. Persons are numbers, so the
  model sees when two roles are one person.
* "осигурано лице или његов законски заступник" is read as allowing either (the wider reading; a
  conflict under it is one under the narrower "the representative where there is one").
* The conflict needs a holder who is not the osiguranik and whose legal representative (if any) is not
  the osiguranik. Where the card is the osiguranik's own, or a minor child's whose legal representative
  is the osiguranik parent, the osiguranik can bear the cost and both are honoured
  (`no_clash_own_card`, `no_clash_child_represented_by_osiguranik`).
* No clause of the law lets the bylaw put the cost on someone else, and the bylaw claims no priority:
  no `yields`/`overrides`. Both have governed together since the bylaw (48/23) entered into force;
  st. 2 is original text.
-/

namespace BihLaw.Findings.Bih0182CrossCheck

open BihLaw

/-- How the card's holder is insured. -/
inductive Insured where
  /-- the holder is the osiguranik (ZZO čl. 14 st. 1) -/
  | asOsiguranik
  /-- the holder is a family member or member of the household of the osiguranik (čl. 14 st. 2) -/
  | asFamilyOfOsiguranik
  deriving Repr, DecidableEq

/-- The Fund issues a card. Persons are identified by number. -/
structure Situation where
  /-- the holder's status as insured was established (ZZO čl. 26 st. 1) -/
  insuredStatusEstablished : Bool
  insured : Insured
  /-- the holder of the card -/
  holder : Nat
  /-- the osiguranik: the holder himself, or the osiguranik whose family member the holder is -/
  osiguranik : Nat
  /-- the holder's legal representative, if any -/
  legalRepresentative : Option Nat
  /-- a new card after cancellation of a damaged, stolen or lost card, or after a change of personal
  data (Pravilnik čl. 26 st. 2) -/
  newCardAfterCancellationOrDataChange : Bool
  deriving Repr, DecidableEq

/-- Who bears the cost of the card. -/
structure Conduct where
  bearer : Nat
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
    gazette := "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25", article }

/-- ZZO čl. 26 st. 4, with st. 1 and čl. 14. Conditions: a card issued to a person "kojem je utvrđeno
svojstvo osiguranog lica", "za osiguranika" or "za osigurano lice" (every holder). Duty: "Troškove
izdavanja zdravstvene kartice snosi osiguranik". -/
def osiguranikBears : Norm Situation Conduct :=
  { source := zzoSrc "čl. 26 st. 4; čl. 26 st. 1; čl. 14 st. 2",
    scope := fun s => s.insuredStatusEstablished = true ∧
      (s.insured = .asOsiguranik ∨ s.insured = .asFamilyOfOsiguranik),
    deontic := .duty fun s c => c.bearer = s.osiguranik }

/-- Pravilnik čl. 26 st. 2, with čl. 2 st. 2. Conditions: "нове картице након поништавања оштећене,
украдене или изгубљене картице или у случају промјене личних података", of an insured person. Duty:
"сноси осигурано лице или његов законски заступник". -/
def holderBears : Norm Situation Conduct :=
  { source := pravSrc "čl. 26 st. 2; čl. 2 st. 2",
    scope := fun s => s.insuredStatusEstablished = true ∧
      s.newCardAfterCancellationOrDataChange = true,
    deontic := .duty fun s c => c.bearer = s.holder ∨ s.legalRepresentative = some c.bearer }

/-- The witness: the adult spouse (person 2) of an osiguranik (person 1), insured as the
osiguranik's family member, without a legal representative; the lost card was cancelled and a new one is made. -/
def witness : Situation :=
  { insuredStatusEstablished := true, insured := .asFamilyOfOsiguranik, holder := 2, osiguranik := 1,
    legalRepresentative := none, newCardAfterCancellationOrDataChange := true }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled osiguranikBears holderBears ∧ ¬ Settled holderBears osiguranikBears :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide osiguranikBears holderBears witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by
      simp [witness] at h1 h2
      omega⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails osiguranikBears holderBears witness :=
  (superior_beats_posterior (a := osiguranikBears) (b := holderBears) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- An osiguranik's adult spouse, insured as the osiguranik's family member and without a legal representative,
loses the card; it is cancelled and a new one made. ZZO čl. 26 st. 4 has the osiguranik bear the
cost; Pravilnik čl. 26 st. 2 has the spouse bear it. -/
theorem conflict : GenuineConflict osiguranikBears holderBears :=
  ⟨witness, collide, unsettled⟩

/-- Control: for the osiguranik's own new card the osiguranik bears the cost under both. -/
theorem no_clash_own_card (s : Situation) (h : s.holder = s.osiguranik) :
    ¬ Deontic.Clash osiguranikBears.deontic holderBears.deontic s :=
  fun hc => hc ⟨s.osiguranik⟩ ⟨rfl, Or.inl h.symm⟩

/-- Control: for a family member whose legal representative is the osiguranik (a minor child of the
osiguranik parent) the osiguranik, as representative, bears the cost under both. -/
theorem no_clash_child_represented_by_osiguranik (s : Situation)
    (h : s.legalRepresentative = some s.osiguranik) :
    ¬ Deontic.Clash osiguranikBears.deontic holderBears.deontic s :=
  fun hc => hc ⟨s.osiguranik⟩ ⟨rfl, Or.inr h⟩

end BihLaw.Findings.Bih0182CrossCheck
