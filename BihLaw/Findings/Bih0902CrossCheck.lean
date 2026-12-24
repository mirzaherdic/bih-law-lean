import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0902, cross-check (MH-1165)

Second formalization, written without reading `BihLaw.Findings.Bih0902` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/canton-10/zakon-o-gradjenju/` (čl. 2 tač. 25,
26, čl. 19–26, 87–89, 100, 101).

**The law** (Zakon o građenju, Narodne novine Hercegbosanske županije 3/16, čl. 20).

* st. 2: "Projektiranje, kontrolu projekta, građenje i nadzor nad građenjem investitor mora povjeriti osobama
  registriranim za obavljanje tih djelatnosti."
* st. 4: "Investitor može biti ujedno projektant i izvođač, ali nadzor mora povjeriti drugoj pravnoj ili fizičkoj osobi
  koje ispunjava uvjete za nadzor prema ovom Zakonu."
* st. 9: "Fizička osoba koja je investitor individualnog stambenog objekta ili individualnog stambeno-poslovnog objekta za
  svoje potrebe može sama projektirati i obavljati nadzor građenja iz oblasti za koju ima visoku stručnu spremu ili višu
  stručnu spremu, ako je diplomirani inženjer s radnim iskustvom od pet godina ili inženjer s radnim iskustvom od deset
  godina i s položenim stručnim ispitom."

**The question is whom the duty of st. 4 binds.** St. 9 plainly takes its investor out of the general st. 2. For st. 4:

* *Narrow reading* (the claim's): the duty binds the investor who is also designer and contractor. Then st. 4 and st. 9
  cross: st. 4 also takes legal persons and any building, st. 9 also takes an investor who does not build himself.
  Neither is the special rule, and the collision is genuine (`conflict`). For it: 'ali' ties the duty to the joined
  roles; st. 9 names designing and supervision but not building; the contractor would check his own works.
* *Broad reading*: the subject of 'mora povjeriti' is 'Investitor', without condition. The sentence says which roles an
  investor may take (designer, contractor) and which he may not (supervision). Then st. 9, for one kind of investor,
  building and purpose, is strictly narrower, and *lex specialis* settles the pair (`settled_siroko`). For it: the words;
  that st. 9 stands in the same article and gives exactly what st. 4 withholds; and that the narrow reading leaves an
  investor who only designs outside st. 4, though nothing suggests he may supervise.

The penal provision does not decide: čl. 88 st. 1–2 punish the breach of st. 4 only by one 'koja gradi za račun nepoznatog
kupca', so not one who builds for his own needs. It shows st. 4 aimed at an investor who builds, but also that the act
saw its danger where he builds for others.

Both readings are open on the text. The theorem `conflict` holds only on the narrow one.
-/

namespace BihLaw.Findings.Bih0902CrossCheck

open BihLaw

/-- An investor and his building. -/
structure Situation where
  /-- the investor is a natural person -/
  fizickaOsoba : Bool
  /-- an 'individualni stambeni' or 'individualni stambeno-poslovni objekt' (čl. 2 tač. 25, 26) -/
  individualniObjekt : Bool
  zaSvojePotrebe : Bool
  /-- the investor is also the designer -/
  projektant : Bool
  /-- the investor is also the contractor, registered as čl. 22 asks -/
  izvodjac : Bool
  /-- graduate engineer (true) or engineer (false) in the field of the works supervised; neither: `imaSpremu = false` -/
  diplomiraniInzenjer : Bool
  imaSpremu : Bool
  godineIskustva : Nat
  polozenStrucniIspit : Bool
  deriving Repr, DecidableEq

/-- Who supervises the building. -/
inductive Nadzor where
  | samInvestitor
  /-- another person who meets the act's conditions for supervision (čl. 23) -/
  | drugaOsoba
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Hercegbosanske županije 3/16", article }

/-- The education, years and exam of čl. 20 st. 9. The exam is read for both kinds of engineer (čl. 26 asks it of all
engineers who supervise). -/
def Kvalificiran (s : Situation) : Prop :=
  s.imaSpremu = true ∧ s.polozenStrucniIspit = true ∧
    ((s.diplomiraniInzenjer = true ∧ 5 ≤ s.godineIskustva) ∨
      (s.diplomiraniInzenjer = false ∧ 10 ≤ s.godineIskustva))

/-- Čl. 20 st. 9: the natural person who builds an individual house for own needs, so qualified, 'može sama … obavljati
nadzor građenja'. That he also builds is neither asked nor excluded. -/
def st9 : Norm Situation Nadzor :=
  { source := src "čl. 20 st. 9",
    scope := fun s => s.fizickaOsoba = true ∧ s.individualniObjekt = true ∧ s.zaSvojePotrebe = true ∧ Kvalificiran s,
    deontic := .permission fun _ c => c = .samInvestitor }

/-- Čl. 20 st. 4 on the narrow reading: an investor who is 'ujedno projektant i izvođač' 'nadzor mora povjeriti drugoj …
osobi'. -/
def st4 : Norm Situation Nadzor :=
  { source := src "čl. 20 st. 4",
    scope := fun s => s.projektant = true ∧ s.izvodjac = true,
    deontic := .duty fun _ c => c = .drugaOsoba }

/-- Čl. 20 st. 4 on the broad reading: every investor must entrust the supervision to another person. -/
def st4siroko : Norm Situation Nadzor :=
  { st4 with scope := fun _ => True }

/-- A graduate civil engineer with six years of experience and the exam, registered as contractor, who designs and builds
his own family house. -/
def svjedok : Situation := ⟨true, true, true, true, true, true, true, 6, true⟩

/-- The same engineer, who leaves the building to a contractor. -/
def bezIzvodjaca : Situation := { svjedok with izvodjac := false }

/-- A company that designs and builds. -/
def drustvo : Situation := { svjedok with fizickaOsoba := false }

theorem kvalificiran_svjedok : Kvalificiran svjedok := ⟨rfl, rfl, Or.inl ⟨rfl, by decide⟩⟩

theorem st9_svjedok : st9.applies svjedok :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, kvalificiran_svjedok⟩

/-- On the narrow reading: for `svjedok` st. 9 allows him to supervise the house himself and st. 4 makes him entrust it to
another. The conditions of the two paragraphs cross (`bezIzvodjaca` falls only under st. 9, `drustvo` only under st. 4), so no
rule decides between them. -/
theorem conflict : GenuineConflict st9 st4 := by
  refine ⟨svjedok, ⟨st9_svjedok, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .samInvestitor, rfl, ?_⟩, ?_⟩
  · intro h
    cases h
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · exact not_moreSpecific_of (t := bezIzvodjaca) ⟨rfl, rfl, rfl, kvalificiran_svjedok⟩
        (fun h => Bool.false_ne_true h.2)
    · exact not_moreSpecific_of (t := drustvo) ⟨rfl, rfl⟩ (fun h => Bool.false_ne_true h.1)

/-! ## The broad reading -/

/-- On the broad reading the two still collide for `svjedok`. -/
theorem collide_siroko : Collide st9 st4siroko svjedok := by
  refine ⟨st9_svjedok, Norm.applies_of_no_exceptions rfl trivial, .samInvestitor, rfl, ?_⟩
  intro h
  cases h

/-- But st. 9 is strictly narrower and prevails by *lex specialis*. -/
theorem settled_siroko : Settled st9 st4siroko :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, drustvo, trivial, fun h => Bool.false_ne_true h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So on the broad reading there is no genuine conflict in any situation. -/
theorem not_genuine_siroko : ¬ GenuineConflict st9 st4siroko :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_siroko) h

end BihLaw.Findings.Bih0902CrossCheck
