import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1722, cross-check (MH-1527)

Second formalization, written without reading `BihLaw.Findings.Bih1722` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1527 and the texts in
`corpus/canton-tuzlanski/zakon-o-naucnoistrazivackom-radu/` (14/17 with the six amending laws applied by the project)
and `corpus/canton-tuzlanski/pravilnik-o-uslovima-i-postupku-upisa-naucnoistrazivackih-organizacija-u-registar-naucnoistrazivackih-organizacija/`
(15/18 with 18/22 applied by the project).

**The texts.**

* Law čl. 54 st. 1: "Istraživački centar može obavljati naučnoistraživački, odnosno istraživačkorazvojni rad radi
  ostvarenja općeg interesa iz člana 16. ovog zakona, ako: a) ima program …, b) ima u radnom odnosu sa punim radnim vremenom
  najmanje tri istraživača kompetentna …, od kojih je najmanje jedan istraživač u naučnom zvanju i najmanje dva istraživača u
  zvanju istraživač saradnik ili višem zvanju i c) ima prostor, opremu i druga potrebna sredstva …"; st. 2: the Ministry
  establishes this after the Cantonal Council's opinion.
* Law čl. 59 st. 1: "u Registar se upisuju samo organizacije koje ispunjavaju uslove za obavljanje naučnoistraživačkog
  rada, u skladu sa ovim zakonom"; st. 2: organisations not entered "ne mogu učestvovati u ostvarivanju programa iz člana
  16. ovog zakona"; čl. 32: by entry an organisation "stiče pravo ostvarenja naučnoistraživačkih programa, od općeg
  interesa"; čl. 60: it sends the data on "ispunjenost uslova iz ovog zakona, radi upisa u Registar".
* Rulebook čl. 3 st. 2: "Pored uslova iz stava (1) ovog člana naučnoistraživačka organizacija prilikom upisa u Registar mora
  da ima: …", points a) to f).

**Reading.** Work in the general interest goes through the Register (čl. 32, čl. 59 st. 2), and the conditions of entry are
those of the law ("uslove … u skladu sa ovim zakonom", "uslova iz ovog zakona"). So what the law allows an organisation that
meets its conditions is one conduct: to be entered and then carry out the programmes of čl. 16. The rulebook forbids that
entry to an organisation lacking any point of čl. 3 st. 2.

**Whom point c) binds.** Its words name "institut" ("oblast nauke kojom se institut bavi"), copied from čl. 39 and 41 of
the law. It is still read as binding every organisation: the lead-in of st. 2 says "naučnoistraživačka organizacija … mora
da ima", point d) alone is limited to institutes in words, and čl. 4 st. 3 asks every applicant for proof that the
"naučnoistraživačka organizacija" has the staff of point c). The other reading, where point c) binds institutes only, is
proved as a control (`no_collision_if_institutes_only`): the conflict depends on this reading.

**Changed after the comparison.** The blind version (commit 7db69c17b) wrote the competence of the researchers and the sufficiency of the
means as facts of the situation. Both are judgments the law leaves to the Ministry, so they are now `OpenTerm`s and the
theorem assumes them, as in the first module. Nothing else changed.

**Priority.** One legal order, a law and a bylaw issued under it (čl. 59 st. 4). Čl. 59 st. 4 lets the minister regulate the
conditions of entry in more detail ("bliže se uređuju uslovi i postupak upisa"); it does not say that the law's own
conditions give way, so the law's norm has no `yields`. Neither *specialis* nor *posterior* reaches across ranks:
only *lex superior* points to the law, which does not reconcile. Outside the situation type: foreign organisations financed without entry
(čl. 59 st. 3), virtual institutes (čl. 52 st. 2) and organisations being deleted (čl. 61).
-/

namespace BihLaw.Findings.Bih1722CrossCheck

open BihLaw

/-- The kinds of research organisation in čl. 34 of the law. -/
inductive Kind where
  | university
  | researchInstitute
  | developmentInstitute
  | researchCentre
  | association
  | excellenceCentre
  deriving DecidableEq, Repr

