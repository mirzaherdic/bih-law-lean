import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0180: who pays for the first health card: the Fund for all insured persons (card rulebook čl. 26 st. 1) vs the osiguranik, charged at actual cost (ZZO čl. 26 st. 3–4)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation; čl. 26 is the 93/22 text, changed by neither
amending law) and the Fund's Правилник о поступку утврђивања својства осигураног лица, вођењу података у
матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице
(48/23 with 72/23, 11/24, 52/25 and 102/25; čl. 26 st. 1 unchanged since 48/23), adopted by the Fund's
Management Board under ZZO čl. 26 st. 5 (its preamble). Formalized in MH-432.

ZZO čl. 26: the Fund issues the electronic health card to every person whose status as an insured person is
established (st. 1); 'Troškovi izdavanja zdravstvene kartice se naplaćuju u visini stvarnih troškova izrade
zdravstvene kartice' (st. 3); 'Troškove izdavanja zdravstvene kartice snosi osiguranik, u slučaju izdavanja
zdravstvene kartice za osiguranika, i u slučaju izdavanja zdravstvene kartice za osigurano lice' (st. 4). St. 5
empowers the rulebook to regulate 'postupak utvrđivanja svojstva osiguranog lica, vođenje podataka u matičnoj
evidenciji i izgled, sadržaj i postupak izdavanja i upotrebe zdravstvene kartice', not who bears the cost. The
law's transitional čl. 113 st. 3 keeps the old insurance document until the e-card is issued and says nothing
on its cost; čl. 106 lets the Fund earn income from 'usluge izdavanja/zamjene zdravstvene kartice iz člana 26.'.

The rulebook copies st. 4 and adds: 'а трошкове издавања прве здравствене картице за сва осигурана лица сноси
Фонд' (čl. 26 st. 1).

Modelling choices.
* Situation: the Fund issues a card to a person whose insured status is established: whether it is that
  person's first card, and whether it is the osiguranik's own card or the card of an insured person insured
  through him (family member). The rulebook's replacement cards (čl. 26 st. 2 and 4: a damaged, stolen or lost
  card, a change of personal data) are not modelled: the witness is a first card.
* Conduct: who bears the cost of issuing the card.
* 'snosi osiguranik' with 'se naplaćuju' (st. 3) is read as a duty: the cost is charged to the osiguranik.
  The finding's doubt that 'snosi osiguranik' only settles who pays as between the osiguranik and his family
  member, leaving the Fund free to waive, is answered in the theorem's comment.
* No priority clause: the law does not leave the cost to the rulebook ('ako pravilnikom nije drugačije
  određeno'), and the rulebook names no derogation.
-/

namespace BihLaw.Findings.Bih0180

/-- An issue of an electronic health card by the Fund. -/
structure Issue where
  /-- The person's status as an insured person is established (ZZO čl. 26 st. 1; rulebook čl. 5 st. 1). -/
  statusEstablished : Bool
  /-- The card is the person's first electronic health card (rulebook čl. 26 st. 1). -/
  firstCard : Bool
  /-- The card is the osiguranik's own (`true`) or that of an insured person insured through him, a family
  member (`false`) (ZZO čl. 26 st. 4; rulebook čl. 2). -/
  forOsiguranik : Bool
  deriving Repr

/-- Who bears the cost of issuing the card. -/
inductive Bearer where
  | osiguranik
  | fund
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања својства осигураног лица, вођењу података у матичној евиденцији и изгледу, садржају и поступку издавања и употребе електронске здравствене картице",
    gazette := "Službeni glasnik Republike Srpske 48/23, 72/23, 11/24, 52/25, 102/25", article }

/-- ZZO čl. 26 st. 3–4: "Troškovi izdavanja zdravstvene kartice se naplaćuju u visini stvarnih troškova izrade
zdravstvene kartice." "Troškove izdavanja zdravstvene kartice snosi osiguranik, u slučaju izdavanja zdravstvene
kartice za osiguranika, i u slučaju izdavanja zdravstvene kartice za osigurano lice."

Conditions encoded: a card the Fund issues to a person whose insured status is established (st. 1), for the
osiguranik or for an insured person (both cases of st. 4, so no condition on `forOsiguranik`). No exception for a
first card. Compliant: the osiguranik bears the cost. -/
def lawOsiguranikPays : Norm Issue Bearer :=
  { source := zzoSource "čl. 26 st. 3, 4"
    scope := fun s => s.statusEstablished = true
    deontic := .duty fun _ b => b = .osiguranik }

/-- Rulebook čl. 26 st. 1: "Трошкове издавања здравствене картице сноси осигураник, у случају издавања
здравствене картице за осигураника и у случају издавања здравствене картице за осигурано лице, а трошкове
издавања прве здравствене картице за сва осигурана лица сноси Фонд."

Conditions encoded: the first card of an insured person ('за сва осигурана лица': the osiguranik and those insured
through him alike), whose status is established (čl. 5 st. 1). Compliant: the Fund bears the cost. -/
def rulebookFundPays : Norm Issue Bearer :=
  { source := rulebookSource "čl. 26 st. 1"
    scope := fun s => s.statusEstablished = true ∧ s.firstCard = true
    deontic := .duty fun _ b => b = .fund }

/-- Witness: an employee registered in the Jedinstveni sistem, whose insured status the Fund has established,
applies for his first electronic health card. -/
def witness : Issue :=
  { statusEstablished := true, firstCard := true, forOsiguranik := true }

theorem collide : Collide rulebookFundPays lawOsiguranikPays witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Bearer.noConfusion (h1.symm.trans h2)⟩

/-- Every first card collides, the osiguranik's own and his family member's alike. -/
theorem collide_first (s : Issue) (he : s.statusEstablished = true) (hf : s.firstCard = true) :
    Collide rulebookFundPays lawOsiguranikPays s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨he, hf⟩, Norm.applies_of_no_exceptions rfl he,
    fun _ ⟨h1, h2⟩ => Bearer.noConfusion (h1.symm.trans h2)⟩

/-- Later cards do not collide: the rulebook then repeats the law. -/
theorem no_collision_later_card (s : Issue) (hf : s.firstCard = false) :
    ¬ Collide rulebookFundPays lawOsiguranikPays s := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  rw [hf] at h
  exact Bool.noConfusion h

/-- The witness in words: an employee whose insured status is established applies for his first health card.
ZZO čl. 26 st. 3–4 has the cost charged at the actual cost of making the card and borne by the osiguranik; the
rulebook has the Fund bear the cost of every first card. Either the osiguranik pays (against the rulebook) or the
Fund does (against the law). 'Snosi osiguranik' is not only a rule between the osiguranik and his family member:
st. 4 names the osiguranik for his own card too, where no one else could pay, and st. 3 says the costs 'se
naplaćuju', so they are charged. The rulebook is a bylaw of the law; neither yields to the other, and specialis
and posterior do not reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookFundPays lawOsiguranikPays :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (s : Issue) (ha : lawOsiguranikPays.applies s) (hb : rulebookFundPays.applies s) :
    Prevails lawOsiguranikPays rulebookFundPays s :=
  (superior_beats_posterior (a := lawOsiguranikPays) (b := rulebookFundPays) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0180
