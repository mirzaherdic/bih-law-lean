import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0578, cross-check (MH-631)

Second formalization, written without reading `BihLaw.Findings.Bih0578` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-631 (the finding's `defect`) and the text in
`corpus/canton-posavski/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Županije Posavske 6/03 with 1/13, 13/19 and
7/26 applied by the project) and `corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (Službene novine Federacije BiH 46/10,
75/13).

**The texts.**

* ZP Zakon čl. 121 st. 1: "Novčanom kaznom u iznosu od 500 do 2.000 KM, kaznit će se za prekršaj zdravstvena ustanova
  ako: … 6. prestane obavljati zdravstvenu djelatnost suprotno odredbi članka 47. Federalnog zakona;". st. 2 fines the
  responsible person "za prekršaj iz stavka 1."; st. 3 does not list tač. 6 for private practitioners.
* ZP Zakon čl. 85 (as 13/19 čl. 14 changed it, '114.' to '159.'): "… sukladno članku 159. Federalnog zakona o
  zdravstvenoj zaštiti." 46/10 čl. 159 is the article on foreign citizens' specialisation ("Strani državljani mogu
  specijalizirati pod uslovima utvrđenim ugovorom …"), so the cantonal legislature of 2019 read "Federalni zakon o
  zdravstvenoj zaštiti" as 46/10. čl. 18 st. 3 (13/19 čl. 6) also refers to "Federalnim Zakonom o zdravstvenoj
  zaštiti" on alternative medicine, the subject of 46/10 čl. 47.
* 46/10 čl. 248 st. 1: "Danom stupanja na snagu ovog zakona prestaje primjena Zakona o zdravstvenoj zaštiti
  ("Službene novine Federacije BiH", broj 29/97) …": the earlier federal law no longer applies.
* 46/10 čl. 47: st. 1 "Dozvoljene su samo one metode i postupci alternativne medicine koji: 1) ne štete zdravlju;
  2) korisnika - pacijenta ne odvraćaju od upotrebe za njega korisnih zdravstvenih usluga; 3) se izvode u skladu sa
  priznatim standardima alternativne medicine."; st. 2 "Metode i postupke alternativne medicine mogu obavljati
  isključivo zdravstveni radnici koji imaju dozvolu …"; st. 3 the federal minister's rulebook; st. 4 supervision by
  the cantonal ministry; st. 5 the licence rules of the law apply to health workers who perform such methods.
* 46/10 čl. 60 (for the control): "Zdravstvena ustanova prestaje sa radom ako: • više ne postoji potreba … • ne
  ispunjava zakonom propisane uslove …"; st. 2 the owner decides (first case), the competent minister by "rješenje"
  (second case).

**The rule.** The offence's conditions: a health institution, an act of ceasing to perform health activity, and that
act is contrary to a provision of čl. 47 of the Federal law. The situation is an act of a health institution
(`Act`): ceasing the activity (with the facts čl. 60 asks about, for the control), performing a method of
alternative medicine (with the facts čl. 47 st. 1-2 ask about), or anything else. `breaches p a` says when an act
contravenes paragraph `p` of čl. 47, each paragraph read for what it requires: st. 1 and 2 are breached only by
performing a method that is not allowed or by a performer without the permit (st. 5 likewise, by the licence rules
it extends); st. 3 and 4 bind the federal minister and the cantonal ministry and no act of the institution breaches
them. No paragraph says anything about ceasing an activity, so no cessation is contrary to čl. 47 (`defect`, from the
formal conditions: `deadRule_of_formal`).

**Readings.**

* *"Federalni zakon" is the federal Zakon o zdravstvenoj zaštiti in force, 46/10.* The law gives the short name no
  definition; 29/97, the federal law in force when 6/03 was enacted, ceased to apply under 46/10 čl. 248, and the
  canton's own amendment of 2019 reads the reference as 46/10 (čl. 85). The text of 29/97 is not in `corpus/`, so
  what its čl. 47 said is not used here (it may well have been the rule on cessation the cantonal legislator meant).
