import BihLaw.Definitions

/-!
# BIH-1752 (rejected): 'tajni podatak' in the state Zakon o zaštiti tajnih podataka (čl. 4 st. 1 tač. a against čl. 8)

`definition_defect`, failure `unsatisfiable` as recorded (MH-981), rejected in MH-1277. Zakon o zaštiti tajnih podataka
(Službeni glasnik BiH 54/05, 12/09).

* Čl. 4 st. 1 tač. a: 'tajni podatak je činjenica ili sredstvo koje se odnosi na javnu sigurnost, odbranu, vanjske poslove ili
  obavještajnu i sigurnosnu djelatnost Bosne i Hercegovine, koji je potrebno, u skladu s odredbama Zakona, zaštititi od neovlaštenih
  osoba i koji je ovlaštena osoba označila oznakom tajnosti'.
* Čl. 8, headed '(Značenje izraza "tajni podatak")': 'Tajnim se smatra podatak čije bi otkrivanje neovlaštenoj osobi … moglo
  prouzrokovati ugrožavanje integriteta Bosne i Hercegovine, naročito u oblasti: …'

**The candidate's reading** (`Reading8.definition`): čl. 8 is a second full definition. Then a harmful datum nobody has marked is secret
and not secret (`definition_unsatisfiable`).

**Why rejected**: the act uses čl. 8 as the test by which the authorised person decides whether to classify (`Reading8.test`), and secrecy
begins with that decision:
* čl. 4 st. 1 tač. e: 'određivanje tajnosti podatka je postupak kojim se taj podatak, u skladu sa Zakonom, određuje kao tajan': a datum
  becomes secret by a procedure;
* čl. 17 st. 2 and 3: the authorised person assesses 'mogućoj štetnosti za sigurnost Bosne i Hercegovine' and 'Na osnovu ocjene' the level is
  set and the datum marked: the harm of čl. 8 is what is assessed, the marking what follows;
* čl. 16: officials assess data and propose that they be made secret 'ako to ocijene potrebnim': before that they are not;
* čl. 19: 'Tajni podaci iz člana 8. Zakona imaju jedan od sljedećih stepena tajnosti': the data of čl. 8 are data with a level, and a level
  comes only from the decision;
* čl. 11 st. 1 ends the duty of secrecy with the marking ('sve do skidanja oznake tajnosti'), čl. 24 st. 2 has every datum treated as secret
  'ako je označen stepenom tajnosti'.
Čl. 4 itself leaves room for the test: 'koji je potrebno, u skladu s odredbama Zakona, zaštititi'. So the two provisions work one after the
other, and the term has one meaning (`test_satisfiable`, `test_determined`).

What speaks for the other reading is the heading of čl. 8 and 'Tajnim se smatra', and čl. 24 st. 1 ('Svaki tajni podatak … mora biti
označen'), which uses the term for a datum about to be marked. That is loose drafting; taken as a definition čl. 8 would make the
decision of čl. 13–17 without effect.

The wider list of fields in čl. 8 ('naročito', tač. f on scientific and financial affairs) does not matter on this reading: a test cannot widen
the four fields, which čl. 1 also gives as the subject of the act.
Not encoded: čl. 9 (no secrecy to hide an offence), which limits what may be classified and so would only narrow the test.
-/

namespace BihLaw.Findings.Bih1752

open BihLaw BihLaw.Definitions

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- The one term defined. (The secret datum of another state, čl. 4 st. 1 tač. b, is a term of its own.) -/
inductive Term where
  | tajniPodatak
  deriving DecidableEq, Repr

/-- A datum. -/
structure Datum where
  /-- It relates to public security, defence, foreign affairs or intelligence and security (čl. 4 st. 1 tač. a). -/
  inFourFields : Bool
  /-- Its disclosure could threaten the integrity of BiH (čl. 8). -/
  harmful : Bool
  /-- An authorised person has given it a secrecy marking (čl. 4 st. 1 tač. a). -/
  marked : Bool
  deriving DecidableEq, Repr

/-- How čl. 8 is read beside čl. 4. -/
inductive Reading8 where
  /-- A second, full definition of the term (the candidate's reading). -/
  | definition
  /-- The test for the decision to classify: it says when protection is needed 'u skladu s odredbama Zakona' (čl. 4). -/
  | test
  deriving DecidableEq, Repr

/-- Čl. 4 st. 1 tač. a, for the whole act. 'Potrebno … zaštititi' is met when the harm of čl. 8 is. -/
def def4 : Definition Term Datum :=
  { term := .tajniPodatak, source := src "čl. 4 st. 1 tač. a", scope := "Izrazi korišteni u Zakonu imaju sljedeća značenja",
    quote := "tajni podatak je činjenica ili sredstvo koje se odnosi na javnu sigurnost, odbranu, vanjske poslove ili obavještajnu i sigurnosnu djelatnost Bosne i Hercegovine, koji je potrebno, u skladu s odredbama Zakona, zaštititi od neovlaštenih osoba i koji je ovlaštena osoba označila oznakom tajnosti",
    meaning := fun _ d => d.inFourFields && d.harmful && d.marked }

/-- Čl. 8. As a test it leaves the term as it is. -/
def def8 (r : Reading8) : Definition Term Datum :=
  { term := .tajniPodatak, source := src "čl. 8 st. 1", scope := "",
    quote := "Tajnim se smatra podatak čije bi otkrivanje neovlaštenoj osobi, sredstvima javnog informiranja, organizaciji, instituciji, organu ili drugoj državi, odnosno organu druge države, moglo prouzrokovati ugrožavanje integriteta Bosne i Hercegovine",
    meaning := fun m d => match r with
      | .definition => d.harmful
      | .test => m .tajniPodatak d }

def tajni (r : Reading8) : DefinitionSet Term Datum :=
  { defs := [def4, def8 r],
    defined := fun _ => ⟨def4, by simp, rfl⟩,
    readings := [{ words := "Tajnim se smatra podatak", source := src "čl. 8 st. 1",
                   taken := match r with
                     | .definition => "a second full definition of the term"
                     | .test => "the test by which the authorised person decides whether to classify",
                   why := "the heading calls it the meaning of the term; čl. 4 st. 1 tač. e, 11, 16, 17, 19 and 24 st. 2 have secrecy begin with the decision and the marking" }] }

/-- On the candidate's reading a harmful datum not yet marked is secret under čl. 8 and not under čl. 4. -/
theorem definition_unsatisfiable : DefinitionUnsatisfiable (tajni .definition) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm def4 (by simp [tajni])) ⟨true, true, false⟩
  have h₂ := congrFun (hm (def8 .definition) (by simp [tajni])) ⟨true, true, false⟩
  simp only [def4, def8] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

/-- **BIH-1752 is no defect**: read as the act uses čl. 8, the term has a meaning. -/
theorem test_satisfiable : ¬ DefinitionUnsatisfiable (tajni .test) :=
  not_unsatisfiable_of_satisfied (m := fun _ d => d.inFourFields && d.harmful && d.marked) (by
    intro d hd
    simp [tajni] at hd
    rcases hd with rfl | rfl <;> rfl)

/-- And only one: čl. 4 fixes it. -/
theorem test_determined : (tajni .test).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ def4 (by simp [tajni])).trans (h₂ def4 (by simp [tajni])).symm

end BihLaw.Findings.Bih1752
