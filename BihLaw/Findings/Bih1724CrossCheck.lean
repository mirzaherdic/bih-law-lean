import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1724, cross-check (MH-1527)

Second formalization, written without reading `BihLaw.Findings.Bih1724` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1527 and the texts in
`corpus/canton-tuzlanski/zakon-o-naucnoistrazivackom-radu/` (14/17 with the six amending laws applied by the project)
and `corpus/canton-tuzlanski/pravilnik-o-uslovima-i-postupku-upisa-naucnoistrazivackih-organizacija-u-registar-naucnoistrazivackih-organizacija/`
(15/18 with 18/22 applied by the project).

**The texts.**

* Law čl. 39 st. 1: "Naučnoistraživački institut može obavljati naučnoistraživački rad radi ostvarenja općeg interesa iz
  člana 16. ovog zakona, ako: a) ima program …, b) rezultatima naučnoistraživačkog rada doprinosi razvoju nauke, c) ima u
  radnom odnosu sa punim radnim vremenom najmanje četiri naučna radnika …, od kojih dva istraživača u naučnom zvanju i dva
  istraživača u zvanju istraživač saradnik ili višem zvanju, d) ima program razvoja naučnoistraživačkog podmlatka i e) ima
  prostor, opremu i druga potrebna sredstva …"; st. 3: the Ministry establishes this after the Council's opinion.
* Law čl. 41 st. 1 e), for the other kind of institute only: "ima naučno-informativnu dokumentaciju ili
  bibliotečko-informacioni centar".
* Rulebook čl. 3 st. 2 f): "naučno-informativnu dokumentaciju ili bibliotečko-informativni centar".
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

**Is the library already in čl. 39?** Not in point e) ("druga potrebna sredstva"): čl. 41 lists the same means in d) and
the documentation separately in e), and the rulebook too has both, e) and f). The list of čl. 39 is closed (joined by "i",
introduced by "može … ako"), and the legislator put the documentation in čl. 41 but not here. A programme that itself needs
a library would make it a needed means; the witness's does not. **Is point f) only more detail** ("bliže", čl. 59 st. 4)? It
develops no condition of čl. 39 but adds one, taken from another kind of institute, while čl. 59 st. 1 and čl. 60 tie entry
to the conditions of the law. If st. 4 were read as a power to add conditions, the rulebook would be within it; the
text ("bliže") does not say so. Institutes in the social sciences and humanities are outside st. 2 (rulebook čl. 3 st. 3, which leaves
out points c and f), so the witness is an institute in another field.

**Changed after the comparison.** The blind version (commit 7db69c17b) had only the contribution of the results to science as an open
term, and wrote the competence of the staff and the sufficiency of the means as facts. Both are judgments the law leaves to
the Ministry too, so they are now `OpenTerm`s and the theorem assumes them, as in the first module. Nothing else changed.

**Priority.** One legal order, a law and a bylaw issued under it (čl. 59 st. 4). Čl. 59 st. 4 lets the minister regulate the
conditions of entry in more detail ("bliže se uređuju uslovi i postupak upisa"); it does not say that the law's own
conditions give way, so the law's norm has no `yields`. Neither *specialis* nor *posterior* reaches across ranks:
only *lex superior* points to the law, which does not reconcile. Outside the situation type: foreign organisations financed without entry
(čl. 59 st. 3), virtual institutes (čl. 52 st. 2) and organisations being deleted (čl. 61).
-/

namespace BihLaw.Findings.Bih1724CrossCheck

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
  /-- the Ministry, after the opinion of the Cantonal Council, found the law's conditions fulfilled (čl. 39 st. 3) -/
  lawConditionsFound : Bool
  deriving DecidableEq, Repr

/-- What the organisation does. -/
inductive Conduct where
  /-- it is entered in the Register and carries out programmes of general interest -/
  | enterAndTakePart
  | stayOut
  deriving DecidableEq, Repr

/-- "rezultatima naučnoistraživačkog rada doprinosi razvoju nauke" (law čl. 39 st. 1 b; the rulebook's point b, "rezultate
naučnoistraživačkog rada koji doprinose razvoju nauke", is the same condition). Whether results contribute to science is a
judgment, so the theorem takes it as a hypothesis. -/
def contributes : OpenTerm Situation where
  term := "rezultatima naučnoistraživačkog rada doprinosi razvoju nauke"
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 39 st. 1 tač. b" }
  decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona, uz prethodno pribavljeno mišljenje Kantonalnog savjeta (čl. 39 st. 3)"
  why := "whether research results contribute to the development of science is a scientific assessment, without a measure in the law"

/-- Law čl. 39 st. 1 c): the staff are competent for the field. -/
def competent : OpenTerm Situation where
  term := "kompetentna za oblast nauke kojom se institut bavi"
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 39 st. 1 tač. c" }
  decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona, uz prethodno pribavljeno mišljenje Kantonalnog savjeta (čl. 39 st. 3)"
  why := "the law gives no measure of competence beyond the titles it counts separately"

