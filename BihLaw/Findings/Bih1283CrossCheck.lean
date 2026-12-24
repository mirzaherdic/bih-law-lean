import BihLaw.Patterns.Numeric

/-!
# BIH-1283, cross-check (MH-1282)

Second formalization, written without reading `BihLaw.Findings.Bih1283` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1282 and the texts in
`corpus/canton-sarajevo/zakon-o-policijskim-sluzbenicima-kantona-sarajevo-25-06/` (the old law, čl. 84–96) and
`corpus/canton-sarajevo/zakon-o-policijskim-sluzbenicima-kantona-sarajevo/` (the law of 2018).

**The text**, čl. 92 of the old law, '(Prava u slučaju viška policijskih službenika)':

* st. 1: "U slučaju otpuštanja zbog viška policijskih službenika u skladu sa odredbama ovog zakona, otpušteni policijski
  službenik ima pravo na otpremninu koja odgovara iznosu plaće koju je primao u vrijeme kada je proglašen viškom, obračunate
  za period od 6 mjeseci."
* st. 2: "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9 mjesečnih plaća."
* st. 3: "Otpremnina iz stava 1. ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju najmanje 15 godina
  radnog staža."

**Why it still applies.** Čl. 133 st. 2 of the law of 2018: "odredbe Poglavlja VI …, od člana 84. do člana 96. … će se nastaviti
primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo". The corpus records no such pay
law. The dismissal is that of čl. 118 st. 1 tač. h of the law of 2018, "zbog prekobrojnosti policijskih službenika" (declared under
čl. 77), the ground the old law called 'višak'. Čl. 2: officers employed in the Uprava policije.

**Reading.** '10-15 godina' names both ends and excludes neither. 'najmanje 15' includes 15. St. 2 does not repeat the
dismissal, but the article's heading and st. 1 confine it to surplus, so the condition is written in both norms.

**What was looked for and not found.** No paragraph of čl. 84–96 orders st. 2 and st. 3. Čl. 93 of the law of 2018 brings in the
federal Zakon o radu only 'ukoliko nije drugačije određeno ovim zakonom'; its čl. 19 st. 3 (the most favourable right) chooses
between that law, a collective agreement, a rulebook and a contract, not between two paragraphs of one cantonal law. The police
collective agreement (13/26) fixes lower amounts (čl. 36). Its čl. 3 st. 3 ('najpovoljnije pravo', also as against 'drugim
propisima') is a clause of a contract of limited duration, not of the law: it gives neither paragraph a clause on priority.

**After the comparison** (added once the blind module was committed; no definition or theorem changed). The first module makes that
clause of the agreement an exception of st. 2, for dismissals to which it applies. This module does not carry the condition, so
`conflict` is to be read, as the finding's title now says, for a dismissal to which no such clause applies. The blind text also said
that the paragraphs collided before the agreement was signed; the agreements before it (6/22 with 20/22; 4/24) were not read, so
whether they had the same clause is not known, and the sentence was removed.

**Unit.** Service is counted in full months; fifteen years are 180. The conduct is the number of monthly salaries paid.
-/

namespace BihLaw.Findings.Bih1283CrossCheck

open BihLaw BihLaw.Patterns

/-- A person whose severance is determined. -/
structure Situation where
  /-- a police officer employed in the Uprava policije (law of 2018, čl. 2 st. 1 and 2) -/
  officer : Bool
  /-- dismissed as surplus (čl. 92 st. 1; law of 2018, čl. 77 and čl. 118 st. 1 tač. h) -/
  dismissedAsSurplus : Bool
  /-- the dismissal falls while čl. 84–96 go on applying: from the law of 2018 until the police pay law is adopted (čl. 133 st. 2) -/
  payChapterApplies : Bool
  /-- 'radni staž', in full months -/
  service : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08"
    article := article }

/-- The conditions the paragraphs of čl. 92 share. -/
def Common (s : Situation) : Prop :=
  s.officer = true ∧ s.dismissedAsSurplus = true ∧ s.payChapterApplies = true

/-- St. 2: '10-15 godina radnog staža', 'u iznosu od 9 mjesečnih plaća'. The conduct is a number of monthly salaries. -/
def st2 : ClassRule Situation .month .count where
  source := src "čl. 92 st. 2"
  conditions := Common
  measure s := ⟨s.service⟩
  band := { lower := .atLeast ⟨120⟩, upper := .atMost ⟨180⟩ }
  outcome := ⟨9⟩

/-- St. 3: 'najmanje 15 godina radnog staža', 'iznosi 12 mjesečnih plaća'. -/
def st3 : ClassRule Situation .month .count where
  source := src "čl. 92 st. 3"
  conditions := Common
  measure s := ⟨s.service⟩
  band := { lower := .atLeast ⟨180⟩ }
  outcome := ⟨12⟩

/-- An officer dismissed as surplus while the old pay chapter still applies, with exactly fifteen years (180 months) of service, has
'10-15 godina' (nine salaries) and 'najmanje 15 godina' (twelve). The severance is one amount, so no payment follows both
paragraphs. Neither is narrower: ten years fall only under st. 2, twenty only under st. 3; no clause orders them. -/
theorem conflict : GenuineConflict st2.toNorm st3.toNorm :=
  genuine_of_one_act (s := ⟨true, true, true, 180⟩) (t₁ := ⟨true, true, true, 120⟩) (t₂ := ⟨true, true, true, 240⟩)
    (ClassRule.collide
      (ClassRule.applies_of ⟨rfl, rfl, rfl⟩ (by decide) (fun _ he => by cases he))
      (ClassRule.applies_of ⟨rfl, rfl, rfl⟩ (by decide) (fun _ he => by cases he))
      (Qty.ne_of_val_ne (by decide)))
    rfl
    ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide))
    ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision is only there: at any other length of service the two paragraphs do not both govern. -/
theorem only_at_fifteen_years (s : Situation) (h : Collide st2.toNorm st3.toNorm s) : s.service = 180 := by
  have h₁ : s.service ≤ 180 := h.1.1.2.2
  have h₂ : 180 ≤ s.service := h.2.1.1.2.1
  omega

end BihLaw.Findings.Bih1283CrossCheck
