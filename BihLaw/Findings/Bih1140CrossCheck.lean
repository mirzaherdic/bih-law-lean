import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1140, cross-check (MH-1233)

Second formalization, written without reading `BihLaw.Findings.Bih1140` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1233 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-predskolskom-odgoju/` and
`corpus/fbih/ustav-federacije-bosne-i-hercegovine/`.

**The texts.**

* Canton, čl. 5 st. 1: "U dječjim vrtićima predškolski odgoj se obavlja na hrvatskom jeziku ili bošnjačkom jeziku i latiničnom pismu."
* Canton, čl. 5 st. 2: "Predškolski odgoj djece pripadnika etničkih i nacionalnih zajednica ili manjina ostvarivat će se sukladno ovom
  Zakonu i drugom propisu."
* Canton, čl. 17 st. 1 item 2: the specialised programme covers "c) program ranog učenja stranih jezika …" and "d) program za djecu
  pripadnika etničkih i nacionalnih manjina ili zajednica".
* Constitution of the Federation, čl. I.6: "(1) Službeni jezici Federacije Bosne i Hercegovine su: bosanski jezik, hrvatski jezik i
  srpski jezik. Službena pisma su latinica i ćirilica. (2) Ostali jezici mogu se koristiti kao sredstvo komunikacije i nastave."

**Readings.**

* St. 1 says how preschool education 'se obavlja': a command, with a closed list of two languages and one script. The 'bošnjački
  jezik' is the language the Constitution calls 'bosanski'.
* Čl. I.6 st. 2 is a permission in terms, and names teaching ('nastave'). What it allows for the languages that are not official
  holds the more for the official ones and the official scripts of st. 1; otherwise Serbian would be the one language not usable in
  teaching. The clause names no exception for preschool education and does not refer to a cantonal law.
* St. 2 of čl. 5 could be read to free the children of communities and minorities from st. 1 (it could also be read to send them back to
  it, 'sukladno ovom Zakonu'). It is taken here as an exception, the reading least favourable to a conflict, and so are the two
  programmes of čl. 17. The witness is outside all three.

**Priority.** Different legal orders and ranks, and neither text yields: nothing settles the pair. A cantonal law has to agree with
the Federation's Constitution (čl. IV.C.10 st. 2 b and d lets its Constitutional Court review it).
-/

namespace BihLaw.Findings.Bih1140CrossCheck

open BihLaw

inductive Programme where
  /-- čl. 17 st. 1 item 1 -/
  | regular
  /-- čl. 17 st. 1 item 2 c) -/
  | foreignLanguages
  /-- čl. 17 st. 1 item 2 d) -/
  | communities
  /-- the other programmes of čl. 17 -/
  | other
  deriving DecidableEq, Repr

/-- A group of children in preschool education in the canton. -/
structure Situation where
  /-- the education is given in a kindergarten in the sense of čl. 1 st. 3 -/
  inKindergarten : Bool
  programme : Programme
  /-- the children belong to an ethnic or national community or a minority (čl. 5 st. 2) -/
  communityOrMinority : Bool
  deriving DecidableEq, Repr

inductive Language where
  | bosanski
  | hrvatski
  | srpski
  /-- any language that is not official -/
  | drugi
  deriving DecidableEq, Repr

inductive Script where
  | latinica
  | cirilica
  | druga
  deriving DecidableEq, Repr

/-- The language and script in which the education is given. -/
structure Conduct where
  language : Language
  script : Script
  deriving DecidableEq, Repr

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o predškolskom odgoju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article }

def ustav (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article }

def communities : Exception Situation where
  source := hnk "čl. 5 st. 2"
  holds s := s.communityOrMinority = true

def specialProgrammes : Exception Situation where
  source := hnk "čl. 17 st. 1 tač. 2 c), d)"
  holds s := s.programme = .foreignLanguages ∨ s.programme = .communities

/-- Čl. 5 st. 1. Condition: preschool education in a kindergarten. Duty: Croatian or Bosnian, in the Latin script. -/
def kindergartenLanguage : Norm Situation Conduct where
  source := hnk "čl. 5 st. 1"
  enacted := 20000815
  scope s := s.inKindergarten = true
  exceptions := [communities, specialProgrammes]
  deontic := .duty fun _ c => (c.language = .hrvatski ∨ c.language = .bosanski) ∧ c.script = .latinica

/-- Čl. I.6 st. 1 and 2, for the whole Federation: teaching may use an official language in an official script (st. 1) and any other
language, in whatever script that language has (st. 2). -/
def constitutionLanguages : Norm Situation Conduct where
  source := ustav "čl. I.6 st. 1, 2"
  scope _ := True
  deontic := .permission fun _ c => c.language = .drugi ∨ c.script = .latinica ∨ c.script = .cirilica

/-- The regular programme of a kindergarten, for children of no community or minority. -/
def witness : Situation := { inKindergarten := true, programme := .regular, communityOrMinority := false }

theorem duty_applies : kindergartenLanguage.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [kindergartenLanguage, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h; cases h
  · intro h; rcases h with h | h <;> cases h

theorem unsettled : ¬ Settled kindergartenLanguage constitutionLanguages ∧ ¬ Settled constitutionLanguages kindergartenLanguage :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Any use the Constitution allows and čl. 5 st. 1 does not makes the two collide. -/
theorem conflict_by (c : Conduct) (ha : c.language = .drugi ∨ c.script = .latinica ∨ c.script = .cirilica)
    (hn : ¬ ((c.language = .hrvatski ∨ c.language = .bosanski) ∧ c.script = .latinica)) :
    GenuineConflictAt kindergartenLanguage constitutionLanguages witness :=
  ⟨⟨duty_applies, Norm.applies_of_no_exceptions rfl trivial, c, ha, hn⟩, unsettled⟩

/-- The regular programme of a kindergarten is given in Serbian and in Cyrillic, an official language and an official script (čl. I.6
st. 1). Čl. 5 st. 1 allows only Croatian or Bosnian, in the Latin script. -/
theorem conflict : GenuineConflict kindergartenLanguage constitutionLanguages :=
  ⟨witness, conflict_by ⟨.srpski, .cirilica⟩ (by decide) (by decide)⟩

/-- The same on the words of čl. I.6 st. 2 alone: the programme is given in a language that is not official (say English). -/
theorem conflict_other_language : GenuineConflict kindergartenLanguage constitutionLanguages :=
  ⟨witness, conflict_by ⟨.drugi, .latinica⟩ (by decide) (by decide)⟩

/-- The same for the script alone: Bosnian in Cyrillic. -/
theorem conflict_script : GenuineConflict kindergartenLanguage constitutionLanguages :=
  ⟨witness, conflict_by ⟨.bosanski, .cirilica⟩ (by decide) (by decide)⟩

end BihLaw.Findings.Bih1140CrossCheck
