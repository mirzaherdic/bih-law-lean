import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0182: who pays for a family member's replacement health card: the insured person or the legal representative (card rulebook čl. 26 st. 2) vs the osiguranik (ZZO čl. 26 st. 4)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation; čl. 26 is the 93/22 text, changed by neither
amending law; čl. 14 as changed by 67/26 čl. 2) and the Fund's Правилник о поступку утврђивања својства осигураног лица, вођењу података у
матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице
(48/23 with 72/23, 11/24, 52/25 and 102/25; čl. 2 and čl. 26 st. 2 unchanged since 48/23), adopted by the Fund's
Management Board under ZZO čl. 26 st. 5 (its preamble). Formalized in MH-437.

ZZO čl. 26 st. 4: 'Troškove izdavanja zdravstvene kartice snosi osiguranik, u slučaju izdavanja zdravstvene
kartice za osiguranika, i u slučaju izdavanja zdravstvene kartice za osigurano lice.' The osiguranik is the natural
person liable for contributions (čl. 14 st. 1); 'Osigurano lice je osiguranik, te član porodice ili član porodičnog
domaćinstva osiguranika, …' (čl. 14 st. 2). St. 5 gives the rulebook the procedure, look, content, issue and use of
the card, not who bears its cost.

Rulebook čl. 26 st. 2: 'Трошкове израде нове картице након поништавања оштећене, украдене или изгубљене картице
или у случају промјене личних података сноси осигурано лице или његов законски заступник.' Its čl. 2 st. 2 defines
'осигурано лице' as the law does.

Modelling choices.
* Situation: the Fund issues a new card in a case of rulebook čl. 26 st. 2 to a person whose insured status is
  established. Persons are numbered: the card holder, the osiguranik through whom (or as whom) the holder is
  insured, and the holder's legal representative, if any.
* A new card of st. 2 is 'izdavanje' in the sense of ZZO čl. 26 st. 4: the rulebook's own čl. 26 st. 3 calls the
  cards of st. 2 'издавање здравствене картице', and its čl. 27 st. 1 has one request 'за издавање или замјену'.
* Conduct: the person the Fund charges with the cost. 'Snosi' in both provisions is read as naming the person
  charged: the Fund charges ('naplaćuju', ZZO čl. 26 st. 3; 'Фонд наплаћује', rulebook čl. 26 st. 3, 4) and
  someone bears the charge; for the osiguranik's own card the law can mean nothing else.
* 'осигурано лице или његов законски заступник' is a choice: charging either honours the rulebook.
* No priority clause: the law does not leave the debtor to the rulebook, and the rulebook names no derogation.
-/

namespace BihLaw.Findings.Bih0182

/-- An issue of a new electronic health card by the Fund. Persons are identified by number. -/
structure Issue where
  /-- The person's status as an insured person is established (ZZO čl. 26 st. 1). -/
  statusEstablished : Bool
  /-- A new card after the cancellation of a damaged, stolen or lost card, or after a change of personal data
  (rulebook čl. 26 st. 2). -/
  newCardSt2 : Bool
  /-- The card holder, an insured person (ZZO čl. 14 st. 2; rulebook čl. 2 st. 2). -/
  holder : Nat
  /-- The osiguranik: the holder, or the osiguranik through whom the holder is insured (ZZO čl. 14, 19). -/
  osiguranik : Nat
  /-- The holder's legal representative, if any. -/
  legalRep : Option Nat
  deriving Repr

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
    gazette := "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25", article }

/-- ZZO čl. 26 st. 4: "Troškove izdavanja zdravstvene kartice snosi osiguranik, u slučaju izdavanja zdravstvene
kartice za osiguranika, i u slučaju izdavanja zdravstvene kartice za osigurano lice."

Conditions encoded: a card the Fund issues to a person whose insured status is established (st. 1), for the
osiguranik or for an insured person (both cases of st. 4), first or new (no condition on `newCardSt2`). Compliant:
the osiguranik is charged. -/
def lawOsiguranik : Norm Issue Nat :=
  { source := zzoSource "čl. 26 st. 4"
    scope := fun s => s.statusEstablished = true
    deontic := .duty fun s c => c = s.osiguranik }

/-- Rulebook čl. 26 st. 2: "Трошкове израде нове картице након поништавања оштећене, украдене или изгубљене
картице или у случају промјене личних података сноси осигурано лице или његов законски заступник."

Conditions encoded: a new card in a case of st. 2, for a person whose insured status is established. Compliant:
the holder (the insured person) or the holder's legal representative is charged. -/
def rulebookHolder : Norm Issue Nat :=
  { source := rulebookSource "čl. 26 st. 2"
    scope := fun s => s.statusEstablished = true ∧ s.newCardSt2 = true
    deontic := .duty fun s c => c = s.holder ∨ s.legalRep = some c }

/-- Witness: the adult wife of an employee (person 1), insured as a member of his close family (ZZO čl. 19 st. 1,
4), is person 2; she has no legal representative. She loses her card, reports it (rulebook čl. 28 st. 2) and asks
for a new one (čl. 27 st. 1). -/
def witness : Issue :=
  { statusEstablished := true, newCardSt2 := true, holder := 2, osiguranik := 1, legalRep := none }

theorem collide : Collide rulebookHolder lawOsiguranik witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨hb, hl⟩
  simp only [witness] at hb hl
  subst hl
  rcases hb with h | h
  · exact absurd h (by decide)
  · exact Option.noConfusion h

/-- The osiguranik's own card does not collide: charging him honours both. -/
theorem no_collision_own_card (s : Issue) (h : s.holder = s.osiguranik) :
    ¬ Collide rulebookHolder lawOsiguranik s :=
  fun ⟨_, _, hc⟩ => hc s.osiguranik ⟨Or.inl h.symm, rfl⟩

/-- Nor does a card of a family member whose legal representative is the osiguranik (a child represented by the
insured parent): charging the osiguranik honours both. -/
theorem no_collision_rep_is_osiguranik (s : Issue) (h : s.legalRep = some s.osiguranik) :
    ¬ Collide rulebookHolder lawOsiguranik s :=
  fun ⟨_, _, hc⟩ => hc s.osiguranik ⟨Or.inr h, rfl⟩

/-- The witness in words: the adult wife of an employee, insured through him, loses her card and the Fund issues
a new one. ZZO čl. 26 st. 4 has the cost borne by the osiguranik, her husband, also for a card 'za osigurano lice';
rulebook čl. 26 st. 2 has it borne by the insured person, she, or her legal representative, whom she does not have.
Charging him breaks the rulebook, charging her breaks the law. The rulebook is a bylaw of the law; neither yields to
the other, and specialis and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookHolder lawOsiguranik :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Issue) (ha : lawOsiguranik.applies s) (hb : rulebookHolder.applies s) :
    Prevails lawOsiguranik rulebookHolder s :=
  (superior_beats_posterior (a := lawOsiguranik) (b := rulebookHolder) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0182
