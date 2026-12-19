import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0545, cross-check (MH-626)

Second formalization, written without reading `BihLaw.Findings.Bih0545` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-626 and the text in
`corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (the official consolidated text 8/25
with the amending law 8/26 applied by the project; 8/26 does not touch čl. 71a; see its `meta.json`).

**The texts** (Zakon o prostornom uređenju i građenju, Službeni glasnik Unsko-sanskog kantona 8/25 –
prečišćeni tekst, 8/26), čl. 71a "Stranke u postupku izdavanja urbanističke saglasnosti":

* st. 1: "Prije izdavanja urbanističke saglasnosti, nadležni organ uprave dužan je strankama u postupku
  pružiti mogućnost uvida u idejni projekat radi izjašnjenja."
* st. 2: "Briše se." (the whole paragraph; `meta.json` records that the amending law 3/16 deleted it and
  that the consolidation 8/25 kept the number).
* st. 3: "Strankom u postupku smatra se i Općina, odnosno Kanton ako ispunjava neki od uslova iz prethodnog
  stava."
* st. 4–9 govern the public call, the time to answer, the effect of not attending and what the parties
  must address; none states a condition of being a party.

**The rule.** st. 3 has two conditions, joined: the person is the Municipality or the Canton ("Općina,
odnosno Kanton", read as alternatives: either may be the party), **and** it meets one of the conditions of
the preceding paragraph ("neki od uslova iz prethodnog stava": some condition that paragraph states). The
situation type gives the person and, for every condition worded in any way, whether the person meets it
(`Situation.meets`), so nothing about which conditions a person meets is assumed. What decides the rule is
which conditions the preceding paragraph states: st. 2 states none (`st2Conditions = []`), so no person
meets "one of" them (`defect`).

**Readings.**

* *'prethodni stav' is st. 2*, the paragraph immediately before st. 3, as the act numbers it. A paragraph
  that reads "Briše se." keeps its number and has no content; the words it had before 3/16 are not law.
* *If 'prethodni stav' were read as the last paragraph with text*, st. 1: st. 1 imposes a duty on the
  authority towards the parties and states no condition of being one (`st1Conditions = []`), so the rule is
  dead on that reading too (`dead_on_st1_reading`). The defect does not depend on the choice.
* *'neki od uslova'* is read as "at least one of the conditions" (`∃ c ∈ …`); "all of them" would make the
  rule hold vacuously for the Municipality and the Canton, a reading the words "ispunjava neki od" exclude.
* *The rule's effect* ("smatra se strankom") is modelled as a duty of the authority to treat the person as
  a party; `DeadRule` concerns the conditions only.
* *Control.* Had the preceding paragraph stated any condition, the rule would be live for a Municipality
  that meets it (`repaired_live`).
-/

namespace BihLaw.Findings.Bih0545CrossCheck

open BihLaw

/-- The persons st. 3 names, and anyone else. -/
inductive Entity where
  /-- "Općina" -/
  | opcina
  /-- "Kanton" -/
  | kanton
  /-- any other person -/
  | other
  deriving DecidableEq, Repr

/-- A person in an urban-planning-consent procedure, and for every condition (by its wording) whether the
person meets it. -/
structure Situation where
  entity : Entity
  meets : String → Bool

/-- What the authority does: whether it treats the person as a party to the procedure. -/
structure Treatment where
  asParty : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- The conditions of party status čl. 71a st. 2 states. Its whole text is "Briše se.": none. -/
def st2Conditions : List String := []

/-- The conditions of party status čl. 71a st. 1 states. Its text ("Prije izdavanja urbanističke
saglasnosti, nadležni organ uprave dužan je strankama u postupku pružiti mogućnost uvida u idejni projekat
radi izjašnjenja.") gives the parties a right and states no condition of being one: none. -/
def st1Conditions : List String := []

/-- Which paragraph "prethodni stav" names. -/
inductive Reading where
  /-- st. 2, the paragraph numbered immediately before st. 3 (the reading the defect is stated on) -/
  | immediatelyPreceding
  /-- st. 1, the last paragraph before st. 3 that has text -/
  | lastWithText
  deriving DecidableEq, Repr

def preceding : Reading → List String
  | .immediatelyPreceding => st2Conditions
  | .lastWithText => st1Conditions

/-- The rule of čl. 71a st. 3 with the given list of conditions of "prethodni stav". -/
def partyWith (conds : List String) : Norm Situation Treatment :=
  { source := src "čl. 71a st. 3"
    scope := fun s => (s.entity = .opcina ∨ s.entity = .kanton) ∧ ∃ c ∈ conds, s.meets c = true
    deontic := .duty fun _ t => t.asParty = true }

/-- čl. 71a st. 3: "Strankom u postupku smatra se i Općina, odnosno Kanton ako ispunjava neki od uslova
iz prethodnog stava." Conditions: the person is the Municipality or the Canton, and it meets some condition
the preceding paragraph states (on reading `r`). -/
def party (r : Reading) : Norm Situation Treatment :=
  partyWith (preceding r)

/-- The preceding paragraph, st. 2, reads only "Briše se." and states no condition, so neither the
Municipality nor the Canton (nor anyone) meets "neki od uslova iz prethodnog stava": the rule is dead. -/
theorem defect : DeadRule (party .immediatelyPreceding) := by
  intro s ⟨_, c, hc, _⟩
  cases hc

/-- Read as pointing to st. 1, the last paragraph with text, the rule is dead too: st. 1 states no
condition of party status. -/
theorem dead_on_st1_reading : DeadRule (party .lastWithText) := by
  intro s ⟨_, c, hc, _⟩
  cases hc

/-- Control: had the preceding paragraph stated a condition, a Municipality meeting it would be a party. -/
theorem repaired_live (c : String) (cs : List String) : ¬ DeadRule (partyWith (c :: cs)) :=
  not_deadRule_of_scope (s := ⟨.opcina, fun _ => true⟩) ⟨Or.inl rfl, c, List.mem_cons_self .., rfl⟩

end BihLaw.Findings.Bih0545CrossCheck