/-- Law čl. 39 st. 1 e); the rulebook's point e) has the same words. -/
def means : OpenTerm Situation where
  term := "prostor, opremu i druga potrebna sredstva za ostvarivanje programa i projekta"
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 39 st. 1 tač. e" }
  decidedBy := "Ministarstvo obrazovanja i nauke Tuzlanskog kantona, uz prethodno pribavljeno mišljenje Kantonalnog savjeta (čl. 39 st. 3)"
  why := "what is needed depends on the programme; the law gives no list"

/-- Rulebook čl. 3 st. 2 c): "u radnom odnosu sa punim radnim vremenom najmanje četiri naučna radnika …, od kojih dva
istraživača u naučnom zvanju i dva istraživača u zvanju istraživač saradnik ili višem zvanju / … najmanje pet naučnih radnika
…, od kojih najmanje dva … u naučnom zvanju i najmanje tri … u zvanju istraživač saradnik ili višem zvanju". The stroke is
read as 'or', the reading kindest to the organisation; a scientific title is also a 'više zvanje'. That the
staff must be competent is left out, which only makes the rulebook's demand weaker. -/
def staffOfRulebook (s : Situation) : Prop :=
  (2 ≤ s.scientific ∧ 4 ≤ s.scientific + s.research) ∨
    (2 ≤ s.scientific ∧ 5 ≤ s.scientific + s.research)

/-- **Law čl. 39 st. 1 and 3** (with čl. 32 and 59 st. 1 and 2): a research institute that meets points a) to e) may be entered
and work in the general interest. No point names documentation or a library. In force 17. 10. 2017 (čl. 113). -/
def law : Norm Situation Conduct where
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o naučnoistraživačkom radu"
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25"
    article := "čl. 39 st. 1" }
  enacted := 20171017
  scope := fun s => s.kind = .researchInstitute ∧ s.programme = true ∧ contributes.Holds s ∧
    (2 ≤ s.scientific ∧ 4 ≤ s.scientific + s.research) ∧ competent.Holds s ∧ s.youngResearchers = true ∧
    means.Holds s ∧ s.lawConditionsFound = true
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
    s.documents = true ∧ s.programme = true ∧ contributes.Holds s ∧ staffOfRulebook s ∧
      (s.kind = .researchInstitute → s.youngResearchers = true) ∧ means.Holds s ∧
      s.documentationOrLibrary = true

/-- A research institute in the natural sciences with two researchers in a scientific title and two research associates, and
everything čl. 39 asks, but neither scientific documentation nor a library and information centre. -/
def witness : Situation where
  kind := .researchInstitute
  documents := true
  programme := true
  scientific := 2
  research := 2
  youngResearchers := true
  documentationOrLibrary := false
  socialOrHumanities := false
  lawConditionsFound := true

theorem collision (h : Determined [contributes, competent, means] witness) :
    Collide law rulebook witness := by
  have hc : contributes.Holds witness := h _ (by simp)
  refine ⟨⟨⟨rfl, rfl, hc, by decide, h _ (by simp), rfl, h _ (by simp), rfl⟩, by simp [law]⟩, ⟨trivial, ?_⟩, .enterAndTakePart, rfl, ?_⟩
  · intro e he hs
    simp only [rulebook, List.mem_singleton] at he
    subst he
    exact absurd hs.2 (by decide)
  · intro hd
    have hl := (hd rfl).2.2.2.2.2.2
    exact absurd hl (by decide)

theorem unsettled : ¬ Settled law rulebook ∧ ¬ Settled rulebook law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-1724, second proof.** The institute meets every point of čl. 39 st. 1 (its results, staff and means
as the Ministry determines), so it may be entered and work in the general interest; čl. 3 st. 2 f) of the rulebook forbids
the entry, because it has neither documentation nor a library and information centre. -/
theorem conflict (h : Determined [contributes, competent, means] witness) :
    GenuineConflict law rulebook :=
  ⟨witness, collision h, unsettled⟩

/-- *Lex superior*: in the witness situation the law is the norm to apply. That does not cure the rulebook. -/
theorem law_prevails (h : Determined [contributes, competent, means] witness) :
    Prevails law rulebook witness := by
  obtain ⟨ha, hb, _⟩ := collision h
  exact (superior_beats_posterior (a := law) (b := rulebook) rfl (by decide) (fun h => h) (fun h => h) ha hb).2

/-- Control: for institutes in the social sciences and humanities čl. 3 st. 2, and so its point f), does not apply. -/
theorem no_collision_social (s : Situation) (hk : s.kind = .researchInstitute)
    (hs : s.socialOrHumanities = true) : ¬ Collide law rulebook s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, hk, hs⟩

/-- Control: point f) is the only cause. An institute that meets čl. 39, has the documents of st. 1 and has the
documentation or library collides with nothing. -/
theorem no_collision_with_library (s : Situation) (hd : s.documents = true)
    (hl : s.documentationOrLibrary = true) : ¬ Collide law rulebook s := by
  rintro ⟨⟨⟨_, hp, hr, hst, _, hy, hm, _⟩, _⟩, _, c, _, hn⟩
  exact hn fun _ => ⟨hd, hp, hr, Or.inl hst, fun _ => hy, hm, hl⟩

end BihLaw.Findings.Bih1724CrossCheck