/-- A research organisation of Tuzlanski kanton that seeks entry in the Register. -/
structure Situation where
  kind : Kind
  /-- the documents of rulebook čl. 3 st. 1: "akt o osnivanju, odluku o imenovanju lica ovlaštenog za zastupanje …, statut" -/
  documents : Bool
  /-- it has a programme of research or of research and development -/
  programme : Bool
  /-- "rezultate naučnoistraživačkog rada koji doprinose razvoju nauke / …" (rulebook point b). Not a condition of the law's
  norm here, and no theorem depends on how it is judged: the collision is proved for a situation where it is met. -/
  results : Bool
  /-- researchers employed full time in a scientific title ("naučno zvanje") -/
  scientific : Nat
  /-- the same, in a research title ("istraživač saradnik" or "istraživač viši saradnik", čl. 67 st. 1 a) -/
  research : Nat
  /-- a programme for developing young researchers ("program razvoja naučnoistraživačkog podmlatka") -/
  youngResearchers : Bool
  /-- "naučno-informativnu dokumentaciju ili bibliotečko-informativni centar" -/
  documentationOrLibrary : Bool
  /-- an institute in the field of the social sciences and humanities -/
  socialOrHumanities : Bool
  /-- the Ministry, after the opinion of the Cantonal Council, found the law's conditions fulfilled (čl. 54 st. 2) -/
  lawConditionsFound : Bool
  deriving DecidableEq, Repr

/-- What the organisation does. -/
inductive Conduct where
  /-- it is entered in the Register and carries out programmes of general interest -/
  | enterAndTakePart
  | stayOut
  deriving DecidableEq, Repr

/-- Law čl. 54 st. 1 b): the three researchers are competent for the field. -/
def competent : OpenTerm Situation where
  term := "kompetentna za istraživanje i razvoj iz oblasti istraživanja koja su od interesa za pravno lice u čijem je sastavu istraživački centar"
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 54 st. 1 tač. b" }
  decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona, uz prethodno pribavljeno mišljenje Kantonalnog savjeta (čl. 54 st. 2)"
  why := "the law gives no measure of competence beyond the titles it counts separately"

/-- Law čl. 54 st. 1 c); the rulebook's point e) has the same words. -/
def means : OpenTerm Situation where
  term := "prostor, opremu i druga potrebna sredstva za ostvarivanje programa i projekata"
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 54 st. 1 tač. c" }
  decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona, uz prethodno pribavljeno mišljenje Kantonalnog savjeta (čl. 54 st. 2)"
  why := "what is needed depends on the programme; the law gives no list"

/-- Rulebook čl. 3 st. 2 c): "u radnom odnosu sa punim radnim vremenom najmanje četiri naučna radnika …, od kojih dva
istraživača u naučnom zvanju i dva istraživača u zvanju istraživač saradnik ili višem zvanju / … najmanje pet naučnih radnika
…, od kojih najmanje dva … u naučnom zvanju i najmanje tri … u zvanju istraživač saradnik ili višem zvanju". The stroke is
read as 'or', the reading kindest to the organisation; a scientific title is also a 'više zvanje'. That the
staff must be competent is left out, which only makes the rulebook's demand weaker. -/
def staffOfRulebook (s : Situation) : Prop :=
  (2 ≤ s.scientific ∧ 4 ≤ s.scientific + s.research) ∨
    (2 ≤ s.scientific ∧ 5 ≤ s.scientific + s.research)

/-- **Law čl. 54 st. 1 and 2** (with čl. 32, 34 f and 59 st. 1 and 2): a research centre with a programme, three competent
researchers employed full time (one at least in a scientific title, two more at least research associates or higher) and the
means may be entered and work in the general interest. In force 17. 10. 2017 (čl. 113). -/
def law : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 54 st. 1" }
  enacted := 20171017
  scope := fun s => s.kind = .researchCentre ∧ s.programme = true ∧
    1 ≤ s.scientific ∧ 3 ≤ s.scientific + s.research ∧ competent.Holds s ∧ means.Holds s ∧ s.lawConditionsFound = true
  deontic := .permission fun _ c => c = .enterAndTakePart

