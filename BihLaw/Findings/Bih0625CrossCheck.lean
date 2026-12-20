import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Findings.Bih0624CrossCheck

/-!
# BIH-0625, cross-check (MH-718)

Second formalization, written without reading `BihLaw.Findings.Bih0625` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-718 and the text in
`corpus/fbih/uredba-o-sumama/` (83/09 with 26/10, 38/10 and 60/11 applied by the project; no amending decree
read touches čl. 53, 55 or 56; the correction 33/10 is not read, `meta.json` notes).

**The texts.**

* čl. 53: "Novčanom kaznom od 12.000 do 15.000 KM kaznit će se korisnik šuma ili drugo pravno lice ako:
  … 6. vrši sječu šume suprotno odredbama člana 6. stav 7.; … Za prekršaj iz stava 1. ovog člana kaznit
  će se novčanom kaznom u iznosu od 2.500 do 3.000 KM i odgovorno lice u pravnom licu."
* čl. 6 st. 7 (as renumbered by 26/10 čl. 2): "Protiv rješenja iz stava 4. ovog člana može se izjaviti
  žalba Federalnom ministarstvu u roku od osam dana od dana prijema istog." A party's right of appeal: it
  commands and forbids nothing, and says nothing on felling.
* čl. 6 st. 8: "Stabla u šumi mogu se sjeći tek poslije izvršene doznake, izrade projekta za izvođenje i
  obavještavanja kantonalne uprave i jedinice lokalne samouprave na čijem se području vrši sječa." The
  felling rule, numbered st. 7 in 83/09.
* The other paragraphs of čl. 6 (st. 1-6) lay down rules on marking and felling (how and by whom trees are
  marked, the ban where ownership or boundaries are not settled, the decision on marking in private forests,
  approval only to the owner).

**The rule.** Item 6 is a prohibition (the penalty presupposes it) on the forest user or another legal
person, with two joined conditions: the person is "korisnik šuma ili drugo pravno lice", and it "vrši sječu
šume suprotno odredbama člana 6. stav 7.". A situation is a felling by a person, with the paragraphs of
čl. 6 whose provisions the felling is contrary to; a felling is contrary only to a paragraph that lays down
a rule a felling can break (`Para.rulesFelling`, `Felling.contrary_ok`). st. 7 lays down none.

**Readings of "suprotno odredbama člana 6. stav 7."**

* `Reading.breach` (the words as written): the felling breaks a rule st. 7 lays down. st. 7 lays down no
  rule on conduct, so no felling is contrary to it (`defect`).
* `Reading.appeal` (the widest reading found): felling the trees covered by a decision against which st. 7
  gives an appeal, while that appeal is open (as if the appeal suspended execution). st. 7 gives an appeal
  only against a decision "iz stava 4.", and no decision is issued under st. 4 (BIH-0624, cross-checked in
  `Bih0624CrossCheck`), so this reading is dead too (`defect_appeal`).
* The responsible person's fine (the last sentence) is "za prekršaj iz stava 1.", so it has no case either
  where item 6 has none; it adds no condition and is not modelled separately.
* Control: read as st. 8 (the paragraph 83/09 numbered 7), the rule is live (`st8_reading_live`): a forest
  user fells before marking.
-/

namespace BihLaw.Findings.Bih0625CrossCheck

open BihLaw
open BihLaw.Findings.Bih0624CrossCheck (Basis Decision)

/-- The paragraphs of čl. 6 (after 26/10). -/
inductive Para where
  | st1 | st2 | st3 | st4 | st5 | st6 | st7 | st8
  deriving DecidableEq, Repr

/-- The paragraph lays down a rule a felling can break. Only st. 7 is `false`: it gives a party a right
of appeal and commands or forbids nothing. The others are taken, conservatively, as rules a felling can
break (st. 1-3 and 5 on marking, which st. 8 makes a precondition of felling; st. 4, 6 and 8 on felling
itself). -/
def Para.rulesFelling : Para → Bool
  | .st7 => false
  | _ => true

/-- Who fells. -/
inductive Actor where
  /-- "korisnik šuma" (čl. 3 st. 10: the cantonal forest company) -/
  | forestUser
  /-- "drugo pravno lice" -/
  | otherLegalPerson
  /-- "fizičko lice" (čl. 56) -/
  | naturalPerson
  deriving DecidableEq, Repr

/-- A felling of forest. -/
structure Felling where
  actor : Actor
  /-- the paragraphs of čl. 6 whose provisions the felling is contrary to -/
  contrary : List Para
  /-- a felling is contrary only to a paragraph that lays down a rule a felling can break -/
  contrary_ok : ∀ p ∈ contrary, p.rulesFelling = true
  /-- the decision covering the felled trees, if any -/
  decision : Option Decision
  /-- an appeal against that decision is still open (time to appeal running, or an appeal pending) -/
  appealOpen : Bool

/-- How the felling is done; the prohibition is complied with by not felling. -/
structure Conduct where
  fells : Bool

/-- How "suprotno odredbama člana 6. stav 7." is read. -/
inductive Reading where
  /-- the felling breaks a rule st. 7 lays down (the words as written) -/
  | breach
  /-- the felling touches trees under a decision st. 7 makes appealable, while the appeal is open -/
  | appeal
  /-- the reference read as st. 8 (the paragraph 83/09 numbered 7; control only) -/
  | st8
  deriving DecidableEq, Repr

/-- The felling is "suprotno odredbama člana 6. stav 7." on reading `r`. -/
def Reading.contraryToSt7 : Reading → Felling → Prop
  | .breach, f => Para.st7 ∈ f.contrary
  | .appeal, f => (∃ d, f.decision = some d ∧ d.basis = .c6st4) ∧ f.appealOpen = true
  | .st8, f => Para.st8 ∈ f.contrary

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama"
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

/-- čl. 53 tač. 6 on reading `r`: "kaznit će se korisnik šuma ili drugo pravno lice ako: … vrši sječu šume
suprotno odredbama člana 6. stav 7." The two conditions, joined; the prohibition of felling. -/
def offenceOn (r : Reading) : Norm Felling Conduct :=
  { source := src "čl. 53 tač. 6"
    enacted := 20091231
    scope := fun f => (f.actor = .forestUser ∨ f.actor = .otherLegalPerson) ∧ r.contraryToSt7 f
    deontic := .duty fun _ c => c.fells = false }

/-- čl. 53 tač. 6 as written. -/
def offence : Norm Felling Conduct := offenceOn .breach

/-- No felling breaks a rule of čl. 6 st. 7, which lays down none: the offence of item 6 can never be
committed. -/
theorem defect : DeadRule offence := by
  intro f ⟨_, h⟩
  have := f.contrary_ok _ h
  exact Bool.false_ne_true this

/-- On the widest reading (felling under a decision st. 7 makes appealable, while the appeal is open) the
rule is dead too: no decision is issued under st. 4. -/
theorem defect_appeal : DeadRule (offenceOn .appeal) := by
  intro f ⟨_, ⟨d, _, hb⟩, _⟩
  have hok := d.basis_ok
  rw [hb] at hok
  exact Bool.false_ne_true hok

/-- Control: read as st. 8, the rule is live: a forest user fells before marking. -/
theorem st8_reading_live : ¬ DeadRule (offenceOn .st8) :=
  not_deadRule_of_scope
    (s := ⟨.forestUser, [.st8], by intro p hp; simp at hp; subst hp; rfl, none, false⟩)
    ⟨Or.inl rfl, by simp [Reading.contraryToSt7]⟩

end BihLaw.Findings.Bih0625CrossCheck
