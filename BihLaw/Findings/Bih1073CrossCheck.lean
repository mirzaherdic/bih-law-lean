import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1073, cross-check (MH-1221)

Second formalization, written without reading `BihLaw.Findings.Bih1073` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08):

* čl. 8 st. 1: the curriculum consists of the common core, the plans for vocational subjects "i dijela nastavnog plana i
  programa koji se osmišljava u školama".
* čl. 9 st. 2: "Dio nastavnog plana i programa koji se izrađuje u školama ne sadrži više od 30% sveukupnog nastavnog plana i
  programa."
* čl. 9 st. 3: "Dio nastavnog plana i programa za svaki stručni predmet, na prijedlog stručnog aktiva, utvrđuje nastavničko
  vijeće škole, a odobrava nadležni ministar." After st. 2 the 'dio' is the part made in the school: the rest is adopted by
  the minister (čl. 8 st. 2), so a teachers' council could not set it.
* čl. 2 tač. b: which schools these are. čl. 24: the cantons' laws are to be brought into line within six months.

**Cantonal law.** Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04):

* čl. 25 st. 1: part of the curriculum "za svaku vrstu škole, grupu nastavnih predmeta, odnosno predmet čine i specifični
  sadržaji čiji obim ne može biti veći od 20%"; st. 3: in religious schools up to 40%.
* čl. 25 st. 2: "Specifične sadržaje iz prethodnoga stava ovoga člana utvrđuje upravni odbor srednje škole, na osnovu
  prijedloga osnivača, učenika, njihovih roditelja, odnosno staratelja i nastavničkog vijeća škole, uz prethodno
  pribavljeno mišljenje Ministarstva."
* The specific contents are fixed in and by the school beside the curriculum the Ministry adopts (čl. 26 st. 1). For a
  vocational subject they are the part the state law speaks of.
* čl. 37 st. 2: for an experimental school a decision may depart from the law in applying the curriculum: an exception.

**The conduct** is who sets the part, and with whose act of the minister. Both articles use the same verb, 'utvrđuje', with one
subject: complying means that this body sets the part. The teachers' council's proposal under the cantonal law is not a
decision, and the Ministry's prior opinion is not an approval.
-/

namespace BihLaw.Findings.Bih1073CrossCheck

open BihLaw

/-- The part of the curriculum of one subject that a secondary school makes itself. -/
structure Situation where
  /-- a secondary school in Srednjobosanski kanton -/
  inCanton : Bool
  /-- a school of state čl. 2 tač. b (technical, vocational, art or another school of vocational education) -/
  vocationalInstitution : Bool
  /-- the part is for a vocational subject ('stručni predmet') -/
  vocationalSubject : Bool
  /-- a religious school (cantonal čl. 25 st. 3) -/
  religious : Bool
  /-- a decision for an experimental school departs from the law on the curriculum (cantonal čl. 37 st. 2) -/
  experimentalDeparture : Bool
  /-- the share of the curriculum the part takes, in per cent -/
  share : Nat
  deriving Repr, DecidableEq

/-- The bodies of a school. -/
inductive Body where
  | teachersCouncil | governingBoard | subjectPanel | director
  deriving Repr, DecidableEq

/-- How the part comes about. -/
structure Conduct where
  /-- the body that sets it ('utvrđuje') -/
  setBy : Body
  /-- the subject panel proposed it -/
  panelProposed : Bool
  /-- the minister approved it -/
  ministerApproved : Bool
  /-- the founder, the pupils, the parents and the teachers' council made proposals -/
  cantonalProposals : Bool
  /-- the Ministry gave its opinion beforehand -/
  priorOpinion : Bool
  deriving Repr, DecidableEq

/-- Okvirni zakon čl. 9 st. 3: "Dio nastavnog plana i programa za svaki stručni predmet, na prijedlog stručnog aktiva,
utvrđuje nastavničko vijeće škole, a odobrava nadležni ministar." Conditions: a school of čl. 2 tač. b, a vocational
subject, a part within the 30% of čl. 9 st. 2. Published on 5 August 2008, in force on the eighth day (čl. 25). -/
def councilSets : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 9 st. 3" }
    enacted := 20080813
    scope := fun s => s.vocationalInstitution = true ∧ s.vocationalSubject = true ∧ s.share ≤ 30
    deontic := .duty fun _ c =>
      c.setBy = .teachersCouncil ∧ c.panelProposed = true ∧ c.ministerApproved = true }

/-- Cantonal law čl. 37 st. 2: "Za eksperimentalnu srednju školu može se donijeti odluka o odstupanju od odredaba ovoga
zakona u primjeni … nastavnog plana i programa." -/
def experimental : Exception Situation :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 37 st. 2" }
    holds := fun s => s.experimentalDeparture = true }

/-- Cantonal law čl. 25 st. 2: "Specifične sadržaje iz prethodnoga stava ovoga člana utvrđuje upravni odbor srednje škole,
na osnovu prijedloga osnivača, učenika, njihovih roditelja, odnosno staratelja i nastavničkog vijeća škole, uz prethodno
pribavljeno mišljenje Ministarstva." Conditions: a secondary school of the canton, any subject (st. 1), a part within
20% (st. 1), in a religious school 40% (st. 3). Published on 24 August 2001, in force on the eighth day (čl. 127). -/
def boardSets : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 25 st. 2" }
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ (s.share ≤ 20 ∨ (s.religious = true ∧ s.share ≤ 40))
    exceptions := [experimental]
    deontic := .duty fun _ c =>
      c.setBy = .governingBoard ∧ c.cantonalProposals = true ∧ c.priorOpinion = true }

/-- The witness: the school's own part, 15%, of the curriculum of a vocational subject in a technical school of the
canton that is neither religious nor experimental. -/
def witness : Situation :=
  { inCanton := true, vocationalInstitution := true, vocationalSubject := true, religious := false,
    experimentalDeparture := false, share := 15 }

/-- The duties clash wherever both apply: the setting body is one, and the two provisions name different ones. -/
theorem clash (s : Situation) : Deontic.Clash councilSets.deontic boardSets.deontic s := by
  intro c ⟨h, h'⟩
  have e : Body.teachersCouncil = Body.governingBoard := h.1.symm.trans h'.1
  cases e

/-- The limit of the conflict: for a subject that is not vocational the state norm does not apply. -/
theorem general_subject_outside {s : Situation} (h : s.vocationalSubject = false) : ¬ councilSets.applies s := by
  intro ⟨⟨_, hv, _⟩, _⟩
  rw [h] at hv
  cases hv

/-- A technical school in Srednjobosanski kanton makes 15% of the curriculum of a vocational subject itself. The state
provision covers it (a school of čl. 2 tač. b, a vocational subject, under 30%): the teachers' council sets the part. The
cantonal provision covers it too (a secondary school of the canton, a subject, under 20%): the governing board sets it. The
laws are of different legal orders and neither yields: genuine. -/
theorem conflict : GenuineConflict councilSets boardSets :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, by decide⟩, by intro e he; cases he⟩,
      ⟨⟨rfl, Or.inl (by decide)⟩, by
        intro e he
        cases he with
        | head => intro h; cases h
        | tail _ h => cases h⟩,
      clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1073CrossCheck