/-- **Rulebook čl. 3 st. 1 and 2**: every research organisation, "prilikom upisa u Registar mora da ima" the documents of
st. 1 and points a) to f); point d) only "za naučnoistraživačke institute". Entry without one of them is forbidden.
Čl. 3 st. 3 has its own list for research institutes in the social sciences and humanities (without points c and f), an
exception to st. 2. In force 19. 10. 2018 (čl. 22), as amended by 18/22. -/
def rulebook : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .bylaw
    act := "Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih organizacija"
    gazette := "Službene novine Tuzlanskog kantona 15/18, 18/22"
    article := "čl. 3 st. 2" }
  enacted := 20181019
  scope := fun _ => True
  exceptions := [{
    source := {
      jurisdiction := .canton "Tuzlanski"
      rank := .bylaw
      act := "Pravilnik o uslovima i postupku upisa naučnoistraživačkih organizacija u Registar naučnoistraživačkih organizacija"
      gazette := "Službene novine Tuzlanskog kantona 15/18, 18/22"
      article := "čl. 3 st. 3" }
    holds := fun s => s.kind = .researchInstitute ∧ s.socialOrHumanities = true }]
  deontic := .duty fun s c => c = .enterAndTakePart →
    s.documents = true ∧ s.programme = true ∧ s.results = true ∧ staffOfRulebook s ∧
      (s.kind = .researchInstitute → s.youngResearchers = true) ∧ means.Holds s ∧
      s.documentationOrLibrary = true

/-- A research centre with one scientific associate and two research associates employed full time, and everything else both
acts ask. -/
def witness : Situation where
  kind := .researchCentre
  documents := true
  programme := true
  results := true
  scientific := 1
  research := 2
  youngResearchers := true
  documentationOrLibrary := true
  socialOrHumanities := false
  lawConditionsFound := true

theorem collision (h : Determined [competent, means] witness) :
    Collide law rulebook witness := by
  refine ⟨⟨⟨rfl, rfl, by decide, by decide, h _ (by simp), h _ (by simp), rfl⟩, by simp [law]⟩, ⟨trivial, ?_⟩, .enterAndTakePart, rfl, ?_⟩
  · intro e he hx
    simp only [rulebook, List.mem_singleton] at he
    subst he
    exact absurd hx.1 (by decide)
  · intro hd
    have hs := (hd rfl).2.2.2.1
    simp [staffOfRulebook, witness] at hs

theorem unsettled : ¬ Settled law rulebook ∧ ¬ Settled rulebook law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-1722, second proof.** The centre has three researchers employed full time, one of them in a scientific title.
Once the Ministry finds them competent and the means sufficient, čl. 54 of the law is met, so it may be entered and work in the general interest; čl. 3 st. 2 c) of the rulebook forbids the
entry, because it has neither four nor five researchers, nor two in a scientific title. -/
theorem conflict (h : Determined [competent, means] witness) :
    GenuineConflict law rulebook :=
  ⟨witness, collision h, unsettled⟩

/-- *Lex superior*: in the witness situation the law is the norm to apply. That does not cure the rulebook. -/
theorem law_prevails (h : Determined [competent, means] witness) :
    Prevails law rulebook witness := by
  obtain ⟨ha, hb, _⟩ := collision h
  exact (superior_beats_posterior (a := law) (b := rulebook) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-- The rulebook's norm if point c) bound institutes only. -/
def rulebookInstitutesOnly : Norm Situation Conduct :=
  { rulebook with deontic := .duty fun s c => c = .enterAndTakePart →
      s.documents = true ∧ s.programme = true ∧ s.results = true ∧
        (s.kind = .researchInstitute ∨ s.kind = .developmentInstitute → staffOfRulebook s) ∧
        (s.kind = .researchInstitute → s.youngResearchers = true) ∧ means.Holds s ∧
        s.documentationOrLibrary = true }

/-- Control: on that reading the witness's entry is lawful under both, so the staff rule is the only cause. -/
theorem no_collision_if_institutes_only : ¬ Collide law rulebookInstitutesOnly witness := by
  rintro ⟨hl, _, c, _, hn⟩
  apply hn
  intro _
  refine ⟨rfl, rfl, rfl, ?_, ?_, hl.1.2.2.2.2.2.1, rfl⟩
  · intro h; rcases h with h | h <;> cases h
  · intro h; cases h

/-- Control: nothing collides where the organisation also has everything the rulebook asks. -/
theorem no_collision_if_met (s : Situation)
    (h : s.documents = true ∧ s.programme = true ∧ s.results = true ∧ staffOfRulebook s ∧
      (s.kind = .researchInstitute → s.youngResearchers = true) ∧ means.Holds s ∧
      s.documentationOrLibrary = true) : ¬ Collide law rulebook s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih1722CrossCheck