* *Read as a reference to the federal rule on cessation* (46/10 čl. 60), the offence is live: an institution that
  ceases without a ground of čl. 60 st. 1 or without the owner's decision or the minister's rješenje commits it
  (`cl60_reading_live`). The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0578CrossCheck

open BihLaw

/-- An act of a health institution. -/
inductive Act where
  /-- it ceases to perform health activity; `ground`: a ground of 46/10 čl. 60 st. 1 exists; `decided`: the owner's
  decision or the minister's rješenje (čl. 60 st. 2) was made -/
  | cease (ground decided : Bool)
  /-- it performs a method of alternative medicine; `harmful`, `diverts`, `nonStandard`: the three conditions of čl. 47
  st. 1 failed; `permit`: the performer has the permit of čl. 47 st. 2 (and the licence st. 5 refers to) -/
  | altMethod (harmful diverts nonStandard permit : Bool)
  /-- any other act -/
  | other
  deriving Repr, DecidableEq

/-- The paragraphs of 46/10 čl. 47. -/
inductive Para47 where
  | st1 | st2 | st3 | st4 | st5
  deriving Repr, DecidableEq

/-- When an act of a health institution contravenes a paragraph of čl. 47. -/
def breaches : Para47 → Act → Bool
  | .st1, .altMethod harmful diverts nonStandard _ => harmful || diverts || nonStandard
  | .st2, .altMethod _ _ _ permit => !permit
  | .st5, .altMethod _ _ _ permit => !permit
  | _, _ => false

/-- An act of a health institution under the cantonal law. -/
structure Situation where
  /-- the actor is a health institution ("zdravstvena ustanova") -/
  institution : Bool
  act : Act
  deriving Repr, DecidableEq

/-- What follows (the fine); the conduct plays no part in a dead rule. -/
abbrev Conduct := Unit

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

/-- The act is a cessation of health activity. -/
def Act.isCease : Act → Bool
  | .cease _ _ => true
  | _ => false

/-- čl. 121 st. 1 tač. 6, with the referred rule given as a test on the act. Conditions: "zdravstvena ustanova"
that "prestane obavljati zdravstvenu djelatnost suprotno odredbi" of the referred article. The fine is written as a
duty of the institution not to (its content does not matter for a dead rule). -/
def offenceRef (contrary : Act → Prop) : Norm Situation Conduct :=
  { source := zakon "čl. 121 st. 1 tač. 6"
    scope := fun s => s.institution = true ∧ s.act.isCease = true ∧ contrary s.act
    deontic := .duty fun _ _ => True }

/-- "suprotno odredbi članka 47. Federalnog zakona": some paragraph of 46/10 čl. 47 is breached by the act. -/
def contrary47 (a : Act) : Prop := ∃ p, breaches p a = true

/-- čl. 121 st. 1 tač. 6 as written. -/
def offence : Norm Situation Conduct := offenceRef contrary47

theorem no_cessation_breaches (g d : Bool) (p : Para47) : breaches p (.cease g d) = false := by
  cases p <;> rfl

/-- No cessation is contrary to a paragraph of 46/10 čl. 47, so no health institution can commit the offence of
čl. 121 st. 1 tač. 6 (nor its responsible person, st. 2). -/
theorem defect : DeadRule offence :=
  deadRule_of_formal (P := fun s => s.act.isCease = true ∧ contrary47 s.act)
    (fun _ ⟨_, h1, h2⟩ => ⟨h1, h2⟩)
    (fun s ⟨h1, p, h2⟩ => by
      cases hs : s.act with
      | cease g d => rw [hs, no_cessation_breaches] at h2; cases h2
      | altMethod => rw [hs] at h1; cases h1
      | other => rw [hs] at h1; cases h1)

/-- 46/10 čl. 60: a cessation is contrary to it without a ground of st. 1 or without the decision of st. 2. -/
def contrary60 : Act → Prop
  | .cease ground decided => ground = false ∨ decided = false
  | _ => False

/-- Control: read as a reference to čl. 60, the offence is live (an institution that ceases without the owner's
decision). -/
theorem cl60_reading_live : ¬ DeadRule (offenceRef contrary60) :=
  not_deadRule_of_scope (s := { institution := true, act := .cease true false }) ⟨rfl, rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih0578CrossCheck
