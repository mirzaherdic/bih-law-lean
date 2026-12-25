import BihLaw.Patterns.Numeric

/-!
# BIH-1686, cross-check (MH-1509)

Second formalization, written without reading `BihLaw.Findings.Bih1686` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1509 and the text in
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The text.**

* Čl. 123: "Vozač koji se vozilom kreće kroz tunel ne smije zaustavljati niti parkirati vozilo, polukružno okretati vozilo ili se
  kretati unazad u tunelu."
* Čl. 73 tač. 5: "Vozač ne smije zaustaviti ili parkirati vozilo naročito: … 5) u tunelima, na mostovima, …".
* Čl. 237 st. 1 (50 KM) tač. 21: "vozač koji vozilom na putu kroz tunel izvodi radnje čije je izvođenje u tunelu zabranjeno
  (član 123.);"
* Čl. 238 st. 1 (40 KM) tač. 14: "vozač koji zaustavi ili parkira svoje vozilo protivno odredbama čl. 73. i 74.;"

**Reading.**

* Stopping is an interruption of up to five minutes, parking a longer one, each "osim prekida koji se pravi da bi se postupilo po
  znaku ili pravilu kojim se regulira saobraćaj" (čl. 9 st. 1 tač. 84, 39). A stop at a red light in a tunnel is under neither item.
* A forced stop (breakdown, accident: čl. 70 st. 2, 77 st. 1 tač. 1) is left out of both items alike; whether it is punishable
  makes no difference to the conflict.
* The accident of čl. 237 st. 2 and čl. 238 st. 2 brings another fine (there 50 to 200 KM in both), so it is an exception to st. 1.
* Čl. 238 st. 1 tač. 14a (200 KM) replaces tač. 14 for a place of čl. 73 tač. 12, a parking space for persons with disabilities.
* *Lex specialis*: tač. 21 also covers the U-turn and reversing, tač. 14 all other places of čl. 73 and 74. In what they share, the
  stop or parking in a tunnel, their conditions are the same: čl. 73 names the tunnel itself, so it is not a general ban
  that čl. 123 narrows.
-/

namespace BihLaw.Findings.Bih1686CrossCheck

open BihLaw BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article }

inductive Place where
  | tunel
  /-- another place of čl. 73, but not that of its tač. 12 -/
  | drugoCl73
  /-- a place of čl. 74, which forbids only parking -/
  | mjestoCl74
  /-- čl. 73 tač. 12: a space for persons with disabilities, the vehicle without the sign -/
  | mjestoZaInvalide
  | dozvoljeno
  deriving DecidableEq, Repr

inductive Act where
  /-- up to five minutes (čl. 9 st. 1 tač. 84) -/
  | zaustavljanje
  /-- longer than five minutes (čl. 9 st. 1 tač. 39) -/
  | parkiranje
  | polukruznoOkretanje
  | kretanjeUnazad
  /-- plain driving -/
  | voznja
  deriving DecidableEq, Repr

/-- What a driver ('vozač', čl. 9 st. 1 tač. 79) does with the vehicle on a road. -/
structure Situation where
  place : Place
  act : Act
  /-- the interruption is made to obey a sign or a traffic rule, so it is no stopping or parking -/
  bySignOrRule : Bool
  /-- forced by a breakdown, an accident or another justified reason (čl. 70 st. 2) -/
  forced : Bool
  accident : Bool
  deriving DecidableEq, Repr

/-- Stopping or parking as čl. 9 defines them, not forced. -/
def StopsOrParks (s : Situation) : Prop :=
  (s.act = .zaustavljanje ∨ s.act = .parkiranje) ∧ s.bySignOrRule = false ∧ s.forced = false

/-- Čl. 237 st. 1 tač. 21 with čl. 123. Conditions: driving through a tunnel; an act čl. 123 forbids there. Exception: st. 2.
Content: a fine of 50 KM. -/
def item21 : Norm Situation (Qty .fening) where
  source := src "čl. 237 st. 1 tač. 21, čl. 123"
  scope s := s.place = .tunel ∧ (StopsOrParks s ∨ s.act = .polukruznoOkretanje ∨ s.act = .kretanjeUnazad)
  exceptions := [⟨src "čl. 237 st. 2", fun s => s.accident = true⟩]
  deontic := exactly fun _ => km 50

/-- Čl. 238 st. 1 tač. 14 with čl. 73 and 74. Conditions: stopping or parking at a place of čl. 73, or parking at one of čl. 74. Exceptions: tač. 14a and
st. 2. Content: a fine of 40 KM. -/
def item14 : Norm Situation (Qty .fening) where
  source := src "čl. 238 st. 1 tač. 14, čl. 73 tač. 5"
  scope s := StopsOrParks s ∧ (s.place = .tunel ∨ s.place = .drugoCl73 ∨ s.place = .mjestoZaInvalide ∨
    (s.place = .mjestoCl74 ∧ s.act = .parkiranje))
  exceptions := [⟨src "čl. 238 st. 1 tač. 14a", fun s => s.place = .mjestoZaInvalide⟩,
    ⟨src "čl. 238 st. 2", fun s => s.accident = true⟩]
  deontic := exactly fun _ => km 40

/-- Every unforced stop or parking in a tunnel without an accident. -/
theorem collide_all {s : Situation} (hp : s.place = .tunel) (hs : StopsOrParks s) (ha : s.accident = false) :
    Collide item21 item14 s := by
  refine ⟨⟨⟨hp, Or.inl hs⟩, ?_⟩, ⟨⟨hs, Or.inl hp⟩, ?_⟩, clash_exactly (by decide)⟩
  · simp [item21, ha]
  · simp [item14, ha, hp]

/-- Neither is narrower: reversing in a tunnel is only under tač. 21, parking at another place of čl. 73 only under tač. 14. -/
theorem unsettled : ¬ Settled item21 item14 ∧ ¬ Settled item14 item21 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.tunel, .kretanjeUnazad, false, false, false⟩)
      ⟨rfl, Or.inr (Or.inr rfl)⟩ (fun h => h.1.1.elim nofun nofun))
    (not_moreSpecific_of (t := ⟨.drugoCl73, .parkiranje, false, false, false⟩)
      ⟨⟨Or.inr rfl, rfl, rfl⟩, Or.inr (Or.inl rfl)⟩ (fun h => nomatch h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A driver going through a tunnel parks there, with no sign, breakdown or accident. Čl. 123 and čl. 73 tač. 5 both forbid it; the
fine is exactly 50 KM by one item and exactly 40 KM by the other. -/
theorem conflict : GenuineConflict item21 item14 :=
  ⟨⟨.tunel, .parkiranje, false, false, false⟩, collide_all rfl ⟨Or.inr rfl, rfl, rfl⟩ rfl, unsettled⟩

end BihLaw.Findings.Bih1686CrossCheck
