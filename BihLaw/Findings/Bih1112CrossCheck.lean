import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1112, cross-check (MH-1230)

Second formalization, written without reading `BihLaw.Findings.Bih1112` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1230 and the text in `corpus/` of the Zakon o srednjoškolskom odgoju
i obrazovanju of Hercegovačko-neretvanski kanton (8/00, 4/04, 5/04, 8/06; unofficial consolidation of the Ministry).

**The texts.**

* čl. 114: "Obaveza polaganja stručnog ispita iz člana 97. ovog zakona odnosi se na nastavnike koji prvi put zasnivaju
  radni odnos u struci, nakon stupanja na snagu akta iz člana 97. stava 4. ovog zakona."
* čl. 97 st. 1: the school concludes a contract on trainee service with those without experience; st. 2: its length; st. 3:
  after it the trainee "stiče pravo polaganja stručnog ispita"; st. 4: "Pripravniku koji ne položi stručni ispit u roku od
  šest (6) mjeseci od dana kada je stekao pravo polaganja stručnog ispita, prestaje radni odnos u srednjoj školi"; st. 5:
  "Program, način i uslove polaganja stručnog ispita uređuje Ministarstvo posebnim propisom."
* čl. 122: the Ministry adopts the "Provedbene akte iz … člana 97" within twelve months; it names no paragraph.

**Readings.**

* The conditions of čl. 114 are joined: a teacher, first employed in the profession, after the act of čl. 97 st. 4 entered
  into force.
* 'Akt iz člana 97. stava 4.' is an act st. 4 provides for. St. 4 provides for none: the employment ends by the law itself.
* Not taken: 'akt' as a school's decision recording the end of one trainee's employment. St. 4 does not mention one (čl. 95
  st. 3 does, 'rješenja o prestanku radnog odnosa'), and čl. 114 speaks of one act whose entry into force divides all teachers.
* The evident intent is the regulation of st. 5. Correcting the number repairs the rule (`corrected_live`); a dead rule is one
  whose conditions *as written* cannot hold.
-/

namespace BihLaw.Findings.Bih1112CrossCheck

open BihLaw

/-- The paragraphs of čl. 97. -/
inductive Stav where
  | st1 | st2 | st3 | st4 | st5
  deriving Repr, DecidableEq

/-- What a paragraph of čl. 97 lays down. -/
inductive Sadrzaj where
  | ugovorOStazu
  | trajanjeStaza
  | pravoPolaganja
  | prestanakRadnogOdnosa
  /-- "uređuje Ministarstvo posebnim propisom" -/
  | propisMinistarstva
  deriving Repr, DecidableEq

/-- Čl. 97 as in force. -/
def cl97 : Stav → Sadrzaj
  | .st1 => .ugovorOStazu
  | .st2 => .trajanjeStaza
  | .st3 => .pravoPolaganja
  | .st4 => .prestanakRadnogOdnosa
  | .st5 => .propisMinistarstva

/-- An act adopted under a paragraph of čl. 97, with the day it entered into force. -/
structure Akt where
  osnov : Stav
  naSnazi : Nat
  deriving Repr, DecidableEq

/-- `a` is an act 'iz člana 97. stava p': adopted under that paragraph, which provides for an act that enters into force. -/
def Akt.Iz (a : Akt) (p : Stav) : Prop := a.osnov = p ∧ cl97 p = .propisMinistarstva

/-- A person employed in a secondary school, and the acts adopted under čl. 97. -/
structure Situation where
  /-- a teacher in the sense of čl. 90 -/
  nastavnik : Bool
  /-- first employment in the profession -/
  prviPut : Bool
  danZaposlenja : Nat
  akti : List Akt
  deriving Repr, DecidableEq

/-- Whether the person sits the professional exam. -/
inductive Conduct where
  | polaze
  | nePolaze
  deriving Repr, DecidableEq

/-- Čl. 114 with the act cited as that of paragraph `p` of čl. 97. All the conditions are joined. -/
def obaveza (p : Stav) : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
      act := "Zakon o srednjoškolskom odgoju i obrazovanju"
      gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06"
      article := "čl. 114; čl. 97" }
  scope s := s.nastavnik = true ∧ s.prviPut = true ∧ ∃ a ∈ s.akti, a.Iz p ∧ a.naSnazi < s.danZaposlenja
  deontic := .duty fun _ c => c = .polaze

/-- Čl. 114 as written: "akta iz člana 97. stava 4." -/
def rule : Norm Situation Conduct := obaveza .st4

/-- Only st. 5 of čl. 97 provides for an act. -/
theorem only_st5 (p : Stav) (h : cl97 p = .propisMinistarstva) : p = .st5 := by
  cases p <;> first | rfl | cases h

/-- No teacher is first employed after the entry into force of an act of čl. 97 st. 4: st. 4 provides for none. -/
theorem defect : DeadRule rule := by
  intro s ⟨_, _, a, _, ⟨_, h⟩, _⟩
  cases h

/-- A teacher first employed on day 2, the Ministry's regulation under st. 5 being in force since day 1. -/
def teacher : Situation :=
  { nastavnik := true, prviPut := true, danZaposlenja := 2, akti := [⟨.st5, 1⟩] }

/-- Control: with the number corrected to st. 5 the rule has a case. -/
theorem corrected_live : ¬ DeadRule (obaveza .st5) :=
  not_deadRule_of_scope (s := teacher) ⟨rfl, rfl, ⟨.st5, 1⟩, by simp [teacher], ⟨rfl, rfl⟩, by decide⟩

/-! ## Added after the comparison: the reference read as it was written in 8/00

In the law as adopted (8/00, the Ministry's Croatian copy) čl. 97 had four paragraphs and the fourth was "Program, način i uvjete
polaganja stručnog ispita uređuje Ministarstvo posebnim propisom." The gazette 3/02 published, under item 209 (p. 57), the
"Pravilnik o polaganju stručnog ispita i pripravničkog staža nastavnika, profesora, stručnih saradnika i odgojitelja" (the
Assembly's list of 2002; title only, its text and stated legal basis were not read), before the first amending law (4/04). If
čl. 114 points to the act adopted under the paragraph so numbered then, it has cases. The text does not say which reading it takes. -/

/-- Čl. 97 as adopted in 8/00: its second paragraph joined the present st. 2 and 3; it had no fifth (`none`). -/
def cl97Izvorni : Stav → Option Sadrzaj
  | .st1 => some .ugovorOStazu
  | .st2 => some .trajanjeStaza
  | .st3 => some .prestanakRadnogOdnosa
  | .st4 => some .propisMinistarstva
  | .st5 => none

/-- Čl. 114 with 'akt iz člana 97. stava 4.' read as the act adopted under st. 4 of the original numbering. -/
def originalReference : Norm Situation Conduct :=
  { rule with
    scope := fun s => s.nastavnik = true ∧ s.prviPut = true ∧ ∃ a ∈ s.akti,
      (a.osnov = .st4 ∧ cl97Izvorni .st4 = some .propisMinistarstva) ∧ a.naSnazi < s.danZaposlenja }

/-- On that reading the rule is not dead: a teacher first employed after the regulation adopted under the original st. 4. -/
theorem original_reference_live : ¬ DeadRule originalReference :=
  not_deadRule_of_scope (s := { teacher with akti := [⟨.st4, 1⟩] })
    ⟨rfl, rfl, ⟨.st4, 1⟩, by simp, ⟨rfl, rfl⟩, by decide⟩

end BihLaw.Findings.Bih1112CrossCheck
