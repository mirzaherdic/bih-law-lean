import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Findings.Bih0625CrossCheck

/-!
# BIH-0626, cross-check (MH-718)

Second formalization, written without reading `BihLaw.Findings.Bih0626` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-718 and the text in
`corpus/fbih/uredba-o-sumama/` (83/09 with 26/10, 38/10 and 60/11 applied by the project; none of them touches
čl. 56; the correction 33/10 is not read, `meta.json` notes).

**The texts.**

* čl. 56: "Novčanom kaznom u iznosu od 200 - 1.500 KM kaznit će se za prekršaj fizičko lice ako: … 3. vrši
  sječu šume suprotno odredbama člana 6. stav 7.; …"
* čl. 6 st. 7 and st. 8 as in `Bih0625CrossCheck` (st. 7 the right of appeal against a decision "iz stava
  4.", st. 8 the felling rule 83/09 numbered 7).

**The rule.** Item 3 is a prohibition on a natural person with two joined conditions: the person is a
"fizičko lice", and it "vrši sječu šume suprotno odredbama člana 6. stav 7.". The situation type, the
paragraphs a felling can be contrary to and the readings are those of `Bih0625CrossCheck` (the same words
in the same act); only the person differs. On the words as written (`defect`) and on the widest reading
(`defect_appeal`) the rule has no case; read as st. 8 it is live (`st8_reading_live`).

Not part of this finding: item 2 of the same article ("vrši sječu bez prethodno izdatog rješenja i doznake
(član 6. stav 4.)") also cites čl. 6 by its 83/09 number, but its own words define the offence, so it is
live; the stale citation there is a lead for the cross-reference linter, not a dead rule.
-/

namespace BihLaw.Findings.Bih0626CrossCheck

open BihLaw
open BihLaw.Findings.Bih0625CrossCheck

/-- čl. 56 tač. 3 on reading `r`: "kaznit će se za prekršaj fizičko lice ako: … vrši sječu šume suprotno
odredbama člana 6. stav 7." The two conditions, joined; the prohibition of felling. -/
def offenceOn (r : Reading) : Norm Felling Conduct :=
  { source := src "čl. 56 tač. 3"
    enacted := 20091231
    scope := fun f => f.actor = .naturalPerson ∧ r.contraryToSt7 f
    deontic := .duty fun _ c => c.fells = false }

/-- čl. 56 tač. 3 as written. -/
def offence : Norm Felling Conduct := offenceOn .breach

/-- No felling breaks a rule of čl. 6 st. 7, which lays down none: the offence of item 3 can never be
committed. -/
theorem defect : DeadRule offence := by
  intro f ⟨_, h⟩
  have := f.contrary_ok _ h
  exact Bool.false_ne_true this

/-- On the widest reading the rule is dead too: no decision is issued under čl. 6 st. 4. -/
theorem defect_appeal : DeadRule (offenceOn .appeal) := by
  intro f ⟨_, ⟨d, _, hb⟩, _⟩
  have hok := d.basis_ok
  rw [hb] at hok
  exact Bool.false_ne_true hok

/-- Control: read as st. 8, the rule is live: a natural person fells before marking. -/
theorem st8_reading_live : ¬ DeadRule (offenceOn .st8) :=
  not_deadRule_of_scope
    (s := ⟨.naturalPerson, [.st8], by intro p hp; simp at hp; subst hp; rfl, none, false⟩)
    ⟨rfl, by simp [Reading.contraryToSt7]⟩

end BihLaw.Findings.Bih0626CrossCheck
